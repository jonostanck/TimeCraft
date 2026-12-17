-- Separate Band 10 graphics probe. No TimeCraft game state or saves are accessed.
local lvgl = require('lvgl')
local base = rawget(_G, 'SCRIPT_PATH') or ''
if base ~= '' and base:sub(-1) ~= '/' then base = base .. '/' end
local function box(parent, x, y, w, h, color)
  local o = lvgl.Object(parent, { x = x, y = y, w = w, h = h, bg_color = color or 0,
    bg_opa = lvgl.OPA(color and 100 or 0), border_width = 0, radius = 0, pad_all = 0 })
  pcall(function() o:clear_flag(lvgl.FLAG.SCROLLABLE) end)
  return o
end
local root = box(nil, 0, 0, 212, 520, 0x10141b)
local font
pcall(function() font = lvgl.Font('MiSans-Regular', 14, 'normal') end)
local function label(parent, x, y, w, text)
  local o = lvgl.Label(parent, { x = x, y = y, w = w, text = text, text_color = 0xffffff,
    bg_opa = 0, border_width = 0 })
  if font then pcall(function() o:set({ text_font = font }) end) end
  return o
end
local function background(parent, y)
  for n = 0, 3 do box(parent, 104 + 20 * n, y, 20, 48, n % 2 == 0 and 0xffffff or 0x253b59) end
end
local function image(parent, y, filename)
  local ok, img = pcall(lvgl.Image, parent, { x = 104, y = y, src = base .. filename })
  if ok and img then return img end
  label(parent, 105, y + 15, 70, 'ERR')
  return nil
end
local first = box(root, 0, 0, 212, 450)
local second = box(root, 0, 0, 212, 450)
pcall(function() second:add_flag(lvgl.FLAG.HIDDEN) end)
label(first, 20, 42, 172, 'IMAGE TEST 1/2')
local rows = {
  { 'BIN control', 'control.bin' }, { 'PNG RGBA', 'rgba.png' },
  { 'PNG palette', 'palette.png' }, { 'PNG RGB', 'rgb.png' }, { 'JPEG RGB', 'photo.jpg' },
}
local objects = {}
for i, row in ipairs(rows) do
  local y = 78 + (i - 1) * 70
  label(first, 12, y + 14, 88, row[1])
  background(first, y)
  local img = image(first, y, row[2])
  if img then objects[#objects + 1] = img end
end
label(second, 20, 42, 172, 'IMAGE TEST 2/2')
label(second, 12, 100, 88, 'PNG normal')
background(second, 86)
local normal = image(second, 86, 'rgba.png')
label(second, 12, 180, 88, 'PNG x2')
background(second, 166)
local scaled = image(second, 166, 'small.png')
if scaled then
  pcall(function() scaled:set({ zoom = 512 }) end)
  pcall(function() scaled:set({ antialias = false }) end)
end
label(second, 12, 260, 88, 'PNG opa 50%')
background(second, 246)
local faded = image(second, 246, 'rgba.png')
if faded then pcall(function() faded:set({ opa = 128 }) end) end
label(second, 12, 332, 180, 'Animation: square moves')
local moving = box(second, 24, 365, 18, 18, 0x3ddbd9)
local frame = 0
local timer = lvgl.Timer({ period = 100, cb = function()
  frame = (frame + 1) % 28
  pcall(function() moving:set({ x = 24 + frame * 5 }) end)
end })
local button = box(root, 24, 455, 164, 40, 0x344c65)
label(button, 42, 9, 100, 'NEXT')
local page = 1
local function next_page()
  page = page == 1 and 2 or 1
  pcall(function()
    if page == 1 then first:clear_flag(lvgl.FLAG.HIDDEN) second:add_flag(lvgl.FLAG.HIDDEN)
    else first:add_flag(lvgl.FLAG.HIDDEN) second:clear_flag(lvgl.FLAG.HIDDEN) end
  end)
end
pcall(function() button:add_flag(lvgl.FLAG.CLICKABLE) button:onevent(lvgl.EVENT.CLICKED, next_page) end)
function pageOnPause() pcall(function() timer:pause() end) end
function pageOnResume() pcall(function() timer:resume() end) end
function ScreenStateChangedCB(_, now) if now == 'ON' then pageOnResume() else pageOnPause() end end
if rawget(_G, 'TC_TEST') then TC_IMAGE_PROBE = { root = root, images = objects, rows = rows,
  button = button, first = first, second = second, scaled = scaled, faded = faded, moving = moving } end
