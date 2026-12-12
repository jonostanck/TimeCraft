-- TimeCraft PROBE v0.0.1 — hardware capability check for Xiaomi Smart Band 10.
-- Three pages (NEXT button): INFO (runtime, data sources, saving), GFX (image formats, zoom,
-- sprite animation, glow, parallax, fps), INPUT (touch, long press, gestures, fonts).
-- Every probe is wrapped in pcall; a failing probe shows "ERR" instead of crashing the face.
local lvgl = require('lvgl')
local W, H = 212, 520
local VERSION = '0.0.1'

local function dir()
  local p = rawget(_G, 'SCRIPT_PATH') or ''
  if p ~= '' and p:sub(-1) ~= '/' then p = p .. '/' end
  return p
end
local A = dir()

local results = {}            -- key -> short text, also written to the report file
local function note(k, v) results[k] = tostring(v) end

local function try(fn, ...)
  local ok, r = pcall(fn, ...)
  if ok then return r end
  return nil, r
end

local function set(o, props)
  for k, v in pairs(props) do pcall(function() o:set({ [k] = v }) end) end
end

local fonts = {}
local function font(size, family)
  local key = (family or 'r') .. size
  if fonts[key] == nil then
    local f = try(lvgl.Font, family or 'MiSans-Regular', size, 'normal')
    if not f then f = try(lvgl.Font, 'montserrat', size, 'normal') end
    fonts[key] = f or false
  end
  return fonts[key] or nil
end

local function box(parent, x, y, w, h, color, radius)
  local o = lvgl.Object(parent, { x = x, y = y, w = w, h = h, bg_color = color or 0,
    bg_opa = lvgl.OPA(color and 100 or 0), border_width = 0, radius = radius or 0, pad_all = 0 })
  pcall(function() o:clear_flag(lvgl.FLAG.SCROLLABLE) end)
  return o
end

local function label(parent, x, y, w, text, size, color)
  local l = lvgl.Label(parent, { x = x, y = y, w = w, text = text, text_color = color or 0xF5EDD8,
    bg_opa = 0, border_width = 0 })
  local f = font(size or 14)
  if f then set(l, { text_font = f }) end
  return l
end

local function image(parent, x, y, file)
  local img = lvgl.Image(parent, { x = x, y = y, src = A .. file })
  pcall(function() img:clear_flag(lvgl.FLAG.CLICKABLE) end)
  return img
end

local function on(obj, ev, fn)
  pcall(function()
    obj:add_flag(lvgl.FLAG.CLICKABLE)
    obj:onevent(ev, function(...)
      local ok, err = pcall(fn, ...)
      if not ok then note('cb_error', err) end
    end)
  end)
end

-- ---------------------------------------------------------------------------------------
-- Persistence: launch counter, written atomically (tmp -> read back -> rename)
-- ---------------------------------------------------------------------------------------
local SAVE_DIRS = { '/data/', A }
local function read_file(p)
  local f = io.open(p, 'r')
  if not f then return nil end
  local s = f:read('a')
  f:close()
  return s
end
local function write_atomic(p, s)
  local tmp = p .. '.tmp'
  local f = io.open(tmp, 'w')
  if not f then return false, 'open' end
  f:write(s)
  f:close()
  if read_file(tmp) ~= s then return false, 'verify' end
  os.remove(p)
  if not os.rename(tmp, p) then return false, 'rename' end
  return true
end
local launches, saveWhere = 0, 'none'
for _, d in ipairs(SAVE_DIRS) do
  local p = d .. 'timecraft_probe.txt'
  local n = tonumber((read_file(p) or ''):match('launches=(%d+)') or '0')
  local ok = try(write_atomic, p, 'launches=' .. (n + 1) .. '\n')
  if ok then launches, saveWhere = n + 1, d break end
end
note('save', saveWhere .. ' #' .. launches)

local function meminfo()
  local s = read_file('/proc/meminfo') or ''
  local free = s:match('Umem%s+%d+%s+%d+%s+(%d+)') or s:match('(%d+)')
  return free and (math.floor(tonumber(free) / 1024) .. 'K') or '?'
end

-- ---------------------------------------------------------------------------------------
-- Root and pages
-- ---------------------------------------------------------------------------------------
local root = box(nil, 0, 0, W, H, 0x000000)
pcall(function() root:add_flag(lvgl.FLAG.EVENT_BUBBLE) end)
local title = label(root, 20, 22, 172, 'TIMECRAFT PROBE ' .. VERSION, 16, 0x8AC653)
local pages, current = {}, 1
for i = 1, 3 do
  pages[i] = box(root, 0, 50, W, 380)
  if i > 1 then pcall(function() pages[i]:add_flag(lvgl.FLAG.HIDDEN) end) end
end

