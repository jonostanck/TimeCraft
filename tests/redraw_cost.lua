-- How much drawing the watchface asks of the band, per world (desktop estimate, not a band measurement).
-- Runs the bundled face under the mock LVGL; every property change (move, opacity, visibility, picture)
-- makes its object's on-screen box dirty, as LVGL invalidates it (a move: the old and the new box). Each
-- tick the dirty screen (4x4 px cells, overlaps once) is redrawn: every visible picture over a dirty cell
-- is blended again. Prints per second (15 ticks): the dirty area (Kpx) and the blended area (Kpx, each
-- picture counted), the pictures touched (MB/s decoded: the band decodes a PNG whole, so a picture over a
-- dirty cell costs its whole size when it is not cached) and the biggest dirty-makers.
-- usage: lua5.4 tests/redraw_cost.lua <bundle.lua> [world ...]
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
utf8 = nil
local bundle = arg[1]
local dir = bundle:match('^(.*/)') or './'
local worlds = { table.unpack(arg, 2) }
if #worlds == 0 then worlds = { 'plains', 'cherry', 'snow', 'jungle', 'desert', 'ocean', 'forest', 'lush', 'mine', 'never', 'endless' } end
local W, H, C, TICKS = 212, 520, 4, 150
local BIG, big = 450 * 1024, {} -- decoded bytes (RGBA)

local sizes = {}
local function size(src) -- a PNG's width and height from its header
  if not sizes[src] then
    local f = io.open(dir .. src:match('[^/]*$'), 'rb')
    local s = f and f:read(24) or ''
    if f then f:close() end
    sizes[src] = #s == 24 and { string.unpack('>I4I4', s, 17) } or { 0, 0 }
  end
  return sizes[src][1], sizes[src][2]
end

local function run(world, hour)
  for k in pairs(package.loaded) do if k ~= 'string' and k ~= '_G' and not k:match('^[a-z]+$') or k == 'lvgl' or k == 'dataman' then package.loaded[k] = nil end end
  local lvgl, dm = require('lvgl'), require('dataman')
  dm.values.timeHourHigh, dm.values.timeHourLow, dm.values.timeMinuteHigh, dm.values.timeMinuteLow = hour // 10, hour % 10, 3, 0
  dm.values.healthStepCount, dm.values.systemStatusBattery = 6482, 82
  TC_LOOK = { biome = world }
  dofile(bundle)
  lvgl.tick(30)
  -- an object's box on the screen (clipped by its boxes), nil when hidden
  local function box(o)
    local x, y, chain = 0, 0, {}
    local p = o
    while p do
      if p.flags[lvgl.FLAG.HIDDEN] or p.deleted then return nil end
      chain[#chain + 1] = p
      p = rawget(p, 'parent')
    end
    local x0, y0, x1, y1 = 0, 0, W, H
    for i = #chain, 1, -1 do
      local q = chain[i]
      x, y = x + (q.props.x or 0), y + (q.props.y or 0)
      local w, h
      if q.kind == 'image' then w, h = size(q.props.src or '') else w, h = q.props.w or 0, q.props.h or 0 end
      x0, y0, x1, y1 = math.max(x0, x), math.max(y0, y), math.min(x1, x + w), math.min(y1, y + h)
    end
    if x1 <= x0 or y1 <= y0 then return nil end
    return x0, y0, x1, y1
  end
  local dirty, by = {}, {}
  local function mark(o)
    local x0, y0, x1, y1 = box(o)
    if not x0 then return end
    local n = 0
    for cy = y0 // C, (y1 - 1) // C do
      for cx = x0 // C, (x1 - 1) // C do
        local k = cy * 64 + cx
        if not dirty[k] then dirty[k] = true n = n + 1 end
      end
    end
    local name = (o.props.src or o.kind):match('([^/]*)%.?[^.]*$')
    if o.props.src then -- an animated picture is decoded again and again: never a big one (a strip: a file a frame)
      local w, h = size(o.props.src)
      if w * h * 4 > BIG then big[name] = w * h * 4 // 1024 end
    end
    by[name] = (by[name] or 0) + n
  end
  local set, add, clear = lvgl.Object, nil, nil
  local Obj = getmetatable(lvgl.Object(nil, {}))
  local oset, oadd, oclear = rawget(Obj, 'set'), rawget(Obj, 'add_flag'), rawget(Obj, 'clear_flag')
  rawset(Obj, 'set', function(o, p) mark(o) oset(o, p) mark(o) end)
  rawset(Obj, 'add_flag', function(o, f) mark(o) oadd(o, f) end)
  rawset(Obj, 'clear_flag', function(o, f) oclear(o, f) mark(o) end)
  local area, blend, touched = 0, 0, 0
  for _ = 1, TICKS do
    dirty = {}
    lvgl.tick(1)
    local n = 0
    for _ in pairs(dirty) do n = n + 1 end
    area = area + n
    if n > 0 then -- every visible picture over a dirty cell is blended again
      for _, o in ipairs(lvgl.objects) do
        if o.kind == 'image' and (o.props.opa or 255) > 0 then
          local x0, y0, x1, y1 = box(o)
          if x0 then
            local hit = false
            for cy = y0 // C, (y1 - 1) // C do
              for cx = x0 // C, (x1 - 1) // C do if dirty[cy * 64 + cx] then blend = blend + 1 hit = true end end
            end
            if hit then local w, h = size(o.props.src) touched = touched + w * h * 4 end
          end
        end
      end
    end
  end
  rawset(Obj, 'set', oset) rawset(Obj, 'add_flag', oadd) rawset(Obj, 'clear_flag', oclear)
  local per = 15 / TICKS * C * C / 1000
  local top = {}
  for k, v in pairs(by) do top[#top + 1] = { k, v } end
  table.sort(top, function(a, b) return a[2] > b[2] end)
  local t = {}
  for i = 1, math.min(4, #top) do t[i] = string.format('%s %.0f', top[i][1], top[i][2] * per) end
  return area * per, blend * per, touched * 15 / TICKS / 1e6, table.concat(t, ', ')
end

print(string.format('%-8s %-5s %9s %11s %10s  %s', 'world', 'time', 'dirty K/s', 'blended K/s', 'decoded MB/s', 'biggest dirty-makers (K/s)'))
for _, w in ipairs(worlds) do
  for _, h in ipairs({ 12, 23 }) do
    local a, b, d, top = run(w, h)
    print(string.format('%-8s %-5s %9.0f %11.0f %10.1f  %s', w, h == 12 and 'day' or 'night', a, b, d, top))
  end
end
for n, kb in pairs(big) do print(string.format('ERROR: %s changes while shown and decodes to %d KB (over %d): cut it into a file a frame', n, kb, BIG // 1024)) os.exit(1) end
