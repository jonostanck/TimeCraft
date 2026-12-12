-- Headless stand-in for the band's dataman service. Values are scaled x256 like the device.
local M = { values = { timeHourHigh = 1, timeHourLow = 2, timeMinuteHigh = 4, timeMinuteLow = 8,
  dateDay = 11, dateMonth = 12, dateWeek = 4, healthStepCount = 4732, systemStatusBattery = 82 }, subs = {} }
function M.subscribe(name, obj, cb)
  M.subs[#M.subs + 1] = { name = name, obj = obj, cb = cb }
  if M.values[name] then cb(obj, M.values[name] * 256) end
end
function M.push(name, v)
  M.values[name] = v
  for _, s in ipairs(M.subs) do if s.name == name then s.cb(s.obj, v * 256) end end
end
return M
