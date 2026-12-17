-- Game state (GDD 19 subset), pure Lua: creation, validation and migration of saves, mining
-- with tool wear, the hero's equipment and experience, and the session summary. The UI never
-- edits the state directly.
-- Tools are instances { uid, id, dur }. The hero carries one tool of each kind (pickaxe, shovel,
-- axe: state.equip[kind] = uid) and wears up to four armour pieces (state.equip[slot] = armour id);
-- the mine's tool bar shows the hand and the carried tools (ADR 0005).
local C = require('app.content.mine_blocks')
local Mine = require('app.domain.mine')
local Gate = require('app.domain.gate')
local Workshop = require('app.domain.workshop')
local Parent = require('app.domain.parent')
local R = require('app.content.rules')
local WORLDS = R.worlds
local M = {}

M.VERSION = 4
M.FIND_REWARD = 1

local function tier(id) return (C.tools[id] or C.armor[id]).tier end
local function armor_slot(slot) return C.armor['wooden_' .. slot] ~= nil end
M.is_armor_slot = armor_slot

--- Hero level for an XP total: level L -> L+1 needs rules.xp_per_level * L. Returns level, XP into
--- the level, XP the level needs.
function M.level(xp)
  local lv, need = 1, R.xp_per_level
  while xp >= need do xp, lv = xp - need, lv + 1 need = R.xp_per_level * lv end
  return lv, xp, need
end

--- The XP total that reaches a level (the curve above summed).
function M.xp_for(level) return R.xp_per_level * level * (level - 1) // 2 end

function M.new_state(seed)
  local s = {
    version = M.VERSION, wallet = 0, bag = {}, discoveries = {}, tool = 'pickaxe', next_uid = 0,
    tools = {}, armor = {}, equip = {}, xp = 0, chests = {}, time = Gate.new(300, 3300),
    stats = { blocks = 0, finds = 0, emeralds = 0, crafted = 0 }, parent = Parent.new(),
  }
  for _, t in ipairs(C.starter_tools) do
    local inst = Workshop.new_tool(s, t)
    s.equip[C.tools[t].kind] = inst.uid
  end
  for k, v in pairs(C.starter_bag) do s.bag[k] = v end
  Mine.new(s, seed)
  return s
end

local function nonneg_int(v) return math.type(v) == 'integer' and v >= 0 end

local function best_of(s, kind, whole)
  local best
  for _, t in ipairs(s.tools) do
    local spec = C.tools[t.id]
    if spec.kind == kind and (not whole or t.dur > 0) and (not best or spec.tier > C.tools[best.id].tier) then best = t end
  end
  return best
end

local function migrate(s)
  -- v1 (0.4.x): tools were a list of ids and `tool` a tool id; all v1 tools were unworn
  if s.version == 1 and type(s.tools) == 'table' then
    local old, sel = s.tools, s.tool
    s.tools, s.next_uid = {}, 0
    for _, id in ipairs(old) do
      if type(id) == 'string' and C.tools[id] and C.tools[id].durability then Workshop.new_tool(s, id) end
    end
    s.tool = (sel == 'hand') and 'hand' or (C.tools[sel] and C.tools[sel].kind) or 'pickaxe'
    if type(s.stats) == 'table' then s.stats.crafted = s.stats.crafted or 0 end
    s.version = 2
  end
  -- v2 (0.5.x): the hero carries the best tool of each kind (what v0.5 used); no armour, no XP;
  -- the mine grid loses its last row (4x6 -> 4x5), the blocks of that row simply go
  if s.version == 2 and type(s.tools) == 'table' then
    s.armor, s.equip, s.xp = {}, {}, 0
    for _, kind in ipairs(C.kinds) do
      local t = best_of(s, kind, true) or best_of(s, kind)
      if t then s.equip[kind] = t.uid end
    end
    if type(s.mine) == 'table' and type(s.mine.grid) == 'table' then
      for i = #s.mine.grid, Mine.CELLS + 1, -1 do s.mine.grid[i] = nil end
    end
    s.version = 3
  end
  -- v3 (0.7.0): level chests to open (GAME_RULES 6); the levels themselves follow the new curve
  if s.version == 3 then
    s.chests = {}
    s.version = 4
  end
  return s
