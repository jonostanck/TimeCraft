-- lua5.4 tests/game_test.lua — mine rules, GameGate and save format (pure Lua, no LVGL)
package.path = 'app/lua/?.lua;' .. package.path
local C = require('app.content.mine_blocks')
local Mine = require('app.domain.mine')
local Gate = require('app.domain.gate')
Gate.OFF = false -- the break itself is tested (testing builds switch it off)
local Save = require('app.domain.save')
local Rules = require('app.content.rules')
local function eq(a, b, msg) assert(a == b, (msg or '') .. ': expected ' .. tostring(b) .. ', got ' .. tostring(a)) end

-- ---- mine: tool rules ------------------------------------------------------------------
local B = C.by_id
eq(Mine.damage(B.dirt, 'wooden_shovel'), 2, 'shovel on dirt: one hit')
eq(Mine.damage(B.dirt, 'wooden_pickaxe'), 1, 'wrong tool on soft block: two hits')
eq(Mine.damage(B.dirt, 'hand'), 1, 'hand gets dirt')
eq(Mine.damage(B.oak_log, 'hand'), 1, 'hand gets wood')
eq(Mine.damage(B.stone, 'hand'), nil, 'hand cannot mine stone')
eq(Mine.damage(B.stone, 'wooden_pickaxe'), 2, 'wooden pickaxe on stone')
eq(Mine.damage(B.iron_ore, 'wooden_pickaxe'), nil, 'iron needs a stone pickaxe')
eq(Mine.damage(B.iron_ore, 'stone_pickaxe'), 2)
eq(Mine.damage(B.diamond, 'iron_pickaxe'), 4, 'iron pickaxe power 2')

-- ---- mine: grid, hits, rewards, persistence of the next block ----------------------------
local function state()
  local s = { wallet = 0, bag = {}, discoveries = {}, tools = { 'wooden_pickaxe', 'wooden_shovel', 'wooden_axe' } }
  Mine.new(s, 777)
  return s
