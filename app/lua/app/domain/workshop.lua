-- Workshop (GDD 07), pure Lua: recipes, crafting and repair, each one atomic (check everything,
-- then change everything). Tools are instances { uid, id, dur } in state.tools (GDD 19); armour is
-- cosmetic (catalog), owned pieces are a set state.armor[id] = true.
local C = require('app.content.mine_blocks')
local M = {}

M.STACK_MAX = 9999

local function have(s, id) return s.bag[id] or 0 end

--- The tool instance with this id, if owned.
function M.owned(s, toolId)
  for _, t in ipairs(s.tools) do if t.id == toolId then return t end end
end

--- What a recipe makes: a tool id, an armour id, or an item id ('wallet' for emeralds).
function M.result(r) return r.tool or r.armor or r.output end

--- A recipe is shown once the player has seen every input (discovered or in the bag).
function M.unlocked(s, r)
  for _, inp in ipairs(r.inputs) do
    if not (s.discoveries[inp[1]] or have(s, inp[1]) > 0) then return false end
  end
  return true
end

--- Can the player craft this recipe now? Returns 'craft' | 'owned' and whether it is possible.
--- (A tool or armour piece is owned once; tools are repaired in the repair tab.)
function M.offer(s, r)
  if (r.tool and M.owned(s, r.tool)) or (r.armor and s.armor and s.armor[r.armor]) then return 'owned', false end
  for _, inp in ipairs(r.inputs) do
    if have(s, inp[1]) < inp[2] then return 'craft', false end
  end
  if r.output and r.output ~= 'wallet' and have(s, r.output) + r.qty > M.STACK_MAX then return 'craft', false end
  return 'craft', true
end

--- Repair state of an owned tool: 'full', or 'repair' with whether the material is there.
function M.repair_offer(s, t)
  local spec = C.tools[t.id]
  if t.dur >= spec.durability then return 'full', false, spec.material end
  return 'repair', have(s, spec.material) >= 1, spec.material
end

function M.new_tool(s, id)
  s.next_uid = (s.next_uid or 0) + 1
  local t = { uid = s.next_uid, id = id, dur = C.tools[id].durability }
  s.tools[#s.tools + 1] = t
  return t
end

--- Craft a recipe. Returns true and what was made ({ id, qty, inst }) or false.
function M.craft(s, r)
  local action, ok = M.offer(s, r)
  if action ~= 'craft' or not ok then return false end
  for _, inp in ipairs(r.inputs) do
    s.bag[inp[1]] = have(s, inp[1]) - inp[2]
    if s.bag[inp[1]] == 0 then s.bag[inp[1]] = nil end
  end
  if r.tool then
    local inst = M.new_tool(s, r.tool)
    s.discoveries[r.tool] = true
    return true, { id = r.tool, qty = 1, inst = inst }
  elseif r.armor then
    s.armor = s.armor or {}
    s.armor[r.armor] = true
    s.discoveries[r.armor] = true
    return true, { id = r.armor, qty = 1 }
  elseif r.output == 'wallet' then
    s.wallet = s.wallet + r.qty
    return true, { id = 'wallet', qty = r.qty }
  end
  s.bag[r.output] = have(s, r.output) + r.qty
  s.discoveries[r.output] = true
  return true, { id = r.output, qty = r.qty }
end

--- Repair a tool instance (or the owned tool with this id) with one unit of its tier material:
--- +40 % of max, rounded up, capped.
function M.repair(s, t)
  if type(t) == 'string' then t = M.owned(s, t) end
  if not t then return false end
  local spec = C.tools[t.id]
  if t.dur >= spec.durability or have(s, spec.material) < 1 then return false end
  s.bag[spec.material] = have(s, spec.material) - 1
  if s.bag[spec.material] == 0 then s.bag[spec.material] = nil end
  t.dur = math.min(spec.durability, t.dur + math.ceil(spec.durability * C.REPAIR_SHARE))
  return true
end

return M
