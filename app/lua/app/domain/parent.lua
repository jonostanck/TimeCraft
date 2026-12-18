-- The parent's settings (parent panel, art/source/sections/parent-panel-v3.md), pure Lua: the PIN
-- (stored as a salted hash, never as digits; 5 wrong tries lock entry for 60 s, kept in the save so
-- closing the screen does not clear it), the sections switched off (the child still sees their tiles,
-- dimmed; no data is touched), the play-time rules (pause, quiet hours, daily limit) and the last 7
-- days of activity: one record a calendar day (play seconds, event counters, worlds as a bit mask).
local Save = require('app.domain.save')
local Clock = require('app.domain.clock')
local M = {}

M.TRIES, M.WAIT = 5, 60
M.PLAY = { 1, 2, 3, 5, 10, 15, 20, 30 } -- minutes a play
M.BREAK = { 5, 10, 15, 30, 45, 55, 60, 90, 120, 180, 240 }
M.PAUSE = { 0, 15, 30, 60, 120, 180, 240, 360, 480, 720 } -- minutes the game is paused (0: until switched off)
M.LIMIT = { 0, 15, 30, 45, 60, 90, 120 } -- minutes a day (0: none)

-- sleep: when the child should go to bed and get up (minutes of the day, 30-minute steps): the hero
-- and his pet sleep then on the face (the light stays the sun's) and the game is closed, both only while
-- the quiet hours are switched on (p.quiet); off: they sleep by the sun
function M.new() return { off = {}, fails = 0, wait = 0, limit = 0, days = {}, months = {}, years = {}, sleep = { 1200, 420 } } end

--- the save's parent part (an older save has none; a broken one starts over, the PIN asked anew)
function M.check(p)
  if type(p) ~= 'table' or type(p.off) ~= 'table' or type(p.days) ~= 'table' then return M.new() end
  for _, k in ipairs({ 'fails', 'wait', 'limit' }) do if math.type(p[k]) ~= 'integer' then p[k] = 0 end end
  if math.type(p.pause) ~= 'integer' then p.pause = nil end
  p.months, p.years = type(p.months) == 'table' and p.months or {}, type(p.years) == 'table' and p.years or {}
  -- AKADEMIA (owner 2026-12-18): the child's age band (1-4: 4-5, 6, 7-8, 9-10 years; unset: 6) and the games off
  if math.type(p.age) ~= 'integer' or p.age < 1 or p.age > 4 then p.age = nil end
  if type(p.aoff) ~= 'table' then p.aoff = nil end
  if p.hfmt ~= 12 and p.hfmt ~= 24 then p.hfmt = nil end -- FORMAT GODZINY: 12, 24 or unset (automatic)
  if type(p.sleep) ~= 'table' or math.type(p.sleep[1]) ~= 'integer' or math.type(p.sleep[2]) ~= 'integer' then p.sleep = { 1200, 420 } end
  return p
end

local function hash(pin) return Save.checksum('tc-parent:' .. pin) end -- (32-bit safe: the simulator's Lua)

function M.has_pin(p) return p.pin ~= nil end
function M.set_pin(p, pin) p.pin = hash(pin) end

--- 'ok' | 'wrong' | 'wait' (and the seconds left)
function M.try(p, pin, now)
  if p.wait > now then return 'wait', p.wait - now end
  if hash(pin) == p.pin then p.fails = 0 return 'ok' end
  p.fails = p.fails + 1
  if p.fails >= M.TRIES then p.fails, p.wait = 0, now + M.WAIT end
  return 'wrong'
end

-- ---- activity: a record a day (the last 7), a month (7), a year (7) and one since the start ----------
-- (POSTĘPY, owner 2026-12-17: today, the last 7 days, this month, this year, from the start)
local FMT = { days = '%Y%m%d', months = '%Y%m', years = '%Y' }
local function key(now, f) return tonumber(os.date(f or '%Y%m%d', now)) end
local function find(list, k) for _, d in ipairs(list) do if d.k == k then return d end end end
local function rec(list, k) -- the record of key k (made when new; the oldest of 7 goes)
  local d = find(list, k)
  if d then return d end
  d = { k = k, play = 0, worlds = 0 }
  table.insert(list, 1, d)
  while #list > 7 do table.remove(list) end
  return d
end
function M.today(p, now) return rec(p.days, key(now)) end
local function each(p, now, fn)
  for l, f in pairs(FMT) do fn(rec(p[l], key(now, f))) end
  p.all = p.all or { k = key(now), play = 0, worlds = 0 }
  fn(p.all)
end
function M.count(p, what, now, n) each(p, now, function(d) d[what] = (d[what] or 0) + (n or 1) end) end
function M.visit(p, index, now) each(p, now, function(d) d.worlds = d.worlds | (1 << index) end) end

M.PERIODS = { 'day', 'week', 'month', 'year', 'all' }
local function records(p, period, now)
  if period == 'day' then return { M.today(p, now) } end
  if period == 'all' then return { p.all or { worlds = 0 } } end
  if period == 'week' then
    local first, out = key(now - 6 * 86400), {}
    for _, d in ipairs(p.days) do if d.k >= first then out[#out + 1] = d end end
    return out
  end
  local l = period == 'month' and 'months' or 'years'
  return { find(p[l], key(now, FMT[l])) or { worlds = 0 } }
end

--- a counter over a period (worlds: the distinct worlds)
function M.sum(p, what, now, period)
  local n, mask = 0, 0
  for _, d in ipairs(records(p, period or 'week', now)) do
    if what == 'worlds' then mask = mask | d.worlds else n = n + (d[what] or 0) end
  end
  if what == 'worlds' then while mask > 0 do n, mask = n + (mask & 1), mask >> 1 end end
  return n
end

--- the chart: 7 bars { minutes, label } oldest first: days (weekday 1-7, Sunday 1), months (1-12),
--- years (two digits); none for a day or from the start
function M.bars(p, now, period)
  local out, t = {}, os.date('*t', now)
  for i = 6, 0, -1 do
    local d, lab
    if period == 'week' then
      local ti = now - i * 86400
      d, lab = find(p.days, key(ti)), os.date('*t', ti).wday
    elseif period == 'month' then
      local y, m = t.year, t.month - i
      if m < 1 then y, m = y - 1, m + 12 end
      d, lab = find(p.months, y * 100 + m), m
    elseif period == 'year' then
      d, lab = find(p.years, t.year - i), (t.year - i) % 100
    else return out end
    out[#out + 1] = { d and d.play // 60 or 0, lab }
  end
  return out
end

--- the days a period's daily average divides by
function M.span(p, now, period)
  local t = os.date('*t', now)
  if period == 'week' then return 7 elseif period == 'month' then return t.day elseif period == 'year' then return t.yday end
  if period == 'all' and p.all then
    local k = p.all.k
    return math.max(1, (now - os.time({ year = k // 10000, month = k // 100 % 100, day = k % 100, hour = 0 })) // 86400 + 1)
  end
  return 1
end

--- the pause (p.paused: true until switched off, or the time it ends by itself; p.pause: its length chosen)
function M.set_pause(p, on, now)
  local n = p.pause or 0
  p.paused = on and (n == 0 or now + n * 60) or nil
end
function M.paused(p, now)
  if math.type(p.paused) == 'integer' and now >= p.paused then p.paused = nil end
  return p.paused
end

--- why the child cannot play now: 'paused' | 'quiet' | 'limit' | nil
function M.blocked(p, now)
  if M.paused(p, now) then return 'paused' end
  local d = os.date('*t', now)
  if p.quiet and Clock.within(d.hour * 60 + d.min, p.sleep[1], p.sleep[2]) then return 'quiet' end
  if p.limit > 0 and M.today(p, now).play >= p.limit * 60 then return 'limit' end
end

function M.hhmm(m) return string.format('%d:%02d', m // 60, m % 60) end

--- the next value of a list after v (d = 1 or -1), clamped at its ends
function M.step(list, v, d)
  local i = 1
  for k, x in ipairs(list) do if x <= v then i = k end end
  return list[math.max(1, math.min(#list, i + d))]
end

return M
