-- Mine rules (GDD 06), pure Lua: a 4x5 grid (ADR 0005: one row of the GDD 4x6 gives way to the
-- mine level bar) where every cell holds its visible block, its HP and the preselected next block
-- (chosen once and saved, so a restart cannot reroll it).
-- HP is counted in half hits: a correct tool deals 2 per power, a wrong tool on a soft block 1
-- (two hits instead of one); hard blocks without the right tool tier cannot be mined.
local C = require('app.content.mine_blocks')
local M = {}

M.COLS, M.ROWS = 4, 3 -- (v0.6.14: three rows, the digging scene above them; longer saved grids are trimmed)
M.CELLS = M.COLS * M.ROWS
M.MIN_OPEN = 6          -- always at least six cells the player can mine
M.DEPTH_STEP = 12       -- the mine level (depth) grows every 12 mined blocks
M.FIRST_FIND_AFTER = 20 -- after 20 blocks without a new find, reveal an undiscovered block

-- xorshift32, state kept in the save (mine.rng)
-- xorshift32 kept inside 32 bits with hex literals only, returning 31 bits: the browser
-- simulator's Lua (Fengari) has 32-bit integers (a decimal literal above 2^31-1 becomes a float
-- there and breaks bit operations; docs/solutions/fengari-32-bit-integers.md)
local function rand(mine)
  local x = mine.rng
  x = x ~ ((x << 13) & 0xffffffff)
  x = x ~ ((x >> 17) & 0x7fff)
  x = x ~ ((x << 5) & 0xffffffff)
  x = x & 0xffffffff
  if x == 0 then x = 0x92D68CA2 & 0xffffffff end
  mine.rng = x
  return x & 0x7fffffff
end

--- Damage in half hits that `toolId` deals to `block`, or nil when it cannot mine it.
function M.damage(block, toolId)
  local t = C.tools[toolId] or C.tools.hand
  local need = C.tier_rank[block.min_tool] or 0
  if t.kind == block.tool then
    if t.tier >= need then return 2 * t.power end
    return nil
  end
  if need == 0 then return 1 end
  return nil
end

--- The tool kind and tier a block needs (for the hint), e.g. 'pickaxe', 'iron'.
function M.needs(block) return block.tool, block.min_tool end

-- tools: owned tool ids or instances { id = ... } (wear does not matter: a worn tool is repairable)
local function open_with(block, tools)
  for _, t in ipairs(tools) do
    if M.damage(block, type(t) == 'table' and t.id or t) then return true end
  end
  return M.damage(block, 'hand') ~= nil
end
M.open_with = open_with

local function pick(state)
  local mine = state.mine
  -- first-find help: something not yet discovered that the player can mine
  if mine.since_new >= M.FIRST_FIND_AFTER then
    local cands = {}
    for _, b in ipairs(C.blocks) do
      if not b.chop and not state.discoveries[b.id] and open_with(b, state.tools) then cands[#cands + 1] = b.id end
    end
    if #cands > 0 then
      mine.since_new = 0
      return cands[rand(mine) % #cands + 1]
    end
  end
  local r, acc, tier = rand(mine) % 1000, 0, 'common'
  for _, w in ipairs(C.weights) do
    acc = acc + w[2]
    if r < acc then tier = w[1] break end
  end
  -- only blocks the player's tools can mine: a locked block would stay in its cell for good
  -- (GDD 06: never trap the player behind hard blocks); a tier with none falls back to common
  local function list_of(t)
    local list = {}
    for _, b in ipairs(C.blocks) do
      if b.tier == t and not b.chop and open_with(b, state.tools) then list[#list + 1] = b.id end
    end
    return list
  end
  local list = list_of(tier)
  if #list == 0 then list = list_of('common') end
  return list[rand(mine) % #list + 1]
end

local function fill(state, i, id)
  local cell = state.mine.grid[i]
  cell.id = id
  cell.hp = 2 * C.by_id[id].hp
end

local function open_count(state)
  local n = 0
  for _, cell in ipairs(state.mine.grid) do
    if open_with(C.by_id[cell.id], state.tools) then n = n + 1 end
  end
  return n
end

-- keep the grid playable: swap the given cell for a fallback block when too few are open
local function keep_open(state, i)
  if open_count(state) >= M.MIN_OPEN then return end
  local fb = C.fallback[rand(state.mine) % #C.fallback + 1]
  if not open_with(C.by_id[fb], state.tools) then fb = 'dirt' end
  fill(state, i, fb)
end

--- Fresh mine (new save).
function M.new(state, seed)
  state.mine = { rng = (seed or 12345) & 0xffffffff, grid = {}, mined = 0, depth = 0, since_new = 0 }
  if state.mine.rng == 0 then state.mine.rng = 12345 end
  for i = 1, M.CELLS do
    state.mine.grid[i] = {}
    fill(state, i, pick(state))
    state.mine.grid[i].next = pick(state)
  end
  for i = 1, M.CELLS do keep_open(state, i) end
end

--- One tap on cell i with tool toolId. Returns a result:
---   { kind = 'blocked', id, tool, tier }  the block needs another tool (nothing changes)
---   { kind = 'crack', id, hp, max }       hit landed
---   { kind = 'break', id, new = bool, next = id }   the block went into the bag
function M.hit(state, i, toolId)
  local cell = state.mine.grid[i]
  if not cell then return nil end
  local block = C.by_id[cell.id]
  local dmg = M.damage(block, toolId)
  if not dmg then return { kind = 'blocked', id = cell.id, tool = block.tool, tier = block.min_tool } end
  cell.hp = cell.hp - dmg
  if cell.hp > 0 then return { kind = 'crack', id = cell.id, hp = cell.hp, max = 2 * block.hp } end
  -- broken: reward, discovery, reveal the preselected next block, preselect another
  local id = cell.id
  if C.by_id[id].wallet then state.wallet = state.wallet + 1 else state.bag[id] = (state.bag[id] or 0) + 1 end
  local new = not state.discoveries[id]
  local mine = state.mine
  if new then state.discoveries[id] = true mine.since_new = 0 else mine.since_new = mine.since_new + 1 end
  mine.mined = mine.mined + 1
  mine.depth = mine.mined // M.DEPTH_STEP
  fill(state, i, cell.next)
  cell.next = pick(state)
  keep_open(state, i)
  return { kind = 'break', id = id, new = new, next = cell.id }
end

return M
