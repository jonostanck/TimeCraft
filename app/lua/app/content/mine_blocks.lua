-- Mine content for the first playable slice (v0.4): the blocks that have painted tiles.
-- Values come from docs/TimeCraft_Claude_Handoff/content/catalog.json (ids, tier, tool, hp, min_tool);
-- the catalog stays the source of truth, this list only selects what the mine can show today.
-- reward: 'bag' (item into the backpack) or 'wallet' (emerald currency).
local M = {}

M.blocks = {
  { id = 'grass_block', tier = 'common', tool = 'shovel', hp = 1, min_tool = 'hand' },
  { id = 'dirt', tier = 'common', tool = 'shovel', hp = 1, min_tool = 'hand' },
  { id = 'gravel', tier = 'common', tool = 'shovel', hp = 1, min_tool = 'hand' },
  { id = 'stone', tier = 'common', tool = 'pickaxe', hp = 2, min_tool = 'wood' },
  { id = 'cobblestone', tier = 'common', tool = 'pickaxe', hp = 2, min_tool = 'wood' },
  { id = 'oak_log', tier = 'common', tool = 'axe', hp = 2, min_tool = 'hand' },
  { id = 'coal', tier = 'uncommon', tool = 'pickaxe', hp = 3, min_tool = 'wood' },
  { id = 'copper_ore', tier = 'uncommon', tool = 'pickaxe', hp = 3, min_tool = 'wood' },
  { id = 'iron_ore', tier = 'uncommon', tool = 'pickaxe', hp = 3, min_tool = 'stone' },
  { id = 'lapis_lazuli', tier = 'uncommon', tool = 'pickaxe', hp = 3, min_tool = 'stone' },
  { id = 'gold_ore', tier = 'rare', tool = 'pickaxe', hp = 3, min_tool = 'iron' },
  { id = 'redstone', tier = 'rare', tool = 'pickaxe', hp = 3, min_tool = 'iron' },
  { id = 'diamond', tier = 'rare', tool = 'pickaxe', hp = 3, min_tool = 'iron' },
  { id = 'emerald_ore', tier = 'rare', tool = 'pickaxe', hp = 3, min_tool = 'iron' },
  { id = 'old_coin', tier = 'special', tool = 'shovel', hp = 1, min_tool = 'hand' },
  { id = 'crystal_star', tier = 'special', tool = 'shovel', hp = 1, min_tool = 'hand' },
}

-- GDD 06: 65 % common, 22 % uncommon, 10 % rare, 3 % special
M.weights = { { 'common', 65 }, { 'uncommon', 22 }, { 'rare', 10 }, { 'special', 3 } }

-- blocks a hard path never traps the player behind (GDD 06 / catalog fallback_blocks)
M.fallback = { 'dirt', 'oak_log', 'stone' }

-- tools (catalog / GDD 07): kind, tier rank (hand 0, wood 1, stone 2, iron 3, diamond 4), power,
-- durability and the material one repair uses (restores 40 % of max, rounded up)
M.tools = {
  hand = { kind = 'hand', tier = 0, power = 1 },
}
local TIERS = {
  { 'wooden', 1, 1, 30, 'oak_planks' }, { 'stone', 2, 1, 75, 'cobblestone' },
  { 'iron', 3, 2, 150, 'iron_ingot' }, { 'diamond', 4, 3, 300, 'diamond' },
}
M.kinds = { 'pickaxe', 'shovel', 'axe' }
for _, t in ipairs(TIERS) do
  for _, kind in ipairs(M.kinds) do
    M.tools[t[1] .. '_' .. kind] = { kind = kind, tier = t[2], power = t[3], durability = t[4], material = t[5] }
  end
end
M.tier_rank = { hand = 0, wood = 1, stone = 2, iron = 3, diamond = 4 }
M.REPAIR_SHARE = 0.4

-- items that are not mine blocks (made in the workshop)
M.items = { 'oak_planks', 'stick', 'iron_ingot' }

-- armour (catalog: cosmetic only, no wear): slot and tier rank; worn pieces show on the hero
M.slots = { 'helmet', 'chestplate', 'leggings', 'boots' }
M.armor = {}
M.armor_tiers = { 'wooden', 'stone', 'iron', 'diamond' }
for rank, t in ipairs(M.armor_tiers) do
  for _, slot in ipairs(M.slots) do M.armor[t .. '_' .. slot] = { slot = slot, tier = rank } end
