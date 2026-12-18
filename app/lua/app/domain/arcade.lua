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
M.CART_STAGE_AT = { 0, 80 * 40, 200 * 40 }
M.RISE = 24 -- a slope's rise over one rail tile
-- (owner 2026-12-18: too easy, too empty) faster, closer, the mobs walking at the cart faster, and from the
-- second stage two obstacles one after the other
local SPEED, SPACE = { 4.5, 6, 7.5 }, { { 170, 260 }, { 140, 220 }, { 120, 190 } }
local WALK = { 1, 1.5, 2 }
local KINDS = { { 'gap', 'gap', 'beam', 'mob', 'mob', 'hill' }, { 'gap', 'beam', 'mob', 'mob', 'hill', 'combo', 'combo' },
  { 'gap', 'beam', 'mob', 'shooter', 'shooter', 'hill', 'combo', 'combo' } }
M.FALL = 24 -- frames the cart falls into a gap, before it is set back on the rails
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
  if kind == 'combo' then -- a gap then a mob, a beam then a mob, or two mobs
    local first = r.pick({ 'gap', 'beam', 'mob' })
    if first == 'gap' then s.gaps[c] = true else s.obs[#s.obs + 1] = { kind = first, x = at, g = 0, t = 3 } end
    s.obs[#s.obs + 1] = { kind = 'mob', x = at + r.int(150, 200), g = 0 }
    s.gold[#s.gold + 1] = { x = at + 80, h = 70 }
    s.next = at + 200 + r.int(SPACE[s.stage][1], SPACE[s.stage][2])
    return
  end
  if kind == 'gap' then -- coins in an arc over it: jumped for (owner 2026-12-18)
    s.gaps[c] = true
    for k = -1, 1 do s.gold[#s.gold + 1] = { x = c * M.CELL + M.CELL // 2 + k * 30, h = k == 0 and 95 or 70 } end
  elseif kind == 'hill' then -- up, along 3-5 tiles (coins on it; from stage 2 a mob too), down
    local n = r.int(3, 5)
    s.slope[c], s.lvl[c] = 1, 1
    for k = 1, n do s.lvl[c + k] = 1 end
    s.slope[c + n + 1], s.lvl[c + n + 1] = -1, 0
    for k = 1, 3 do s.gold[#s.gold + 1] = { x = (c + k) * M.CELL + 24, h = M.RISE + (k == 2 and 80 or 18) } end
    -- on top: a gap at first, then a gap or a mob (nothing empty)
    if n >= 4 then
      if s.stage == 1 or r.int(1, 2) == 1 then s.gaps[c + n - 1] = true
      else s.obs[#s.obs + 1] = { kind = 'mob', x = (c + n) * M.CELL, g = M.RISE } end
    end
    at = (c + n + 2) * M.CELL
  else -- low before a beam or a mob; about 3 emeralds a long ride)
    s.obs[#s.obs + 1] = { kind = kind, x = at, g = 0, t = 3 }
    s.gold[#s.gold + 1] = { x = at - 100, h = 18 }
  end
  local sp = SPACE[s.stage]
  -- (a jump over a gap lands up to ~230 px on: the next obstacle after that, never in the landing)
  s.next = at + math.max(kind == 'gap' and 260 or 0, r.int(sp[1], sp[2]))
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
  if s.broke then s.broke.t = s.broke.t + 1 if s.broke.t > 14 then s.broke = nil end end
  -- into a gap: the cart drops out of sight, then it is set on the rails past the gap, from above
  if s.fall then
    s.fall = s.fall + 1
    s.vy = s.vy - 1.2
    s.z = s.z + s.vy
    if s.fall >= M.FALL then
      s.fall, s.x = nil, (s.fell + 1) * M.CELL - M.CART_X - M.CART_W // 2 + 8
      s.z, s.vy, s.hurt = M.ground(s, s.x + M.CART_X + M.CART_W // 2) + 70, 0, 20
    end
    return ev
  end
  -- (owner 2026-12-18) a higher, longer jump (over a mob too); a longer duck, kept while pressed again
  if act == 'jump' and s.y == 0 then s.vy = 15
  elseif act == 'duck' then s.act, s.act_t = 'duck', s.act == 'duck' and math.max(s.act_t, 10) or 20
  elseif act == 'sword' then s.act, s.act_t = act, 6 end
  if s.stage < 3 and s.x >= M.CART_STAGE_AT[s.stage + 1] then s.stage = s.stage + 1 end
  s.v = math.min(SPEED[s.stage], s.v + 0.05) -- (the speed climbs to the stage's)
  s.x = s.x + s.v
  local left, right = s.x + M.CART_X, s.x + M.CART_X + M.CART_W
  local mid = left + M.CART_W // 2
  -- on the rails the cart follows them, up and down; in the air it falls to them
  local g = M.ground(s, mid)
  local c0 = mid // M.CELL
  if s.vy ~= 0 or s.z > g then
    s.vy = s.vy - 1.0
    s.z = s.z + s.vy
    if s.z <= g then s.z, s.vy = g, 0 end
  else s.z = g end
  s.y = s.z - g
  s.tilt = s.y == 0 and s.slope[c0] or nil -- (on a slope the cart leans with it)
  if s.act_t > 0 then s.act_t = s.act_t - 1 if s.act_t == 0 then s.act = nil end end
  if s.hurt > 0 then s.hurt = s.hurt - 1 end
  -- a gap under the wheels: a heart, and the cart falls in (owner 2026-12-18: seen, not a jump cut)
  local c = mid // M.CELL
  if s.y == 0 and s.gaps[c] and (mid % M.CELL) > 12 then
    s.hurt = 0 hit(s, ev)
    s.fall, s.fell, s.vy, s.act, s.act_t = 0, c, 2, nil, 0
    ev.fall = true
    return ev
  end
  -- a beam over the cart's middle: ducked under or a heart; a mob: the sword before it, a jump over it;
  -- a skeleton shoots as soon as it is in sight (130 px ahead), then every 2 s; the arrow is slow: time to act
  for i = #s.obs, 1, -1 do
    local o = s.obs[i]
    if o.kind == 'mob' then o.x = o.x - WALK[s.stage] end
    local foe = o.kind == 'mob' or o.kind == 'shooter'
    if o.kind == 'shooter' and o.x - right < 130 and o.x > right + 20 then
      o.t = o.t - 1
      if o.t <= 0 then o.t = 30 s.shots[#s.shots + 1] = { x = o.x, z = o.g + 26 } ev.shot = true end
    end
    if foe and s.act == 'sword' and o.x < right + 30 and o.x + 44 > left then
      table.remove(s.obs, i) s.mobs = s.mobs + 1 ev.mob = true
      s.broke = { ob = o, x = o.x, g = o.g, t = 0 } -- (it breaks apart: board pl:cart, owner 2026-12-18)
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
M.STAGE_AT = { 0, 20 * M.SECOND, 40 * M.SECOND }
-- a game is one minute, or until the crystal rolls off the plank's end and falls (owner 2026-12-18: it must be
-- possible to lose); the score: the seconds it stayed in the plank's middle half
M.FALL_T = 18 -- frames the crystal falls before the game ends
M.BALANCE_T = 60 * M.SECOND
local GUST, GAIN = { 0.2, 0.32, 0.45 }, { 0.008, 0.011, 0.014 }
function M.balance(seed) return { r = rng(seed), a = 0, p = 0, v = 0, t = 0, held = 0, wind = 0, push = 0, stage = 1 } end

--- one frame; lean: the wrist's lean -1..1 (right side down: positive), nil without a reading. Over: s.over.
function M.balance_step(s, lean)
  if s.over then return end
  if s.fall then -- off the plank: it falls, then the game is over
    s.fall = s.fall + 1
    if s.fall >= M.FALL_T then s.over = true end
    return
  end
  s.t = s.t + 1
  if s.stage < 3 and s.t >= M.STAGE_AT[s.stage + 1] then s.stage = s.stage + 1 end
  local g = GUST[s.stage] -- the wind: stronger and quicker on each stage
  s.wind = math.max(-g, math.min(g, s.wind + (s.r.int(0, 20) - 10) * s.stage / 200))
  s.push = s.push * 0.85
  s.a = math.max(-1, math.min(1, (lean or 0) + s.push + s.wind))
  s.v = (s.v + s.a * GAIN[s.stage]) * 0.97
  s.p = s.p + s.v
  if math.abs(s.p) > 1.05 then s.fall = 0 return end -- (past the end: it falls)
  if math.abs(s.p) < 0.5 then s.held = s.held + 1 end
  if s.t >= M.BALANCE_T then s.over = true end
end
--- an arrow: a short lean (-1 left, 1 right)
function M.balance_tap(s, d) s.push = math.max(-1, math.min(1, s.push + d * 0.5)) end
function M.seconds(s) return s.held // M.SECOND end

-- ---- KOMPAS -----------------------------------------------------------------------------------------
M.DIRS = 16
M.GOALS = 5 -- (five directions; no clock: GDD, no reward for speed)
function M.compass(seed)
  local s = { r = rng(seed), h = 0, hold = 0, found = 0, t = 0 }
  s.goal = s.r.pick({ 4, 8, 12 })
  return s
end
local function rnd(h) return math.floor(h + 0.5) % M.DIRS end
M.heading = rnd

--- one frame; heading: the band's compass in degrees, nil without a reading (the real directions, no tilt:
--- the tilt is RÓWNOWAGA's; owner 2026-12-18; the arrows turn it too). Returns true when the direction was found.
function M.compass_step(s, heading)
  if s.over then return end
  s.t = s.t + 1
  if heading then -- the rose follows the compass, smoothed the short way round
    local d = (heading / 360 * M.DIRS - s.h + M.DIRS / 2) % M.DIRS - M.DIRS / 2
    s.h = (s.h + d * 0.4) % M.DIRS
  end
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
M.LOWER = {}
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