end
local s = state()
eq(#s.mine.grid, 12, '4x3 grid (ADR 0005, owner v0.6.14: the digging scene takes two rows)')
local function open(st)
  local n = 0
  for _, c in ipairs(st.mine.grid) do if Mine.open_with(B[c.id], st.tools) then n = n + 1 end end
  return n
end
assert(open(s) >= 6, 'at least six open cells')
-- force a known cell and mine it with the right tool
s.mine.grid[1] = { id = 'stone', hp = 4, next = 'coal' }
local r = Mine.hit(s, 1, 'wooden_pickaxe')
eq(r.kind, 'crack') eq(r.hp, 2)
r = Mine.hit(s, 1, 'wooden_pickaxe')
eq(r.kind, 'break') eq(r.id, 'stone') eq(r.new, true)
eq(s.bag.stone, 1, 'stone in the bag')
eq(s.mine.grid[1].id, 'coal', 'preselected next block revealed')
assert(s.mine.grid[1].next, 'a new next block is preselected')
eq(s.mine.mined, 1)
-- blocked: nothing changes
s.mine.grid[2] = { id = 'diamond', hp = 6, next = 'dirt' }
r = Mine.hit(s, 2, 'wooden_pickaxe')
eq(r.kind, 'blocked') eq(r.tier, 'iron') eq(s.mine.grid[2].hp, 6)
-- the emerald ore (rare, items.md): straight into the wallet, never an item in the bag
s.mine.grid[3] = { id = 'emerald_ore', hp = 1, next = 'dirt' }
r = Mine.hit(s, 3, 'iron_pickaxe')
eq(s.wallet, 1) eq(s.bag.emerald_ore, nil)
-- the mine never generates blocks the player's tools cannot mine
s = state()
for _ = 1, 300 do
  for _, c in ipairs(s.mine.grid) do
    assert(Mine.open_with(B[c.id], s.tools) and Mine.open_with(B[c.next], s.tools), 'locked block generated: ' .. c.id .. '/' .. c.next)
  end
  s.mine.grid[1].hp = 1
  Mine.hit(s, 1, 'wooden_shovel') Mine.hit(s, 1, 'wooden_pickaxe') Mine.hit(s, 1, 'wooden_axe')
end
-- same seed, same mine (no reroll after a restart that reloads the save)
local a, b = state(), state()
for i = 1, Mine.CELLS do eq(a.mine.grid[i].id, b.mine.grid[i].id) eq(a.mine.grid[i].next, b.mine.grid[i].next) end
-- long run: depth, first-find help, always playable
s = state()
for n = 1, 400 do
  local best
  for i, c in ipairs(s.mine.grid) do
    for _, t in ipairs({ 'wooden_shovel', 'wooden_pickaxe', 'wooden_axe' }) do
      if Mine.damage(B[c.id], t) == 2 then best = { i, t } break end
    end
    if best then break end
  end
  assert(best, 'run ' .. n .. ': nothing minable with the right tool')
  repeat r = Mine.hit(s, best[1], best[2]) until r.kind == 'break'
  assert(open(s) >= 6, 'open cells after break ' .. n)
end
eq(s.mine.depth, s.mine.mined // 12, 'depth every 12 blocks')
local found = 0
for _ in pairs(s.discoveries) do found = found + 1 end
assert(found >= 8, 'first-find help reveals new blocks over time: ' .. found)

-- ---- GameGate: the GDD example -----------------------------------------------------------
local T0 = 1765000000 -- some day, 14:00
local g = Gate.new(300, 3300)
eq(Gate.status(g, T0), 'available')
Gate.begin(g, T0)
eq(Gate.persisted(g).remaining, 295, 'first lease reserved in the save')
local st, save = Gate.tick(g, T0 + 5)
eq(st, 'playing') eq(save, true)
eq(Gate.persisted(g).remaining, 290, 'next lease reserved')
Gate.exit(g, T0 + 180) -- 14:03
eq(g.remaining, 120, 'two minutes left')
eq(Gate.status(g, T0 + 1200), 'available') -- 14:20
Gate.begin(g, T0 + 1200)
st = Gate.tick(g, T0 + 1250)
eq(st, 'playing')
st = Gate.tick(g, T0 + 1320) -- 14:22
eq(st, 'exhausted')
local stc, until_ = Gate.status(g, T0 + 1330)
eq(stc, 'cooldown') eq(until_, T0 + 1320 + 3300, 'back at 15:17')
eq(Gate.status(g, T0 + 1320 + 3300), 'available')
eq(g.remaining, 300, 'full budget after the break')
-- a long enough pause after a partly used budget restores it
g = Gate.new(300, 3300)
Gate.status(g, T0) Gate.begin(g, T0) Gate.exit(g, T0 + 180)
Gate.status(g, T0 + 3600)
eq(g.remaining, 300, '57-minute break restores five minutes')
-- a short pause does not
g = Gate.new(300, 3300)
Gate.status(g, T0) Gate.begin(g, T0) Gate.exit(g, T0 + 180)
Gate.status(g, T0 + 600)
eq(g.remaining, 120, 'short pause keeps the rest only')
-- clock set back during a break keeps the lock
g = Gate.new(300, 3300)
Gate.status(g, T0) Gate.begin(g, T0) Gate.tick(g, T0 + 300)
eq((Gate.status(g, T0 - 7200)), 'cooldown', 'clock set back keeps the break')
-- crash while playing: the save holds the reserved value
g = Gate.new(300, 3300)
Gate.status(g, T0) Gate.begin(g, T0) Gate.tick(g, T0 + 5) Gate.tick(g, T0 + 7)
local saved = Gate.persisted(g)
eq(saved.remaining, 290, 'restart after 7 s of play loses at most the lease')
eq(saved.play_from, nil)

-- ---- save: A/B copies, checksum, broken copy ----------------------------------------------
local files = {}
local io_ = { read = function(p) return files[p] end, write = function(p, s2) files[p] = s2 return true end }
local store = Save.store(io_, 'A', 'B')
eq(store:load(), nil, 'no save yet')
local doc = { version = 1, wallet = 3, bag = { dirt = 2, ['odd key'] = 1 }, list = { 'x', 'y' }, f = 1.5, ok = true }
assert(store:save(doc))
doc.wallet = 4
assert(store:save(doc))
assert(files.A and files.B, 'both copies written alternately')
local st2 = Save.store(io_, 'A', 'B')
local got = st2:load()
eq(got.wallet, 4, 'newest generation wins') eq(got.bag['odd key'], 1) eq(got.list[2], 'y') eq(got.f, 1.5) eq(got.ok, true)
-- corrupt the newest copy: the older one still loads
local newest = Save.decode(files.A) and select(2, Save.decode(files.A)) > select(2, Save.decode(files.B)) and 'A' or 'B'
files[newest] = files[newest]:gsub('wallet=4', 'wallet=9')
got = Save.store(io_, 'A', 'B'):load()
eq(got.wallet, 3, 'checksum rejects the tampered copy, previous save loads')
-- a failed write reports failure
local bad = Save.store({ read = function() return nil end, write = function() return false end }, 'A', 'B')
eq(bad:save(doc), false, 'failed write is not success')
-- first find pays one emerald (provisional, ADR 0003), a repeat does not
local Game = require('app.domain.game')
local gs = Game.new_state(99)
gs.mine.grid[1] = { id = 'dirt', hp = 2, next = 'dirt' }
gs.tool = 'shovel'
Game.session_start(gs)
r = Game.mine_hit(gs, 1)
eq(r.emeralds, 1) eq(gs.wallet, 1) eq(gs.session.finds, 1)
r = Game.mine_hit(gs, 1)
eq(r.emeralds, nil) eq(gs.wallet, 1) eq(gs.session.blocks, 2)
-- a saved and reloaded game validates
local files2 = {}
local st3 = Save.store({ read = function(p) return files2[p] end, write = function(p, x) files2[p] = x return true end }, 'A', 'B')
st3:save(Game.snapshot(gs))
local back = Game.validate(st3:load())
assert(back, 'reloaded game is valid') eq(back.wallet, 1) eq(back.session, nil)
eq(Game.validate({ version = 1, wallet = -1 }), nil, 'invalid save rejected')

-- ---- tool wear, workshop, repair (v0.5) -----------------------------------------------------
local W = require('app.domain.workshop')
gs = Game.new_state(7)
local shovel = Game.active(gs, 'shovel')
eq(shovel.id, 'wooden_shovel') eq(shovel.dur, 30)
gs.tool = 'shovel'
for k = 1, 30 do
  gs.mine.grid[1] = { id = 'dirt', hp = 2, next = 'dirt' }
  local res = Game.mine_hit(gs, 1)
  eq(res.kind, 'break', 'hit ' .. k)
end
eq(shovel.dur, 0, 'one point per successful hit')
gs.mine.grid[1] = { id = 'dirt', hp = 2, next = 'dirt' }
eq(Game.mine_hit(gs, 1).kind, 'broken', 'a broken tool does not mine')
gs.tool = 'hand'
eq(Game.mine_hit(gs, 1).kind, 'crack', 'the hand still digs dirt (never stuck)')
-- blocked hits cost nothing
gs.tool = 'pickaxe'
gs.mine.grid[2] = { id = 'diamond', hp = 6, next = 'dirt' }
eq(Game.mine_hit(gs, 2).kind, 'blocked') eq(Game.active(gs, 'pickaxe').dur, 30)
-- planks from logs, sticks from planks, repair the shovel with a plank (+40 % of 30 = 12)
local R = C.recipe_by_id
eq((W.offer(gs, R.craft_oak_planks)), 'craft')
eq(Game.craft(gs, R.craft_oak_planks), 'crafted') eq(gs.bag.oak_planks, 4) eq(gs.bag.oak_log, 3)
eq(Game.craft(gs, R.craft_stick), 'crafted') eq(gs.bag.oak_planks, 2) eq(gs.bag.stick, 8)
local act, can = W.repair_offer(gs, shovel)
eq(act, 'repair') eq(can, true)
eq((W.offer(gs, R.craft_wooden_shovel)), 'owned', 'an owned tool is not crafted again (repair tab)')
eq(Game.repair(gs, shovel), 'repaired') eq(shovel.dur, 12) eq(gs.bag.oak_planks, 1)
eq((W.repair_offer(gs, Game.active(gs, 'axe'))), 'full')
-- stone tools need cobblestone; the new tool is carried at once (better than wooden)
eq(W.unlocked(gs, R.craft_stone_pickaxe), false, 'stone tools appear after finding cobblestone')
gs.bag.cobblestone = 3 gs.discoveries.cobblestone = true
eq(W.unlocked(gs, R.craft_stone_pickaxe), true)
eq(Game.craft(gs, R.craft_stone_pickaxe), 'crafted') eq(gs.bag.cobblestone, nil) eq(gs.bag.stick, 6)
eq(Game.active(gs, 'pickaxe').id, 'stone_pickaxe', 'a better new tool is carried')
eq(Game.craft(gs, R.craft_stone_axe), nil, 'not enough materials: nothing changes') eq(gs.bag.stick, 6)
-- the hero can carry the wooden pickaxe again (hero screen); choices are best first
local picks = Game.choices(gs, 'pickaxe')
eq(#picks, 2) eq(picks[1].id, 'stone_pickaxe') eq(picks[2].id, 'wooden_pickaxe')
assert(Game.equip(gs, 'pickaxe', picks[2])) eq(Game.active(gs, 'pickaxe').id, 'wooden_pickaxe')
eq(Game.equip(gs, 'pickaxe', Game.active(gs, 'shovel')), false, 'a shovel is not a pickaxe')
assert(Game.equip(gs, 'pickaxe', picks[1]))
-- with a stone pickaxe the mine starts placing iron
local seen = {}
for _ = 1, 400 do
  gs.mine.grid[1].hp = 1
  local c = gs.mine.grid[1]
  seen[c.id] = true
  gs.tool = C.by_id[c.id].tool == 'shovel' and 'shovel' or C.by_id[c.id].tool == 'axe' and 'axe' or 'pickaxe'
  for _, t in ipairs(gs.tools) do t.dur = 30 end
  Game.mine_hit(gs, 1)
end
assert(seen.iron_ore or seen.lapis_lazuli, 'stone tier unlocks iron and lapis')
assert(not seen.diamond, 'diamond still needs an iron pickaxe')
assert(not seen.oak_log, 'logs never come from the mine (DRWAL)')
-- smelting (crafting gives XP, never emeralds)
gs.bag.iron_ore, gs.bag.coal = 1, 1
eq(Game.craft(gs, R.craft_iron_ingot), 'crafted') eq(gs.bag.iron_ingot, 1) eq(gs.bag.iron_ore, nil)
-- an old save: redstone becomes red dust, an emerald ore in the bag an emerald
do
  local old = Game.snapshot(Game.new_state(5))
  old.bag.redstone, old.bag.emerald_ore, old.wallet = 2, 3, 1
  old.mine.grid[2].id = 'redstone'
  local v = Game.validate(old)
  assert(v, 'renamed ids load')
  eq(v.bag.red_dust, 2) eq(v.bag.redstone, nil) eq(v.wallet, 4) eq(v.mine.grid[2].id, 'red_dust')
end
-- repair caps at max
local axe = Game.active(gs, 'axe') axe.dur = 29 gs.bag.oak_planks = 1
Game.repair(gs, axe) eq(axe.dur, 30)

-- ---- recipes: the 3x3 pattern matches the inputs ----------------------------------------------
for _, r in ipairs(C.recipes) do
  eq(#r.grid, 9, r.id)
  for k, inp in ipairs(r.inputs) do
    local letter = string.char(64 + k)
    local _, n = r.grid:gsub(letter, '')
    eq(n, inp[2], r.id .. ' pattern count of ' .. inp[1])
  end
  assert(C.icon_index[r.tool or r.armor or r.output], 'icon for ' .. r.id)
end
eq(#C.recipes, 31, '3 items + 12 tools + 16 armour pieces')

-- ---- armour (v0.6): crafted once, put on when better, cosmetic ------------------------------
gs = Game.new_state(9)
gs.bag.oak_planks, gs.bag.cobblestone = 20, 10
eq(Game.craft(gs, R.make_wooden_helmet), 'crafted') eq(gs.bag.oak_planks, 15)
eq(gs.equip.helmet, 'wooden_helmet', 'a first helmet is put on')
eq((W.offer(gs, R.make_wooden_helmet)), 'owned')
eq(Game.craft(gs, R.make_stone_helmet), 'crafted') eq(gs.equip.helmet, 'stone_helmet', 'a better one replaces it')
eq(#Game.choices(gs, 'helmet'), 2)
assert(Game.equip(gs, 'helmet', 'wooden_helmet')) eq(gs.equip.helmet, 'wooden_helmet')
assert(Game.equip(gs, 'helmet', nil)) eq(gs.equip.helmet, nil, 'armour can be taken off')
eq(Game.equip(gs, 'helmet', 'iron_helmet'), false, 'not owned')
eq(Game.equip(gs, 'boots', 'stone_helmet'), false, 'wrong slot')

-- ---- experience: levels (35 x L, GAME_RULES 5), level chests, mine levels --------------------
eq(Game.level(0), 1) eq(Game.level(34), 1) eq(Game.level(35), 2) eq(Game.level(104), 2) eq(Game.level(105), 3)
eq(Game.level(350), 5) eq(Game.level(1575), 10) eq(Game.level(6650), 20) eq(Game.level(15225), 30)
local lv, into, need = Game.level(130) eq(lv, 3) eq(into, 25) eq(need, 105)
gs = Game.new_state(11)
Game.session_start(gs)
eq(Game.add_xp(gs, 34), 0) eq(#gs.chests, 0)
eq(Game.add_xp(gs, 71), 2, 'two levels at once') eq(gs.session.xp, 105)
eq(gs.chests[1], 2) eq(gs.chests[2], 3, 'a level chest for each new level') eq(gs.wallet, 0, 'levels give no emeralds')
eq(Game.validate((Save.decode(Save.encode(Game.snapshot(gs), 1)))).chests[2], 3, 'chests to open are saved')
gs = Game.new_state(12)
gs.tool = 'shovel'
gs.discoveries.dirt = true
gs.mine.mined = Mine.DEPTH_STEP - 1
gs.stats.blocks = Rules.xp.gather_every - 1
gs.mine.grid[1] = { id = 'dirt', hp = 2, next = 'dirt' }
local lv0 = Game.mine_level(gs)
r = Game.mine_hit(gs, 1)
eq(r.depth_up, lv0 + 1, 'a new mine level') eq(r.xp, Rules.xp.gather + Rules.xp.depth, 'the 10th block and a mine level')
local ml, mi, mn = Game.mine_level(gs) eq(ml, 2) eq(mi, 0) eq(mn, Mine.DEPTH_STEP)
r = Game.mine_hit(gs, 1) eq(r.kind, 'break') eq(r.xp, 0, 'the other nine blocks give none')

-- ---- migration of a v0.4 save (version 1) ---------------------------------------------------
local v1 = { version = 1, wallet = 5, bag = { dirt = 3 }, discoveries = { dirt = true }, tool = 'wooden_shovel',
  tools = { 'wooden_pickaxe', 'wooden_shovel', 'wooden_axe' }, time = Gate.new(300, 3300),
  stats = { blocks = 9, finds = 5, emeralds = 5 } }
Mine.new(v1, 5)
local m = Game.validate(v1)
assert(m, 'v1 save migrates')
eq(m.version, 4) eq(m.wallet, 5) eq(m.bag.dirt, 3) eq(#m.tools, 3) eq(m.tools[2].id, 'wooden_shovel')
eq(m.tools[2].dur, 30) eq(m.tool, 'shovel') eq(m.stats.crafted, 0)
eq(Game.active(m, 'shovel'), m.tools[2], 'migrated tools are carried')

-- ---- migration of a v0.5 save (version 2): carried tools, 4x6 -> 4x5 grid ---------------------
local v2 = { version = 2, wallet = 3, bag = {}, discoveries = {}, tool = 'pickaxe', next_uid = 3,
  tools = { { uid = 1, id = 'wooden_pickaxe', dur = 4 }, { uid = 2, id = 'stone_pickaxe', dur = 0 }, { uid = 3, id = 'wooden_axe', dur = 30 } },
  time = Gate.new(300, 3300), stats = { blocks = 1, finds = 1, emeralds = 1, crafted = 1 } }
v2.mine = { rng = 5, grid = {}, mined = 30, depth = 2, since_new = 0 }
for i = 1, 24 do v2.mine.grid[i] = { id = 'dirt', hp = 2, next = 'stone' } end
m = Game.validate(v2)
assert(m, 'v2 save migrates')
eq(m.version, 4) eq(#m.mine.grid, Mine.CELLS) eq(m.xp, 0) eq(m.mine.depth, 2) eq(#m.chests, 0)
eq(Game.active(m, 'pickaxe').id, 'wooden_pickaxe', 'the best unbroken pickaxe is carried')
eq(Game.active(m, 'axe').id, 'wooden_axe') eq(Game.active(m, 'shovel'), nil)
-- a save pointing at something not owned drops it
m.equip.helmet = 'diamond_helmet'
m = Game.validate(m)
eq(m.equip.helmet, nil)
print('game tests OK')

-- v0.6.1: a save from the withdrawn v0.7/v0.8 with golden / netherite tools still loads
do
  local gs2 = Game.new_state(5)
  gs2.tools[#gs2.tools + 1] = { id = 'golden_pickaxe', dur = 50, uid = 90 }
  gs2.tools[#gs2.tools + 1] = { id = 'netherite_axe', dur = 500, uid = 91 }
  gs2.tools[#gs2.tools + 1] = { id = 'mystery_thing', dur = 5, uid = 92 }
  gs2.armor.golden_helmet = true
  local v = assert(Game.validate(gs2), 'a v0.8 save is kept')
  local ids = {}
  for _, t in ipairs(v.tools) do ids[t.id] = (ids[t.id] or 0) + 1 end
  assert(ids.iron_pickaxe and ids.diamond_axe and not ids.mystery_thing, 'golden -> iron, netherite -> diamond, unknown dropped')
  assert(v.armor.golden_helmet == nil)
end
print('v0.8 save migration OK')

-- ---- worlds and the look the watchface shows (v0.6.10) -----------------------------------
do
  local G = require('app.domain.game')
  assert(G.ALL_WORLDS_OPEN and G.world_open(G.new_state(7), 'endless'), 'testing builds: every world open')
  G.ALL_WORLDS_OPEN = false -- the level locks
  local s = G.new_state(7)
  eq(G.look(s).biome, 'plains', 'a new hero lives in the plains')
  assert(G.world_open(s, 'plains') and not G.world_open(s, 'forest'), 'only the plains at the start')
  assert(not G.world_open(s, 'atlantis'), 'unknown world')
  s.xp = 105 -- level 3
  assert(G.set_world(s, 'forest')) eq(s.world, 'forest')
  assert(not G.world_open(s, 'mine') and not G.set_world(s, 'lush'), 'the caves wait for level 5, the lush caves for 7')
  local opens = {}
  for _, w in ipairs(G.worlds(s)) do opens[#opens + 1] = w.id .. w.level end
  eq(table.concat(opens, ' '), 'plains1 forest3 mine5 lush7 snow9 jungle11 desert13 ocean15 cherry17 never20 endless24')
  s.xp = 735 -- level 7
  assert(G.set_world(s, 'lush')) eq(G.look(s).biome, 'lush')
  assert(G.set_world(s, 'plains')) eq(s.world, nil, 'the plains are stored as nil (old saves)')
  -- armour tiers in the look; same_look decides the watchface refresh
  local a = G.look(s)
  s.armor.diamond_helmet = true
  assert(G.equip(s, 'helmet', 'diamond_helmet'))
  local b = G.look(s)
  eq(b.armor.helmet, C.armor.diamond_helmet.tier, 'helmet tier') eq(b.armor.boots, 0, 'no boots')
  assert(not G.same_look(a, b) and G.same_look(b, G.look(s)), 'same_look')
  -- a saved world that is locked (or unknown) falls back to the plains
  s.world, s.xp = 'never', 0
  local v = G.validate((Save.decode(Save.encode(G.snapshot(s), 1))))
  eq(v.world, nil, 'locked world dropped on load')
  local cur = 0
  for _, w in ipairs(G.worlds(v)) do if w.current then cur = cur + 1 eq(w.id, 'plains') end end
  eq(cur, 1, 'one current world')
  G.ALL_WORLDS_OPEN = true
end
print('worlds OK')