-- ---- page 1: INFO -------------------------------------------------------------------------
local info = label(pages[1], 20, 0, 172, '...', 14)
local dm_values = {}
local DM = { 'timeHourHigh', 'timeHourLow', 'timeMinuteHigh', 'timeMinuteLow', 'dateDay', 'dateMonth',
  'dateWeek', 'healthStepCount', 'systemStatusBattery', 'healthCalorieValue', 'healthStandCount',
  'healthExerciseDuration', 'healthHeartRate' }
local anchors = {}
local dmOk = false
pcall(function()
  local ok, dm = pcall(require, 'dataman')
  if not ok or type(dm) ~= 'table' or not dm.subscribe then note('dataman', 'missing') return end
  for _, name in ipairs(DM) do
    local anchor = box(pages[1], 0, 0, 1, 1)   -- one subscriber object per source
    anchors[#anchors + 1] = anchor
    local ok2 = pcall(dm.subscribe, name, anchor, function(_, v)
      dm_values[name] = (tonumber(v) or 0) // 256
    end)
    if not ok2 then dm_values[name] = 'ERR' end
  end
  dmOk = true
end)

local modules = {}
for _, m in ipairs({ 'dataman', 'topic', 'vibrator', 'screen', 'navigator' }) do
  modules[#modules + 1] = m .. (pcall(require, m) and '+' or '-')
end
local feats = {}
for _, k in ipairs({ 'Canvas', 'Anim', 'ImageLabel', 'indev', 'fs', 'Font', 'Timer' }) do
  feats[#feats + 1] = k .. ((rawget(lvgl, k) ~= nil or try(function() return lvgl[k] end)) and '+' or '-')
end

local function v(name) local x = dm_values[name] return x == nil and '-' or tostring(x) end
local function refresh_info()
  local t = os.date('*t')
  local lines = {
    _VERSION .. '  res ' .. tostring(try(lvgl.HOR_RES) or '?') .. 'x' .. tostring(try(lvgl.VER_RES) or '?'),
    'os.date ' .. string.format('%02d:%02d %02d.%02d', t.hour, t.min, t.day, t.month),
    'dm time ' .. v('timeHourHigh') .. v('timeHourLow') .. ':' .. v('timeMinuteHigh') .. v('timeMinuteLow')
      .. ' d' .. v('dateDay') .. '.' .. v('dateMonth') .. ' w' .. v('dateWeek'),
    'steps ' .. v('healthStepCount') .. '  batt ' .. v('systemStatusBattery'),
    'kcal ' .. v('healthCalorieValue') .. '  stand ' .. v('healthStandCount'),
    'exercise ' .. v('healthExerciseDuration') .. '  hr ' .. v('healthHeartRate'),
    'mem free ' .. meminfo(),
    'save ' .. results.save,
    table.concat(modules, ' '),
    table.concat(feats, ' '),
    'path ' .. (A ~= '' and A:sub(-26) or '(none)'),
  }
  set(info, { text = table.concat(lines, '\n') })
end

-- ---- page 2: GFX --------------------------------------------------------------------------
local g = pages[2]
local scene = box(g, 20, 0, 172, 150, 0x0C1228)         -- parallax window (clips children)
local sky = image(scene, 0, -200, 'sky.bin')
local far = image(scene, 0, 40, 'mountains_far.bin')
local near = image(scene, 0, 90, 'trees_near.bin')
local glow = image(scene, 62, 52, 'glow.bin')
local torch = image(scene, 78, 68, 'torch_x1.bin')

label(g, 20, 156, 172, 'zoom x3 | pre x3 | rle | i8', 12, 0xB9B6AD)
local z = image(g, 20, 176, 'grass_i4.bin')                -- native 16x16, scaled by LVGL
pcall(function() z:set({ zoom = 768 }) end)                -- 256 = 1x
pcall(function() z:set({ antialias = false }) end)
pcall(function() z:set({ pivot = { x = 0, y = 0 } }) end)
image(g, 72, 176, 'grass_x3_i4.bin')
image(g, 124, 176, 'grass_x3_rle.bin')
image(g, 20, 232, 'grass_x3_i8.bin')
-- sprite animation A: image larger than its box, moved by offset_x
local animA = image(g, 72, 232, 'emerald_strip.bin')
pcall(function() animA:set({ w = 48, h = 48 }) end)
-- sprite animation B: clipping container, strip moved inside
local clip = box(g, 124, 232, 48, 48)
local animB = image(clip, 0, 0, 'emerald_strip.bin')
local fpsLabel = label(g, 20, 290, 172, 'fps -', 14)

local frame, t0, frames = 0, os.clock(), 0
local farX, nearX = 0, 0
local gfxTimer = lvgl.Timer({ period = 66, cb = function()
  pcall(function()
    frame = frame + 1
    frames = frames + 1
    farX = (farX - 0.5) % 212
    nearX = (nearX - 1.5) % 212
    far:set({ x = -math.floor(farX) })
    near:set({ x = -math.floor(nearX) })
    if frame % 2 == 0 then
      local f = (frame // 2) % 4
      pcall(function() animA:set({ offset_x = -f * 48 }) end)
      animB:set({ x = -f * 48 })
    end
    pcall(function() glow:set({ opa = 150 + (frame * 37 % 5) * 20 }) end)
    local dt = os.clock() - t0
    if dt >= 2 then
      set(fpsLabel, { text = string.format('fps %.1f (clock dt %.2f)', frames / dt, dt) })
      note('fps', string.format('%.1f', frames / dt))
      t0, frames = os.clock(), 0
    end
  end)
end })
pcall(function() gfxTimer:pause() end)

-- ---- page 3: INPUT ------------------------------------------------------------------------
local p3 = pages[3]
local pad = box(p3, 20, 0, 172, 170, 0x302A28, 8)
local padText = label(pad, 10, 10, 152, 'TAP / HOLD / SWIPE', 14)
local taps, holds = 0, 0
local function touch_text(extra)
  local pt = '-'
  pcall(function()
    local p = lvgl.indev.get_act():get_point()
    pt = (p.x or p[1] or '?') .. ',' .. (p.y or p[2] or '?')
  end)
  local gd = '-'
  pcall(function() gd = tostring(lvgl.indev.get_act():get_gesture_dir()) end)
  set(padText, { text = 'taps ' .. taps .. '  holds ' .. holds .. '\npoint ' .. pt .. '\ngesture ' .. gd .. '\n' .. (extra or '') })
end
on(pad, lvgl.EVENT.CLICKED, function() taps = taps + 1 touch_text('clicked') end)
on(pad, lvgl.EVENT.LONG_PRESSED, function() holds = holds + 1 touch_text('long press') end)
on(pad, lvgl.EVENT.PRESSED, function() touch_text('pressed') end)
pcall(function() on(pad, lvgl.EVENT.GESTURE, function() touch_text('GESTURE event') end) end)

local fy = 180
for _, spec in ipairs({ { 'MiSans-Regular', 14 }, { 'MiSans-Regular', 20 }, { 'MiSans-Bold', 20 }, { 'MiSans-Demibold', 26 } }) do
  local l = lvgl.Label(p3, { x = 20, y = fy, w = 172, text = 'Zażółć gęślą 12:48', text_color = 0xF5EDD8, bg_opa = 0 })
  local f = try(lvgl.Font, spec[1], spec[2], 'normal')
  if f then set(l, { text_font = f }) else set(l, { text = spec[1] .. ' ERR' }) end
  fy = fy + spec[2] + 12
end

-- ---- navigation -----------------------------------------------------------------------------
local nextBtn = box(root, 36, 440, 140, 52, 0x478B37, 10)
local nextText = label(nextBtn, 0, 14, 140, 'NEXT  1/3', 18)
set(nextText, { text_align = 2 })
local function show(i)
  for k = 1, 3 do
    pcall(function()
      if k == i then pages[k]:clear_flag(lvgl.FLAG.HIDDEN) else pages[k]:add_flag(lvgl.FLAG.HIDDEN) end
    end)
  end
  current = i
  set(nextText, { text = 'NEXT  ' .. i .. '/3' })
  pcall(function() if i == 2 then gfxTimer:resume() else gfxTimer:pause() end end)
  if i == 1 then refresh_info() end
end
on(nextBtn, lvgl.EVENT.CLICKED, function() show(current % 3 + 1) end)

local function write_report()
  local lines = {}
  for k, val in pairs(results) do lines[#lines + 1] = k .. '=' .. val end
  for k, val in pairs(dm_values) do lines[#lines + 1] = 'dm.' .. k .. '=' .. tostring(val) end
  pcall(write_atomic, (saveWhere ~= 'none' and saveWhere or '/tmp/') .. 'timecraft_probe_report.txt', table.concat(lines, '\n'))
end

local infoTimer = lvgl.Timer({ period = 1000, cb = function()
  pcall(function() if current == 1 then refresh_info() end end)
end })
refresh_info()

pageOnPause = function()
  pcall(function() gfxTimer:pause() infoTimer:pause() write_report() end)
end
pageOnResume = function()
  pcall(function() infoTimer:resume() if current == 2 then gfxTimer:resume() end end)
end
function ScreenStateChangedCB(pre, now, reason)
  if now == 'ON' then pageOnResume() else pageOnPause() end
end

if rawget(_G, 'TC_TEST') then
  TC_PROBE = { frame = function() return frame end, show = show, pages = pages, results = results, gfxTimer = gfxTimer, pad = pad, refresh = refresh_info }
end
