-- Pure clock logic for the watchface: digits, day/night phase, localized date text.
-- No LVGL, no device access: tested on the host with lua5.4.
local M = {}

-- Summer time rules: first and last day (month, which Sunday: 1 = first, -1 = last; day counts from it)
local DST = { eu = { 3, -1, 10, -1 }, us = { 3, 2, 11, 1 }, south = { 10, 1, 4, 1 } }

local function sunday(year, month, n) -- the day of the n-th (-1: last) Sunday of a month
  local last = ({ 31, (year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0)) and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[month]
  if n > 0 then return (8 - M.weekday(year, month, 1)) % 7 + 1 + 7 * (n - 1) end
  return last - (M.weekday(year, month, last) - 1)
end

local function summer(rule, year, month, day)
  local r = DST[rule]
  if not r then return false end
  local now, a, b = month * 100 + day, r[1] * 100 + sunday(year, r[1], r[2]), r[3] * 100 + sunday(year, r[3], r[4])
  if a < b then return now >= a and now < b end
  return now >= a or now < b -- southern summer runs over the new year
end

--- Real local sunrise and sunset (decimal hours) for a date and a place from content/places
--- ({ id, pl, en, lat, lon, utc offset, summer rule }), by the NOAA solar equations: no internet.
--- Midnight sun: 0, 24; polar night: 12, 12.
function M.sun(year, month, day, place)
  local doy = day + ({ 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 })[month]
  local g = 2 * math.pi / 365 * (doy - 1)
  local decl = 0.006918 - 0.399912 * math.cos(g) + 0.070257 * math.sin(g) - 0.006758 * math.cos(2 * g)
    + 0.000907 * math.sin(2 * g) - 0.002697 * math.cos(3 * g) + 0.00148 * math.sin(3 * g)
  local eqt = 229.18 * (0.000075 + 0.001868 * math.cos(g) - 0.032077 * math.sin(g) - 0.014615 * math.cos(2 * g)
    - 0.040849 * math.sin(2 * g))
  local lat = math.rad(place[4])
  local c = math.cos(math.rad(90.833)) / (math.cos(lat) * math.cos(decl)) - math.tan(lat) * math.tan(decl)
  if c >= 1 then return 12, 12 end
  if c <= -1 then return 0, 24 end
  local ha = math.deg(math.acos(c))
  local zone = place[6] + (summer(place[7], year, month, day) and 1 or 0)
  local noon = (720 - 4 * place[5] - eqt) / 60 + zone
  return noon - ha / 15, noon + ha / 15
end

--- Is minute m of the day (0-1439) in the span from a to b (minutes; it may cross midnight)?
function M.within(m, a, b) if a <= b then return m >= a and m < b end return m >= a or m < b end

local TWILIGHT = 0.5 -- hours on each side of sunrise/sunset over which day and night cross-fade

local function smooth(x) x = math.max(0, math.min(1, x)) return x * x * (3 - 2 * x) end

--- How much of the night scene shows: 0 = full day, 1 = full night, smooth in between
--- (dusk and dawn last 2*TWILIGHT hours, centred on sunset and sunrise).
function M.night_level(hour, minute, rise, set)
  if set - rise >= 24 then return 0 end
  if set <= rise then return 1 end
  local t = hour + minute / 60
  if t < (rise + set) / 2 then return 1 - smooth((t - (rise - TWILIGHT)) / (2 * TWILIGHT)) end
  return smooth((t - (set - TWILIGHT)) / (2 * TWILIGHT))
end

--- Where the sun or moon is on its trip across the sky: which body and progress 0..1
--- (sun: sunrise -> sunset; moon: sunset -> next sunrise; midnight sun and polar night: noon to noon).
function M.sky(hour, minute, rise, set)
  local t = hour + minute / 60
  if set - rise >= 24 then return 'sun', ((t + 12) % 24) / 24 end
  if set <= rise then return 'moon', ((t + 12) % 24) / 24 end
  if t >= rise and t < set then return 'sun', (t - rise) / (set - rise) end
  return 'moon', ((t - set) % 24) / (24 - set + rise)
end

--- Progress along the sky arc for time progress f when only the stretch a..b of the arc is seen: the
--- body crosses the hidden ends in the first and last HIDDEN of its time and spends the rest in view.
local HIDDEN = 0.08
function M.seen(f, a, b)
  if f < HIDDEN then return a * f / HIDDEN end
  if f > 1 - HIDDEN then return b + (1 - b) * (f - 1 + HIDDEN) / HIDDEN end
  return a + (b - a) * (f - HIDDEN) / (1 - 2 * HIDDEN)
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
--- "ND, 13 GRU", as the preview's "TUE, APR 15"
function M.date_text(loc, wday, day, month)
  return string.format('%s, %d %s', loc.weekday_short[wday], day, loc.month_short[month])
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
