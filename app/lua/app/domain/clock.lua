-- Pure clock logic for the watchface: digits, day/night phase, localized date text.
-- No LVGL, no device access: tested on the host with lua5.4.
local M = {}

-- Approximate local sunrise/sunset (decimal hours, local time incl. DST) for central Europe,
-- per month. Good enough to pick day/night art; not an astronomical calculation.
local SUNRISE = { 7.7, 7.1, 6.1, 6.0, 5.1, 4.6, 4.8, 5.6, 6.4, 7.1, 6.8, 7.6 }
local SUNSET = { 15.9, 16.8, 17.7, 19.6, 20.4, 20.9, 20.8, 20.0, 19.0, 17.9, 16.0, 15.6 }

--- @return 'day'|'night'
function M.phase(hour, minute, month)
  local t = hour + minute / 60
  local m = math.max(1, math.min(12, month or 6))
  if t >= SUNRISE[m] and t < SUNSET[m] then return 'day' end
  return 'night'
end

local TWILIGHT = 0.5 -- hours on each side of sunrise/sunset over which day and night cross-fade

local function smooth(x) x = math.max(0, math.min(1, x)) return x * x * (3 - 2 * x) end

--- How much of the night scene shows: 0 = full day, 1 = full night, smooth in between
--- (dusk and dawn last 2*TWILIGHT hours, centred on sunset and sunrise).
function M.night_level(hour, minute, month)
  local t = hour + minute / 60
  local m = math.max(1, math.min(12, month or 6))
  local dusk = smooth((t - (SUNSET[m] - TWILIGHT)) / (2 * TWILIGHT))
  local dawn = 1 - smooth((t - (SUNRISE[m] - TWILIGHT)) / (2 * TWILIGHT))
  if t < 12 then return dawn end
  return dusk
end

--- Where the sun or moon is on its trip across the sky: which body and progress 0..1
--- (sun: sunrise -> sunset; moon: sunset -> next sunrise).
function M.sky(hour, minute, month)
  local t = hour + minute / 60
  local m = math.max(1, math.min(12, month or 6))
  local rise, set = SUNRISE[m], SUNSET[m]
  if t >= rise and t < set then return 'sun', (t - rise) / (set - rise) end
  local night = 24 - set + rise
  local since = t >= set and (t - set) or (t + 24 - set)
  return 'moon', since / night
end

--- Point on a half-ellipse sky arc: progress f 0..1 from the left horizon to the right one.
function M.arc(f, cx, rx, horizon, peak)
  local a = math.pi * (1 - math.max(0, math.min(1, f)))
  return math.floor(cx + rx * math.cos(a) + 0.5), math.floor(horizon - (horizon - peak) * math.sin(a) + 0.5)
end

--- Four digits of HH:MM (24 h, leading zero).
function M.digits(hour, minute)
  return hour // 10, hour % 10, minute // 10, minute % 10
end

--- Localized short date, e.g. "CZW 11 GRU" / "THU 11 DEC".
--- @param loc table locale with weekday_short[1..7] (1 = Sunday, like os.date wday) and month_short[1..12]
function M.date_text(loc, wday, day, month)
  return string.format('%s %d %s', loc.weekday_short[wday], day, loc.month_short[month])
end

--- Full date ("SOBOTA, 15 GRUDNIA"; owner v0.6.4: fits in the small font). loc.weekday / loc.month.
function M.date_long(loc, wday, day, month, short_month)
  return string.format('%s, %d %s', loc.weekday[wday], day, (short_month and loc.month_short or loc.month)[month])
end

--- Return time after a break, as text "HH:MM" (used by the break screen to teach clock reading).
function M.hhmm(hour, minute)
  return string.format('%02d:%02d', hour, minute)
end

--- Day of week for a Gregorian date, 1 = Sunday .. 7 = Saturday (same as os.date wday).
function M.weekday(year, month, day)
  local t = { 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 }
  if month < 3 then year = year - 1 end
  return (year + year // 4 - year // 100 + year // 400 + t[month] + day) % 7 + 1
end

--- Step count as plain digits (Polish style for 4-5 digit numbers: 6482, 12345).
function M.group(n)
  return tostring(math.max(0, math.floor(n or 0)))
end

--- Parallax offset for a layer: smooth ping-pong between 0 and -range over `period` ticks.
function M.pingpong(tick, period, range)
  local a = (tick % period) / period * 2 * math.pi
  return -math.floor((1 - math.cos(a)) / 2 * range + 0.5)
end

return M
