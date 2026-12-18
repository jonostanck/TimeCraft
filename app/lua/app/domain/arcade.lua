-- AKADEMIA skill games (boards pl:cart, pl:balance, pl:compass, pl:game_end; owner 2026-12-18): pure
-- state and one step a frame (66 ms). Screen pixels are the units, so the screen draws the state as it is.
-- WAGONIK: the cart rides on; SKOK over gaps, SCHYL under beams, MIECZ at mobs; gold coins on the way,
-- every 10 of them an emerald (owner 2026-12-18), the rest kept for the next ride; three hearts.
-- RÓWNOWAGA: the wrist's tilt (the arrows instead) tilts the plank; the crystal slides to its low side.
-- KOMPAS: the tilt (the arrows instead) turns the compass; five named directions held under the needle.
local R = require('app.content.rules')
local rng = require('app.domain.academy').rng
local M = {}

M.CELL = 48 -- a rail tile
M.CART_X, M.CART_W = 20, 64 -- the cart on screen: x 20..84
M.SECOND = 15 -- frames a second

--- the saved part: records and the coins short of an emerald
function M.check(a)
  if type(a) ~= 'table' or type(a.best) ~= 'table' or math.type(a.coins) ~= 'integer' or a.coins < 0 then
    return { best = {}, coins = 0 }
  end
  for k, v in pairs(a.best) do if math.type(v) ~= 'integer' or v < 0 then a.best[k] = nil end end
  if math.type(a.seed) ~= 'integer' or a.seed < 1 then a.seed = 1 end
  return a
end

-- ---- WAGONIK ----------------------------------------------------------------------------------------
-- three stages (owner 2026-12-18): from 100 m and from 250 m faster, the obstacles closer, more mobs, hills
-- (the rails up, along, down), and on the third the skeletons shoot arrows: duck, jump or cut them
M.CART_STAGE_AT = { 0, 100 * 40, 250 * 40 }
M.RISE = 24 -- a slope's rise over one rail tile
local SPEED, SPACE = { 4, 5.5, 7 }, { { 260, 400 }, { 210, 330 }, { 170, 270 } }
local KINDS = { { 'gap', 'gap', 'beam', 'mob', 'hill' }, { 'gap', 'beam', 'mob', 'mob', 'hill', 'hill' },
  { 'gap', 'beam', 'mob', 'mob', 'shooter', 'shooter', 'hill', 'hill' } }
function M.cart(seed)
  return { r = rng(seed), stage = 1, x = 0, v = 4, y = 0, z = 0, vy = 0, act = nil, act_t = 0, hearts = 3, hurt = 0,
    coins = 0, mobs = 0, gaps = {}, obs = {}, gold = {}, shots = {}, lvl = {}, slope = {}, next = 420 }
end

--- the rails' height at x (0 flat; M.RISE on a hill)
function M.ground(s, x)
  local c = x // M.CELL
  local sl, l = s.slope[c], s.lvl[c] or 0
  if sl then return ((l - sl) + sl * (x % M.CELL) / M.CELL) * M.RISE end
  return l * M.RISE
end

