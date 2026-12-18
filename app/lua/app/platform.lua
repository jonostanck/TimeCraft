-- The only module that touches the device (luavgl, dataman, files). Everything here uses
-- APIs verified on the owner's band by the probe (docs/research/band10-platform.md):
-- Object/Image/Timer, bg_color/bg_opa, image opa, HIDDEN/CLICKABLE flags, onevent CLICKED/
-- PRESSED, dataman.subscribe (values x256), clip containers. Every call is pcall-guarded so a
-- missing feature degrades the face instead of crashing it.
local lvgl = require('lvgl')
local P = { lvgl = lvgl, W = 212, H = 520 }

local function dir()
  local p = rawget(_G, 'SCRIPT_PATH') or ''
  if p ~= '' and p:sub(-1) ~= '/' then p = p .. '/' end
  return p
end
P.A = dir()

P.errors = {}
local function guard(fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok and #P.errors < 20 then P.errors[#P.errors + 1] = tostring(err) end -- bounded: no leak
  return ok
end

-- Last state set on each object: per-frame animation only talks to LVGL when a value changes
-- (keeps the UI thread far below the watchdog limit; no closures or tables when nothing changes).
local last = setmetatable({}, { __mode = 'k' })
local function state(o)
  local st = last[o]
  if not st then st = {} last[o] = st end
  return st
end
local function set1(o, k, v)
  local st = state(o)
  if st[k] == v then return end
  st[k] = v
  local ok, err = pcall(o.set, o, { [k] = v })
  if not ok and #P.errors < 20 then P.errors[#P.errors + 1] = tostring(err) end
end
P.guard = guard

--- Plain rectangle; transparent when color is nil. opa_pct 0..100. Children are clipped to it.
function P.box(parent, x, y, w, h, color, opa_pct, radius)
  local o = lvgl.Object(parent, { x = x, y = y, w = w, h = h, bg_color = color or 0,
    bg_opa = lvgl.OPA(color and (opa_pct or 100) or 0), border_width = 0, radius = radius or 0, pad_all = 0 })
  guard(function() o:clear_flag(lvgl.FLAG.SCROLLABLE) end)
  guard(function() o:clear_flag(lvgl.FLAG.CLICKABLE) end)
  return o
end

--- Image from a packaged .bin (pre-scaled on the host; no device transforms).
local aliases = require('app.content.asset_aliases')
local compact_strips = require('app.content.compact_strips')
local variant = require('app.content.build_variant')
P.SAVE_PREFIX = variant.save_prefix
local function asset_path(name) return P.A .. (aliases[name] or name) .. variant.image_extension end
--- zoom: an integer k draws the picture k times bigger, pixels kept (art stored at its own pixel size, ADR 0008;
--- the band's probe 0.0.1 showed zoom 768 with antialias off and the pivot top left crisp)
function P.image(parent, x, y, name, zoom)
  local cell = compact_strips[name]
  if cell then x = x % cell end
  local img = lvgl.Image(parent, { x = x, y = y, src = asset_path(name) })
  if zoom and zoom ~= 1 then guard(function() img:set({ pivot = { x = 0, y = 0 }, antialias = false, zoom = 256 * zoom }) end) end
  if cell then state(img).compact_cell = cell end
  guard(function() img:clear_flag(lvgl.FLAG.CLICKABLE) end)
  return img
end

function P.move(o, x, y)
  local cell = state(o).compact_cell
  if cell then x = x % cell end
  set1(o, 'x', x)
  if y then set1(o, 'y', y) end
end

--- Change an image's picture (memoized like move): name of a packaged image.
function P.src(o, name)
  state(o).compact_cell = compact_strips[name]
  set1(o, 'src', asset_path(name))
end

--- Width of an object (memoized like move).
function P.width(o, w) set1(o, 'w', w) end
--- Height of an object (memoized like move).
function P.height(o, h) set1(o, 'h', h) end

--- Fill colour of a box.
function P.fill(o, color) set1(o, 'bg_color', color) end

function P.opa(o, v)
  set1(o, 'opa', math.max(0, math.min(255, math.floor(v / 8 + 0.5) * 8))) -- 32 steps: fewer redraws
end

--- Fill opacity of a box, 0..100 % (unverified on the band: set after creation; guarded).
function P.bg_opa(o, pct)
  guard(function() o:set({ bg_opa = lvgl.OPA(math.max(0, math.min(100, math.floor(pct)))) }) end)
end

function P.visible(o, on)
  local st = state(o)
  on = on and true or false
  if st.vis == on then return end
  st.vis = on
  guard(function()
    if on then o:clear_flag(lvgl.FLAG.HIDDEN) else o:add_flag(lvgl.FLAG.HIDDEN) end
  end)
end

function P.delete(o) guard(function() o:delete() end) end

--- Touch handler; ev is one of 'clicked', 'pressed', 'released', 'long'.
local EV = { clicked = 'CLICKED', pressed = 'PRESSED', released = 'RELEASED', lost = 'PRESS_LOST', long = 'LONG_PRESSED' }
-- the time our callbacks take (the black box: the band's watchdog restarts it when the UI thread stays busy;
-- RedBand-GB keeps it under 80 %): P.busy seconds since the last note, P.worst the longest callback
P.busy, P.worst = 0, 0
local clock = os.clock
local function timed(fn, ...)
  local t0 = clock()
  guard(fn, ...)
  local d = clock() - t0
  P.busy = P.busy + d
  if d > P.worst then P.worst = d end
end
function P.on(o, ev, fn)
  guard(function()
    o:add_flag(lvgl.FLAG.CLICKABLE)
    o:onevent(lvgl.EVENT[EV[ev]], function(...) timed(fn, ...) end)
  end)
end

function P.timer(period, fn)
  local t
  guard(function() t = lvgl.Timer({ period = period, cb = function() timed(fn) end }) end)
  return t
end

function P.pause(t) if t then guard(function() t:pause() end) end end
function P.resume(t) if t then guard(function() t:resume() end) end end

--- Wall-clock seconds (os.time: verified to match dataman time on the band).
function P.now()
  local f = rawget(_G, 'TC_NOW') -- tests and the simulator can drive the clock
  if f then return f() end
  return os.time()
end

-- Files: io.open on /data is verified on the band (probe 0.0.1: write tmp -> read back -> rename).
-- Persistence across relaunch is not verified yet (v0.4 test). When io fails (browser simulator),
-- an in-memory store keeps the session working.
P.SAVE_DIR = rawget(_G, 'TC_SAVE_DIR') or '/data/'
local mem = {}
function P.read_file(path)
  -- io.open is looked up inside the pcall: the browser simulator (Fengari) has no io library,
  -- and `pcall(io.open, ...)` would fail before pcall runs (that broke the simulator in v0.4-0.5)
  local ok, f = pcall(function() return io.open(path, 'rb') end)
  if ok and f then
    local s = f:read('a')
    f:close()
    return s
  end
  return mem[path]
end

function P.write_file(path, s)
  local ok = pcall(function()
    local tmp = path .. '.tmp'
    local f = assert(io.open(tmp, 'wb'))
    f:write(s)
    f:close()
    local g = assert(io.open(tmp, 'rb'))
    local back = g:read('a')
    g:close()
    assert(back == s, 'verify')
    os.remove(path)
    assert(os.rename(tmp, path))
  end)
  if ok then return true end
  -- simulator and tests (TC_TEST): keep it in memory for the session; on the band a failed
  -- write is reported as a failure (the game must never show success for an unsaved result)
  if rawget(_G, 'TC_TEST') then mem[path] = s return true end
  return false
end

--- Wrist tilt from the accelerometer (UNVERIFIED on the owner's band; v0.3.7 test).
--- Reads the uORB device file like MB10-SensorTest (file read from a timer; their topic.subscribe
--- variant froze bands, so it is not used). Records: uint64 timestamp + float x, y, z, temp.
--- The browser simulator sets the global SIM_TILT (function returning x in m/s^2).
local ACCEL = '/dev/uorb/sensor_accel0'
local REC = 24
function P.tilt_open()
  local sim = rawget(_G, 'SIM_TILT')
  if type(sim) == 'function' then return { sim = sim } end
  local ok, f = pcall(function() return io.open(ACCEL, 'rb') end)
  if not ok or not f then return nil end
  return { f = f, bad = 0 }
end

--- Newest x, y acceleration (m/s^2, screen axes) or nil; gives up for good after repeated errors.
function P.tilt_read(s)
  if not s or s.dead then return nil end
  if s.sim then
    local ok, x, y = pcall(s.sim)
    if not ok or not tonumber(x) then return nil end
    return tonumber(x), tonumber(y) or 0
  end
  local ok, data = pcall(s.f.read, s.f, 'a')
  if not ok then
    s.bad = s.bad + 1
    if s.bad >= 3 then s.dead = true pcall(s.f.close, s.f) end
    return nil
  end
  if not data or #data < 20 then return nil end
  local n = #data // REC
  local off = n > 0 and (n - 1) * REC + 9 or 9
  local ok2, x, y = pcall(string.unpack, '<ff', data, off)
  if not ok2 or x ~= x or y ~= y or math.abs(x) > 40 or math.abs(y) > 40 then return nil end -- NaN or nonsense
  return x, y
end

function P.tilt_close(s)
  if s and s.f and not s.dead then pcall(s.f.close, s.f) end
  if s then s.dead = true end
end

--- The band's own compass (owner 2026-12-18: the KOMPAS game is the real directions, not a tilt): the uORB
--- device MB10-SensorTest reads as "Compass", the heading in degrees as the second float after the 8-byte
--- timestamp. UNVERIFIED on the owner's band; read like the accelerometer (a file from a timer). The browser
--- simulator sets SIM_HEADING (function returning degrees).
local COMPASS = '/dev/uorb/algo_compass0'
function P.compass_open()
  local sim = rawget(_G, 'SIM_HEADING')
  if type(sim) == 'function' then return { sim = sim } end
  local ok, f = pcall(function() return io.open(COMPASS, 'rb') end)
  if not ok or not f then return nil end
  return { f = f, bad = 0 }
end
--- The heading 0..360 (0 north, 90 east) or nil
function P.compass_read(s)
  if not s or s.dead then return nil end
  if s.sim then local ok, d = pcall(s.sim) return ok and tonumber(d) or nil end
  local ok, data = pcall(s.f.read, s.f, 'a')
  if not ok then
    s.bad = s.bad + 1
    if s.bad >= 3 then s.dead = true pcall(s.f.close, s.f) end
    return nil
  end
  if not data or #data < 16 then return nil end
  local ok2, d = pcall(string.unpack, '<f', data, 13)
  if not ok2 or d ~= d or d < 0 or d > 360 then return nil end
  return d
end
P.compass_close = P.tilt_close

--- The black box (owner 2026-12-18: band restarts in the Academy). Free memory from NuttX /proc/meminfo: the
--- watchface's Lua shares the user heap "Umem" (as RedBand-GB reads it: a header row naming the columns, then a
--- row a heap); KB free and the largest free block, or nil.
function P.meminfo()
  local txt = P.read_file('/proc/meminfo')
  if not txt then return nil end
  local head, best
  for line in txt:gmatch('[^\n]+') do
    local words = {}
    for w in line:gmatch('%S+') do words[#words + 1] = w end
    if not head and line:find('free') and not line:find('%d') then head = words
    elseif head then
      local nums, name = {}, nil
      for _, w in ipairs(words) do local n = tonumber(w) if n then nums[#nums + 1] = n else name = w:gsub(':', '') end end
      if #nums >= 3 then
        local row = { name = name }
        for i, h in ipairs(head) do row[h] = nums[i] end
        if row.free and (name == 'Umem' or (not best and name ~= 'Kmem')) then best = row end
      end
    end
  end
  if not best then return nil end
  return best.free // 1024, (best.maxfree or best.largest or best.free) // 1024
end
--- P.note(where): a line (time, where; W free KB, N largest free block KB, L Lua heap KB; C our callbacks' share
--- of the time since the last line, M the longest one in ms) into a small file in /data, the last six kept, so
--- the line before a restart survives it; P.note() adds one where it is. Under 2 MB free the Lua heap is
--- collected at once (RedBand-GB keeps the band's memory free)
P.where = 'TARCZA'
P.BOX = P.SAVE_DIR .. 'timecraft_box.txt'
local box, since = {}, os.time()
function P.note(where)
  if where then
    where = where:upper()
    if where == P.where then return end
    P.where = where
  end
  local free, big = P.meminfo()
  if free and free < 2048 then pcall(collectgarbage) free, big = P.meminfo() end
  local ok, lua = pcall(collectgarbage, 'count')
  local now = os.time()
  local busy = math.floor(100 * P.busy / math.max(1, now - since))
  box[#box + 1] = string.format('%s %s W%s N%s L%d C%d M%d', os.date('%H:%M:%S'), P.where, free or '?', big or '?',
    ok and math.floor(lua) or 0, math.min(busy, 999), math.floor(P.worst * 1000))
  P.busy, P.worst, since = 0, 0, now
  if #box > 6 then table.remove(box, 1) end
  pcall(function() local f = io.open(P.BOX, 'wb') if f then f:write(table.concat(box, '\n')) f:close() end end)
end

--- Subscribe to dataman sources; fn(name, value) with the x256 scaling removed.
--- Falls back to os.date for time/date when dataman is missing (desktop runs).
function P.subscribe(parent, names, fn)
  local ok, dm = pcall(require, 'dataman')
  if not ok or type(dm) ~= 'table' or not dm.subscribe then return false end
  for _, name in ipairs(names) do
    local anchor = P.box(parent, 0, 0, 1, 1)
    guard(dm.subscribe, name, anchor, function(_, v) guard(fn, name, (tonumber(v) or 0) // 256) end)
  end
  return true
end

--- The band's UTC offset in hours at time t, summer time included: os.date('%z') ("+0100"), verified
--- on the band 2026-12-17 (docs/research/band10-platform.md). nil where it is not given.
function P.zone(t)
  local ok, z = pcall(os.date, '%z', t)
  local sg, h, m = (ok and type(z) == 'string' and z or ''):match('^([+-])(%d%d)(%d%d)$')
  if sg then return (sg == '-' and -1 or 1) * (tonumber(h) + tonumber(m) / 60) end
end
--- Its standard offset (no summer time): the smaller of mid-January's and mid-July's
function P.std_zone()
  local y = P.year()
  local a, b = P.zone(os.time({ year = y, month = 1, day = 15, hour = 12 })), P.zone(os.time({ year = y, month = 7, day = 15, hour = 12 }))
  return a and b and math.min(a, b)
end

function P.year()
  local ok, t = pcall(os.date, '*t')
  return ok and t.year or 2026
end

return P