end

--- Check a loaded state (migrating older saves); returns it or nil (an invalid save is not used).
function M.validate(s)
  if type(s) ~= 'table' then return nil end
  s = migrate(s)
  if s.version ~= M.VERSION then return nil end
  -- renamed ids (item audit, 2026-12-17): redstone is red dust; an emerald ore in the bag is an emerald
  if type(s.bag) == 'table' and type(s.mine) == 'table' and type(s.mine.grid) == 'table' then
    for _, t in ipairs({ s.bag, s.discoveries or {} }) do t.red_dust, t.redstone = t.red_dust or t.redstone, nil end
    if nonneg_int(s.bag.emerald_ore) and nonneg_int(s.wallet) then s.wallet, s.bag.emerald_ore = s.wallet + s.bag.emerald_ore, nil end
    for _, c in ipairs(s.mine.grid) do
      if type(c) == 'table' then
        if c.id == 'redstone' then c.id = 'red_dust' end
        if c.next == 'redstone' then c.next = 'red_dust' end
      end
    end
  end
  if not nonneg_int(s.wallet) or type(s.bag) ~= 'table' or type(s.discoveries) ~= 'table' then return nil end
  for k, v in pairs(s.bag) do if type(k) ~= 'string' or not nonneg_int(v) then return nil end end
  if type(s.mine) ~= 'table' or type(s.mine.grid) ~= 'table' or #s.mine.grid ~= Mine.CELLS then return nil end
  for _, c in ipairs(s.mine.grid) do
    if not C.by_id[c.id] or not C.by_id[c.next] or not nonneg_int(c.hp) then return nil end
  end
  if type(s.time) ~= 'table' or not nonneg_int(s.time.remaining) then return nil end
  if type(s.tools) ~= 'table' then return nil end
  local uids = {}
  -- tools from the withdrawn v0.7/v0.8 (golden, netherite) become their nearest v0.6 tool; any
  -- other unknown tool is dropped, so a save is never lost for one item
  local kept = {}
  for _, t in ipairs(s.tools) do
    if type(t) == 'table' and type(t.id) == 'string' and not C.tools[t.id] then
      t.id = t.id:gsub('^golden_', 'iron_'):gsub('^netherite_', 'diamond_')
    end
    if type(t) == 'table' and C.tools[t.id] then kept[#kept + 1] = t end
  end
  s.tools = kept
  for _, t in ipairs(s.tools) do
    local spec = type(t) == 'table' and C.tools[t.id]
    if not spec or not spec.durability or not nonneg_int(t.dur) or not nonneg_int(t.uid) then return nil end
    if t.dur > spec.durability then t.dur = spec.durability end
    uids[t.uid] = t
  end
  if not nonneg_int(s.xp) or type(s.armor) ~= 'table' or type(s.equip) ~= 'table' then return nil end
  if type(s.chests) ~= 'table' or (s.place ~= nil and type(s.place) ~= 'string') then return nil end
  for _, lv in ipairs(s.chests) do if not nonneg_int(lv) then return nil end end
  s.parent = Parent.check(s.parent)
  for id in pairs(s.armor) do if not C.armor[id] then s.armor[id] = nil end end
  -- equipment must point at owned things of the right kind; anything else is dropped
  for _, kind in ipairs(C.kinds) do
    local t = uids[s.equip[kind]]
    if not t or C.tools[t.id].kind ~= kind then s.equip[kind] = nil end
  end
  for _, slot in ipairs(C.slots) do
    local id = s.equip[slot]
    if id ~= nil and not (s.armor[id] and C.armor[id].slot == slot) then s.equip[slot] = nil end
  end
  -- the world the hero lives in (v0.6.10; older saves: the plains); a locked or unknown one falls back
  if s.world ~= nil and not M.world_open(s, s.world) then s.world = nil end
  s.next_uid = nonneg_int(s.next_uid) and s.next_uid or #s.tools
  if s.tool ~= 'hand' and s.tool ~= 'pickaxe' and s.tool ~= 'shovel' and s.tool ~= 'axe' then s.tool = 'pickaxe' end
  s.stats = s.stats or { blocks = 0, finds = 0, emeralds = 0 }
  s.stats.crafted = s.stats.crafted or 0
  return s
end

--- Worlds (rules.worlds): open ones by the hero's level.
-- Testing builds (owner, 2026-12-14): every world open, so each new world can be tried on the band;
-- set false to bring the level locks back.
M.ALL_WORLDS_OPEN = true
local world_by_id = {}
for _, w in ipairs(WORLDS) do world_by_id[w.id] = w end
function M.world_open(s, id)
  local w = world_by_id[id]
  return w ~= nil and (M.ALL_WORLDS_OPEN or M.level(s.xp) >= w.level)
end
--- The worlds with { id, badge, level, open, current }.
function M.worlds(s)
  local list, cur = {}, s.world or 'plains'
  for _, w in ipairs(WORLDS) do
    list[#list + 1] = { id = w.id, badge = w.badge, level = w.level, open = M.world_open(s, w.id), current = w.id == cur }
  end
  return list
end
--- The hero's world's place in the list (0 for the plains: a bit of the parent's week of worlds).
function M.world_index(s)
  for i, w in ipairs(WORLDS) do if w.id == (s.world or 'plains') then return i - 1 end end
  return 0
end
--- Move the hero to an open world. Returns true on success.
function M.set_world(s, id)
  if not M.world_open(s, id) then return false end
  s.world = id ~= 'plains' and id or nil
  return true
end
--- What the watchface and every hero picture show (appearance overrides, app.domain.appearance):
--- the world, the tier of each worn armour piece (0 = none) and the pet.
function M.look(s)
  local armor = {}
  for _, slot in ipairs(C.slots) do
    local id = s.equip[slot]
    armor[slot] = id and C.armor[id].tier or 0
  end
  return { biome = s.world or 'plains', armor = armor, pet = s.pet, emeralds = s.wallet, place = s.place,
    sleep = s.parent and s.parent.quiet and s.parent.sleep or false } -- (false, not nil: it clears the face's hours)
end
--- Same look? (decides whether the watchface must be rebuilt after playing)
function M.same_look(a, b)
  if not a or not b or a.biome ~= b.biome or a.pet ~= b.pet then return false end
  for _, slot in ipairs(C.slots) do if (a.armor or {})[slot] ~= (b.armor or {})[slot] then return false end end
  return true
end

--- The tool the hero carries for a kind (nil when none is carried).
function M.active(s, kind)
  local uid = s.equip and s.equip[kind]
  if not uid then return nil end
  for _, t in ipairs(s.tools) do if t.uid == uid then return t end end
end

--- Owned things that fit an equipment slot, best first: tool instances of a kind, or armour ids
--- of an armour slot.
function M.choices(s, slot)
  local list = {}
  if armor_slot(slot) then
    for id in pairs(s.armor) do if C.armor[id].slot == slot then list[#list + 1] = id end end
    table.sort(list, function(a, b) return C.armor[a].tier > C.armor[b].tier end)
  else
    for _, t in ipairs(s.tools) do if C.tools[t.id].kind == slot then list[#list + 1] = t end end
    table.sort(list, function(a, b) return C.tools[a.id].tier > C.tools[b.id].tier end)
  end
  return list
end

--- Put on / carry: a tool instance (or uid) for a tool kind, an armour id for an armour slot, or
--- nil to take an armour piece off (a tool kind keeps its tool; another one can replace it).
function M.equip(s, slot, what)
  if armor_slot(slot) then
    if what == nil then s.equip[slot] = nil return true end
    if not (s.armor[what] and C.armor[what].slot == slot) then return false end
    s.equip[slot] = what
    return true
  end
  local uid = type(what) == 'table' and what.uid or what
  for _, t in ipairs(s.tools) do
    if t.uid == uid and C.tools[t.id].kind == slot then s.equip[slot] = uid return true end
  end
  return false
end

--- The document to write (play time with the current lease already reserved).
function M.snapshot(s)
  local doc = {}
  for k, v in pairs(s) do if k ~= 'session' then doc[k] = v end end
  doc.time = Gate.persisted(s.time)
  return doc
end

function M.session_start(s) s.session = { blocks = 0, finds = 0, emeralds = 0, xp = 0 } end

--- Add experience; every new level waits as a level chest to open (its level in s.chests,
--- GAME_RULES 6). Returns the number of new levels.
function M.add_xp(s, n)
  local before = M.level(s.xp)
  s.xp = s.xp + n
  local se = s.session
  if se then se.xp = (se.xp or 0) + n end
  local now = M.level(s.xp)
  for lv = before + 1, now do s.chests[#s.chests + 1] = lv end
  return now - before
end

--- Tap on mine cell i with the selected tool; updates the session counters.
function M.mine_hit(s, i)
  local inst, toolId = nil, 'hand'
  if s.tool ~= 'hand' then
    inst = M.active(s, s.tool)
    if not inst then return { kind = 'no_tool' } end
    if inst.dur == 0 then return { kind = 'broken', tool = inst.id } end
    toolId = inst.id
  end
  local depth0 = s.mine.depth
  local r = Mine.hit(s, i, toolId)
  -- GDD 07: one durability point per successful tool hit; blocked hits cost nothing
  if r and inst and (r.kind == 'crack' or r.kind == 'break') then
    inst.dur = inst.dur - 1
    if inst.dur == 0 then r.worn_out = inst.id end
  end
  if r and r.kind == 'break' then
    local se = s.session or {}
    s.session = se
    se.blocks = (se.blocks or 0) + 1
    s.stats.blocks = s.stats.blocks + 1
    local xp = s.stats.blocks % R.xp.gather_every == 0 and R.xp.gather or 0
    if r.new then
      se.finds = (se.finds or 0) + 1 s.stats.finds = s.stats.finds + 1
      -- provisional (ADR 0003): one emerald per first find until the Village and quests pay
      s.wallet = s.wallet + M.FIND_REWARD
      se.emeralds = (se.emeralds or 0) + M.FIND_REWARD s.stats.emeralds = s.stats.emeralds + M.FIND_REWARD
      r.emeralds = M.FIND_REWARD
      xp = xp + R.xp.find
    end
    if C.by_id[r.id].wallet then -- the emerald ore: straight into the wallet (Mine.hit)
      se.emeralds = (se.emeralds or 0) + 1 s.stats.emeralds = s.stats.emeralds + 1
      r.emeralds = (r.emeralds or 0) + 1
    end
    if s.mine.depth > depth0 then r.depth_up = s.mine.depth + 1 xp = xp + R.xp.depth end
    r.xp = xp
    r.levels = M.add_xp(s, xp)
  end
  return r
end

--- How far the mine level is dug: level shown (depth + 1), blocks into it, blocks it needs.
function M.mine_level(s)
  return s.mine.depth + 1, s.mine.mined % Mine.DEPTH_STEP, Mine.DEPTH_STEP
end

function M.select_tool(s, kind)
  if kind == 'hand' or M.active(s, kind) then s.tool = kind return true end
  return false
end

--- Craft a recipe. A new tool is carried at once when the hero carries none of its kind or a
--- weaker or broken one; new armour is put on when its slot is empty or weaker (the hero screen
--- can change both back). Returns 'crafted', what was made, levels gained; or nil.
function M.craft(s, r)
  local ok, made = Workshop.craft(s, r)
  if not ok then return nil end
  s.stats.crafted = (s.stats.crafted or 0) + 1
  if made.inst then
    local kind = C.tools[made.id].kind
    local cur = M.active(s, kind)
    if not cur or cur.dur == 0 or C.tools[cur.id].tier < tier(made.id) then s.equip[kind] = made.inst.uid end
  elseif C.armor[made.id] then
    local slot = C.armor[made.id].slot
    local cur = s.equip[slot]
    if not cur or C.armor[cur].tier < tier(made.id) then s.equip[slot] = made.id end
  end
  return 'crafted', made, M.add_xp(s, R.xp.craft)
end

--- Repair a tool instance. Returns 'repaired', levels gained; or nil.
function M.repair(s, t)
  if not Workshop.repair(s, t) then return nil end
  return 'repaired', M.add_xp(s, R.xp.repair)
end

return M