local function spawn(s)
  local r, at = s.r, s.next
  local kind = r.pick(KINDS[s.stage])
  local c = at // M.CELL
  if kind == 'gap' then
    s.gaps[c] = true
    s.gold[#s.gold + 1] = { x = c * M.CELL + M.CELL // 2, h = 80 } -- (one coin an obstacle: high over a gap,
  elseif kind == 'hill' then -- up, along 3-5 tiles (coins on it; from stage 2 a mob too), down
    local n = r.int(3, 5)
    s.slope[c], s.lvl[c] = 1, 1
    for k = 1, n do s.lvl[c + k] = 1 end
    s.slope[c + n + 1], s.lvl[c + n + 1] = -1, 0
    for k = 1, 3 do s.gold[#s.gold + 1] = { x = (c + k) * M.CELL + 24, h = M.RISE + 18 } end
    if s.stage >= 2 and n >= 4 then s.obs[#s.obs + 1] = { kind = 'mob', x = (c + n) * M.CELL, g = M.RISE } end
    at = (c + n + 2) * M.CELL
  else -- low before a beam or a mob; about 3 emeralds a long ride)
    s.obs[#s.obs + 1] = { kind = kind, x = at, g = 0, t = 3 }
    s.gold[#s.gold + 1] = { x = at - 100, h = 18 }
  end
  local sp = SPACE[s.stage]
  s.next = at + r.int(sp[1], sp[2])
end

local function hit(s, ev)
  if s.hurt > 0 then return end
  s.hearts, s.hurt = s.hearts - 1, 15
  ev.hurt = true
end

--- one frame; act: 'jump' | 'duck' | 'sword' | nil. Returns the frame's events { coin, hurt, mob, shot }.
function M.cart_step(s, act)
  local ev = {}
  if s.hearts <= 0 then return ev end
  if act == 'jump' and s.y == 0 then s.vy = 13
  elseif act == 'duck' or act == 'sword' then s.act, s.act_t = act, act == 'duck' and 12 or 6 end
  if s.stage < 3 and s.x >= M.CART_STAGE_AT[s.stage + 1] then s.stage = s.stage + 1 end
  s.v = math.min(SPEED[s.stage], s.v + 0.05) -- (the speed climbs to the stage's)
  s.x = s.x + s.v
  local left, right = s.x + M.CART_X, s.x + M.CART_X + M.CART_W
  local mid = left + M.CART_W // 2
  -- on the rails the cart follows them, up and down; in the air it falls to them
  local g = M.ground(s, mid)
  if s.vy ~= 0 or s.z > g then
    s.vy = s.vy - 1.3
    s.z = s.z + s.vy
    if s.z <= g then s.z, s.vy = g, 0 end
  else s.z = g end
  s.y = s.z - g
  if s.act_t > 0 then s.act_t = s.act_t - 1 if s.act_t == 0 then s.act = nil end end
  if s.hurt > 0 then s.hurt = s.hurt - 1 end
  -- a gap under the wheels: a heart, and the cart rolls on over it
  local c = mid // M.CELL
  if s.y == 0 and s.gaps[c] then s.gaps[c] = nil hit(s, ev) end
  -- a beam over the cart's middle: ducked under or a heart; a mob: the sword before it, a jump over it;
  -- a skeleton shoots as soon as it is in sight (130 px ahead), then every 2 s; the arrow is slow: time to act
  for i = #s.obs, 1, -1 do
    local o = s.obs[i]
    if o.kind == 'mob' then o.x = o.x - 1 end
    local foe = o.kind == 'mob' or o.kind == 'shooter'
    if o.kind == 'shooter' and o.x - right < 130 and o.x > right + 20 then
      o.t = o.t - 1
      if o.t <= 0 then o.t = 30 s.shots[#s.shots + 1] = { x = o.x, z = o.g + 26 } ev.shot = true end
    end
    if foe and s.act == 'sword' and o.x < right + 30 and o.x + 44 > left then
      table.remove(s.obs, i) s.mobs = s.mobs + 1 ev.mob = true
    elseif o.kind == 'beam' and not o.passed and o.x <= mid then
      o.passed = true
      if s.act ~= 'duck' then hit(s, ev) end
    elseif foe and not o.passed and o.x < right - 8 and o.x + 44 > left + 8 and s.z - o.g <= 40 then
      o.passed = true hit(s, ev)
    elseif o.x + 84 < s.x then table.remove(s.obs, i) end
  end
  -- the arrows fly at the cart's height: under them ducked, over them jumped, the sword breaks them
  for i = #s.shots, 1, -1 do
    local a = s.shots[i]
    a.x = a.x - 2
    if s.act == 'sword' and a.x < right + 30 and a.x > left then table.remove(s.shots, i) ev.mob = true
    elseif a.x < right - 4 and a.x + 24 > left then
      local top = s.z + (s.act == 'duck' and 14 or 40)
      if a.z > s.z and a.z < top then hit(s, ev) end
      table.remove(s.shots, i)
    elseif a.x + 24 < s.x then table.remove(s.shots, i) end
  end
  for i = #s.gold, 1, -1 do
    local gd = s.gold[i]
    if gd.x + 10 > left and gd.x - 10 < right and gd.h > s.z - 10 and gd.h < s.z + 60 then
      table.remove(s.gold, i) s.coins = s.coins + 1 ev.coin = true
    elseif gd.x + 10 < s.x then table.remove(s.gold, i) end
  end
  for k in pairs(s.gaps) do if (k + 1) * M.CELL < s.x then s.gaps[k] = nil end end
  for k in pairs(s.lvl) do if (k + 1) * M.CELL < s.x then s.lvl[k], s.slope[k] = nil, nil end end
  if s.x + 212 + M.CELL > s.next then spawn(s) end
  return ev
end
function M.metres(s) return math.floor(s.x) // 40 end

-- ---- RÓWNOWAGA --------------------------------------------------------------------------------------
-- three stages, each its own gem and its own wobble (owner 2026-12-18: too easy, steeper higher):
-- from the start, after 20 s, after 50 s
M.STAGE_AT = { 0, 20 * M.SECOND, 50 * M.SECOND }
local GUST, GAIN = { 0.2, 0.32, 0.45 }, { 0.008, 0.011, 0.014 }
function M.balance(seed) return { r = rng(seed), a = 0, p = 0, v = 0, t = 0, wind = 0, push = 0, stage = 1 } end

--- one frame; lean: the wrist's lean -1..1 (right side down: positive), nil without a reading. Over: s.over.
function M.balance_step(s, lean)
  if s.over then return end
  s.t = s.t + 1
  if s.stage < 3 and s.t >= M.STAGE_AT[s.stage + 1] then s.stage = s.stage + 1 end
  local g = GUST[s.stage] -- the wind: stronger and quicker on each stage
  s.wind = math.max(-g, math.min(g, s.wind + (s.r.int(0, 20) - 10) * s.stage / 200))
  s.push = s.push * 0.85
  s.a = math.max(-1, math.min(1, (lean or 0) + s.push + s.wind))
  s.v = (s.v + s.a * GAIN[s.stage]) * 0.97
  s.p = s.p + s.v
  if math.abs(s.p) > 1 then s.over = true end
end
--- an arrow: a short lean (-1 left, 1 right)
function M.balance_tap(s, d) s.push = math.max(-1, math.min(1, s.push + d * 0.5)) end
function M.seconds(s) return s.t // M.SECOND end

-- ---- KOMPAS -----------------------------------------------------------------------------------------
M.DIRS = 16
M.GOALS, M.ROUND = 5, 120 * M.SECOND -- (five directions; the time is the score, two minutes at most)
function M.compass(seed)
  local s = { r = rng(seed), h = 0, hold = 0, found = 0, t = 0 }
  s.goal = s.r.pick({ 4, 8, 12 })
  return s
end
local function rnd(h) return math.floor(h + 0.5) % M.DIRS end
M.heading = rnd

--- one frame; turn -1..1 (the lean). Returns true when the direction was found.
function M.compass_step(s, turn)
  if s.over then return end
  s.t = s.t + 1
  if turn and math.abs(turn) > 0.15 then s.h = (s.h + turn * 0.3) % M.DIRS end
  if s.t >= M.ROUND then s.over = true return end
  if rnd(s.h) == s.goal then
    s.hold = s.hold + 1
    if s.hold >= 8 then
      s.found, s.hold = s.found + 1, 0
      if s.found >= M.GOALS then s.over = true return true end
      local g repeat g = s.r.pick({ 0, 4, 8, 12 }) until g ~= s.goal
      s.goal = g
      return true
    end
  else s.hold = 0 end
end
function M.compass_tap(s, d) s.h = (rnd(s.h) + d) % M.DIRS end

-- ---- the end of a game ------------------------------------------------------------------------------
--- XP (rules: a skill game round), the record, the coins turned into emeralds. Returns xp, emeralds, best, new
M.LOWER = { compass = true } -- (the compass: the fewer seconds the better)
function M.finish(a, g, score, coins)
  local best = a.best[g]
  local new = best == nil or (M.LOWER[g] and score < best or not M.LOWER[g] and score > best)
  if new then a.best[g], best = score, score end
  local all = a.coins + (coins or 0)
  local em = all // R.arcade.coins
  a.coins = all % R.arcade.coins
  return R.arcade.xp, em, best, new
end

return M
