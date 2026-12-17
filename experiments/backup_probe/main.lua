-- Backup probe face (docs/research/phone-backup-routes.md, tests 2, 3, 6, 9). It never touches the
-- game's save. Results are printed on screen; a tap anywhere runs the tests again.
local lvgl = require('lvgl')
local base = rawget(_G, 'SCRIPT_PATH') or ''
if base ~= '' and base:sub(-1) ~= '/' then base = base .. '/' end
local PKG = 'com.timecraft.backupprobe'
local DIRS = { '/data/quickapp/files/' .. PKG .. '/', '/data/files/' .. PKG .. '/' }
local MARK = 'TCMARK-4729'

local root = lvgl.Object(nil, { x = 0, y = 0, w = 212, h = 520, bg_color = 0x1D1828, bg_opa = lvgl.OPA(100),
  border_width = 0, radius = 0, pad_all = 0 })
local font
pcall(function() font = lvgl.Font('MiSans-Regular', 14, 'normal') end)
local text = lvgl.Label(root, { x = 14, y = 40, w = 184, text = '...', text_color = 0xFFF8EC, bg_opa = 0 })
if font then pcall(function() text:set({ text_font = font }) end) end

local function read(path)
  local f, err = io.open(path, 'rb')
  if not f then return 'NO (' .. tostring(err) .. ')' end
  local s = f:read('a') or '' f:close()
  return 'OK "' .. s:sub(1, 40) .. '"'
end
local function write(path, s)
  local f, err = io.open(path, 'wb')
  if not f then return 'NO (' .. tostring(err) .. ')' end
  local ok = f:write(s) f:close()
  return ok and 'OK' or 'NO (write)'
end
local function list(path) -- names in a folder (NuttX marks folders with a leading '/')
  if not (lvgl.fs and lvgl.fs.open_dir) then return 'no lvgl.fs' end
  local ok, dir, msg = pcall(lvgl.fs.open_dir, path)
  if not ok or not dir then return 'NO (' .. tostring(ok and msg or dir) .. ')' end
  local out = {}
  while #out < 12 do
    local d = dir:read()
    if not d then break end
    out[#out + 1] = d
  end
  dir:close()
  return #out .. ': ' .. table.concat(out, ' ')
end

local function run()
  local L, stamp = { 'BACKUP TEST 0.1  (tap = again)' }, 'FACE ' .. os.date('%Y-%m-%d %H:%M:%S')
  local function say(s) L[#L + 1] = s end
  say('T2 face reads the app file:')
  for _, d in ipairs(DIRS) do say(' ' .. d:sub(7, 20) .. '.. ' .. read(d .. 'probe.txt')) end
  say('T3 face writes for the app:')
  for _, d in ipairs(DIRS) do say(' ' .. d:sub(7, 20) .. '.. ' .. write(d .. 'from_face.txt', stamp)) end
  say('dir quickapp/files: ' .. list('/data/quickapp/files'))
  say('dir app: ' .. list(DIRS[1]))
  say('T6 own package file: ' .. read(base .. 'restore.txt'))
  say('T9 marker ' .. MARK .. ':')
  print(MARK .. ' print')
  say(' /data/log: ' .. write('/data/log/tc_mark.txt', MARK))
  say(' /tmp: ' .. write('/tmp/tc_mark.txt', MARK))
  say('dir /data/log: ' .. list('/data/log'))
  local ok, e = pcall(function() text:set({ text = table.concat(L, '\n') }) end)
  if not ok then print(e) end
end

root:add_flag(lvgl.FLAG.CLICKABLE)
root:onClicked(function() run() end)
run()