end

-- workshop recipes (catalog ids and amounts). `grid` is the 3x3 crafting pattern shown in the
-- workshop, read row by row: 'A'/'B' stand for the first/second input, '.' is an empty slot
-- (the counts in `inputs` match the letters; tests check it).
local TOOL_GRID = { pickaxe = 'AAA.B..B.', shovel = '.A..B..B.', axe = 'AA.AB..B.' }
local ARMOR_GRID = { helmet = 'AAAA.A...', chestplate = 'A.AAAAAAA', leggings = 'AAAA.AA.A', boots = '...A.AA.A' }
local ARMOR_COST = { helmet = 5, chestplate = 8, leggings = 7, boots = 4 }
local function tool_recipe(tier, kind, mat)
  return { id = 'craft_' .. tier .. '_' .. kind, tool = tier .. '_' .. kind, grid = TOOL_GRID[kind],
    inputs = { { mat, kind == 'shovel' and 1 or 3 }, { 'stick', 2 } } }
end
M.recipes = {
  { id = 'craft_oak_planks', output = 'oak_planks', qty = 4, grid = '....A....', inputs = { { 'oak_log', 1 } } },
  { id = 'craft_stick', output = 'stick', qty = 4, grid = '.A..A....', inputs = { { 'oak_planks', 2 } } },
  { id = 'craft_iron_ingot', output = 'iron_ingot', qty = 1, grid = '.A.....B.', inputs = { { 'iron_ore', 1 }, { 'coal', 1 } } },
  { id = 'refine_emerald', output = 'wallet', qty = 1, grid = '....A....', inputs = { { 'emerald_ore', 1 } } },
}
local MATS = { { 'wooden', 'oak_planks' }, { 'stone', 'cobblestone' }, { 'iron', 'iron_ingot' }, { 'diamond', 'diamond' } }
for _, t in ipairs(MATS) do
  for _, kind in ipairs(M.kinds) do M.recipes[#M.recipes + 1] = tool_recipe(t[1], kind, t[2]) end
end
for _, t in ipairs(MATS) do
  for _, slot in ipairs(M.slots) do
    M.recipes[#M.recipes + 1] = { id = 'make_' .. t[1] .. '_' .. slot, armor = t[1] .. '_' .. slot,
      grid = ARMOR_GRID[slot], inputs = { { t[2], ARMOR_COST[slot] } } }
  end
end
M.recipe_by_id = {}
for _, r in ipairs(M.recipes) do M.recipe_by_id[r.id] = r end

-- catalog defaults: starter tools and bag (items with icons in this slice)
M.starter_tools = { 'wooden_pickaxe', 'wooden_shovel', 'wooden_axe' }
M.starter_bag = { oak_log = 4, stick = 4, dirt = 8, stone = 6 }

-- one icon strip (44 px cells): blocks, items, the emerald, hand, the tools by tier, the armour by tier
M.icons = {}
for _, b in ipairs(M.blocks) do M.icons[#M.icons + 1] = b.id end
for _, id in ipairs(M.items) do M.icons[#M.icons + 1] = id end
M.icons[#M.icons + 1] = 'wallet'
M.icons[#M.icons + 1] = 'hand'
for _, t in ipairs(TIERS) do
  for _, kind in ipairs(M.kinds) do M.icons[#M.icons + 1] = t[1] .. '_' .. kind end
end
for _, t in ipairs(M.armor_tiers) do
  for _, slot in ipairs(M.slots) do M.icons[#M.icons + 1] = t .. '_' .. slot end
end
M.icon_index = {}
for i, id in ipairs(M.icons) do M.icon_index[id] = i - 1 end

-- hero experience (ADR 0005): XP orbs per action; level L -> L+1 needs XP_STEP * L orbs;
-- each new level gives LEVEL_REWARD emeralds (provisional, like the first-find emerald)
M.XP = { block = 1, find = 5, depth = 10, craft = 2, repair = 1 }
M.XP_STEP = 10
M.LEVEL_REWARD = 2

M.by_id = {}
for _, b in ipairs(M.blocks) do M.by_id[b.id] = b end

return M
