-- lua5.4 tests/clock_test.lua
package.path = 'app/lua/?.lua;' .. package.path
local clock = require('app.domain.clock')
local pl = require('app.content.locale_pl')
local en = require('app.content.locale_en')
local function eq(a, b, msg) assert(a == b, (msg or '') .. ': expected ' .. tostring(b) .. ', got ' .. tostring(a)) end

-- real sunrise and sunset (NOAA equations; checked against timeanddate.com, within ~5 minutes)
local P = {}
for _, c in ipairs(require('app.content.places')) do for _, p in ipairs(c[4]) do P[p[1]] = p end end
P.sydney = { 'sydney', '', '', -33.87, 151.21, 10 } -- (the formula's reference cities; the picker has capitals)
P.new_york = { 'new_york', '', '', 40.71, -74.01, -5 }
local function near(v, h, m, what) assert(math.abs(v - (h + m / 60)) < 6 / 60, what .. ': ' .. v) end
local rise, set = clock.sun(2026, 12, 11, P.warsaw)
near(rise, 7, 35, 'Warsaw sunrise 11 Dec') near(set, 15, 23, 'Warsaw sunset 11 Dec')
rise, set = clock.sun(2026, 6, 21, P.warsaw, 2) -- (the band's zone in summer)
near(rise, 4, 14, 'Warsaw sunrise 21 Jun (summer time)') near(set, 21, 1, 'Warsaw sunset 21 Jun')
rise, set = clock.sun(2026, 6, 21, P.sydney)
near(rise, 7, 0, 'Sydney sunrise 21 Jun (its winter)') near(set, 16, 54, 'Sydney sunset 21 Jun')
rise, set = clock.sun(2026, 12, 21, P.sydney, 11)
near(rise, 5, 41, 'Sydney sunrise 21 Dec (summer time)') near(set, 20, 5, 'Sydney sunset 21 Dec')
rise, set = clock.sun(2026, 7, 1, P.new_york, -4)
near(rise, 5, 29, 'New York sunrise 1 Jul') near(set, 20, 31, 'New York sunset 1 Jul')
local north = { 'x', '', '', 78.2, 15.6, 1 } -- Svalbard
-- no city picked: the first in the band's standard zone (owner 2026-12-18)
local places = require('app.content.places')
eq(clock.guess(places, 1, 'london'), 'warsaw', 'UTC+1: Warsaw') eq(clock.guess(places, 5.5, 'x'), 'colombo', 'UTC+5:30: the first in the list')
eq(clock.guess(places, nil, 'london'), 'london', 'zone unknown: the language default')
-- the band in London, the city Warsaw: Warsaw's sun in London's hours
rise = clock.sun(2026, 12, 11, P.warsaw, 0) near(rise, 6, 35, 'Warsaw sunrise in UTC')
rise, set = clock.sun(2026, 6, 21, north) eq(rise, 0) eq(set, 24, 'midnight sun')
rise, set = clock.sun(2026, 12, 21, north) eq(rise, 12) eq(set, 12, 'polar night')
eq(clock.night_level(12, 0, 0, 24), 0, 'midnight sun: always day') eq(clock.night_level(12, 0, 12, 12), 1, 'polar night')
-- smooth day/night: December in Warsaw
rise, set = clock.sun(2026, 12, 11, P.warsaw)
eq(clock.night_level(12, 0, rise, set), 0, 'noon is full day')
eq(clock.night_level(23, 0, rise, set), 1, 'late evening is full night')
eq(clock.night_level(3, 0, rise, set), 1, 'small hours are night')
local h = math.floor(set) local m = math.floor((set - h) * 60 + 0.5)
local mid = clock.night_level(h, m, rise, set)
assert(mid > 0.45 and mid < 0.55, 'half way at sunset: ' .. mid)
assert(clock.night_level(h, m - 15, rise, set) < mid and clock.night_level(h, m + 15, rise, set) > mid, 'dusk rises')
local body, f = clock.sky(11, 29, rise, set)
eq(body, 'sun'); assert(f > 0.45 and f < 0.55, 'sun near the top at midday: ' .. f)
body, f = clock.sky(2, 0, rise, set)
eq(body, 'moon'); assert(f > 0.5 and f < 0.75, 'moon past the top at 2 am: ' .. f)
assert(clock.seen(0, 0.3, 0.8) == 0 and clock.seen(1, 0.3, 0.8) == 1, 'the arc ends at the horizons')
assert(math.abs(clock.seen(0.08, 0.3, 0.8) - 0.3) < 1e-9 and math.abs(clock.seen(0.92, 0.3, 0.8) - 0.8) < 1e-9,
  'in view for all but the first and last 8 % of its time')
local x0, y0 = clock.arc(0, 106, 100, 250, 60)
local x1, y1 = clock.arc(0.5, 106, 100, 250, 60)
eq(x0, 6); eq(y0, 250); eq(x1, 106); eq(y1, 60)
local a, b, c, d = clock.digits(9, 5)
eq(a .. b .. c .. d, '0905', 'digits')
a, b, c, d = clock.digits(13, 45, true)
eq(tostring(a) .. b .. c .. d, 'nil145', '12 h: 1:45')
a = clock.digits(0, 5, true) eq(a, 1, '12 h: midnight is 12')
eq(clock.h12(nil, 'new_york'), true, 'auto: New York 12 h') eq(clock.h12(nil, 'warsaw'), false, 'auto: Warsaw 24 h')
eq(clock.h12(24, 'new_york'), false, 'set 24') eq(clock.h12(12, 'warsaw'), true, 'set 12')
eq(clock.date_text(pl, 5, 11, 12), 'CZW, 11 GRU', 'pl date')
eq(clock.date_text(en, 5, 11, 12), 'THU, 11 DEC', 'en date')
eq(clock.hhmm(7, 3), '07:03')
eq(clock.weekday(2026, 12, 11), 6, 'Fri 11 Dec 2026')
eq(clock.weekday(2024, 2, 29), 5, 'Thu 29 Feb 2024')
eq(clock.weekday(2000, 1, 1), 7, 'Sat 1 Jan 2000')
eq(clock.group(6482), '6482')
eq(clock.group(12345), '12345')
eq(clock.group(-3), '0')
for _, loc in ipairs({ pl, en }) do
  assert(#loc.weekday_short == 7 and #loc.month_short == 12 and #loc.weekday == 7 and #loc.month == 12, loc.id .. ' tables complete')
end
print('clock tests OK')
