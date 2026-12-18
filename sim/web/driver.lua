-- Browser simulator driver (runs in Fengari next to the mock LVGL and the bundled face).
-- JS calls the SIM_* globals; the face itself is the unchanged bundled main.lua (SIM_main).
TC_TEST = true
SCRIPT_PATH = ''
utf8 = nil -- like the band (fw 3.2.8)
local lvgl = require('lvgl')
local dm = require('dataman')
local scene = require('scene')
local started = false
-- wrist tilt for the face (platform.tilt_open uses SIM_TILT instead of the accelerometer file)
local tiltX, tiltY = 0, 0
SIM_TILT = function() return tiltX, tiltY end
function SIM_set_tilt(x, y) tiltX, tiltY = x, y or 0 end
-- the band's compass heading for the KOMPAS game (platform.compass_open uses SIM_HEADING)
local heading = 0
SIM_HEADING = function() return heading end
function SIM_set_heading(d) heading = d end

function SIM_start(hour, min, day, month, steps, batt)
  dm.values.timeHourHigh, dm.values.timeHourLow = hour // 10, hour % 10
  dm.values.timeMinuteHigh, dm.values.timeMinuteLow = min // 10, min % 10
  dm.values.dateDay, dm.values.dateMonth = day, month
  dm.values.healthStepCount, dm.values.systemStatusBattery = steps, batt
  SIM_main()
  started = true
end

function SIM_time(hour, min)
  local v = { timeHourHigh = hour // 10, timeHourLow = hour % 10, timeMinuteHigh = min // 10, timeMinuteLow = min % 10 }
  for k, x in pairs(v) do if dm.values[k] ~= x then dm.push(k, x) end end
end

function SIM_set(name, v) if dm.values[name] ~= v then dm.push(name, v) end end
function SIM_tick() lvgl.tick(1) end
function SIM_frame() return table.concat(scene.dump(lvgl), '\n') end

local pressed
function SIM_down(x, y)
  pressed = scene.hit(lvgl, x, y)
  if pressed then pressed:fire(lvgl.EVENT.PRESSED) end
end
function SIM_up(x, y)
  if not pressed then return end
  local o = pressed
  pressed = nil
  o:fire(lvgl.EVENT.RELEASED)
  if scene.hit(lvgl, x, y) == o then o:fire(lvgl.EVENT.CLICKED) else o:fire(lvgl.EVENT.PRESS_LOST) end
end

-- the world on the watchface (as if chosen in the game's menu)
function SIM_biome(id)
  if not started then return end
  TC_APP.game.state.world = id
  TC_APP.face:set_look({ biome = id })
end

function SIM_screen(on)
  if on then pageOnResume() else pageOnPause() end
end

function SIM_status()
  if not started or not TC_APP then return '' end
  return 'v' .. TC_APP.version .. '  faza: ' .. tostring(TC_APP.face.phase) .. '  klatka: ' .. TC_APP.face.tick
    .. (#TC_APP.P.errors > 0 and ('\nBŁĘDY:\n' .. table.concat(TC_APP.P.errors, '\n')) or '')
end
