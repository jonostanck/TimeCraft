-- Pure clock logic for the watchface: digits, day/night phase, localized date text.
-- No LVGL, no device access: tested on the host with lua5.4.
local M = {}

--- Real local sunrise and sunset (decimal hours) for a date and a place from content/places
--- ({ id, pl, en, lat, lon, standard utc offset }), by the NOAA solar equations: no internet. zone: the
--- band's UTC offset that day in hours, summer time included (owner 2026-12-17: the clock is the band's;
--- the city gives only where); without it the place's standard offset. Midnight sun: 0, 24; polar night: 12, 12.
function M.sun(year, month, day, place, zone)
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
  zone = zone or place[6]
  local noon = (720 - 4 * place[5] - eqt) / 60 + zone
  return noon - ha / 15, noon + ha / 15
end

--- The city for the sun when the parent picked none (owner 2026-12-18): the first in the list (content/
--- places: Warsaw first) whose standard offset is the band's (std); none known: the id given
function M.guess(places, std, id)
  for _, c in ipairs(places) do for _, p in ipairs(c[4]) do if p[6] == std then return p[1] end end end
  return id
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

--- Four digits of HH:MM (24 h, leading zero; h12: 1-12, the first digit nil when 0).
function M.digits(hour, minute, h12)
  if h12 then
    hour = (hour + 11) % 12 + 1
    return hour >= 10 and 1 or nil, hour % 10, minute // 10, minute % 10
  end
  return hour // 10, hour % 10, minute // 10, minute % 10
end

-- FORMAT GODZINY (owner board time_format, 2026-12-18): the parent's 12 or 24; unset (AUTOMATYCZNIE) the
-- band's own setting, which no known device API gives: the city's region then (12 h in these countries)
M.H12 = {}
for id in ('washington new_york chicago denver phoenix los_angeles anchorage honolulu ottawa halifax winnipeg '
  .. 'calgary vancouver canberra adelaide brisbane darwin perth wellington delhi islamabad dhaka manila '
  .. 'kuala_lumpur riyadh cairo'):gmatch('%S+') do M.H12[id] = true end
--- true for the 12-hour clock
function M.h12(fmt, place) if fmt then return fmt == 12 end return M.H12[place] == true end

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

return M
