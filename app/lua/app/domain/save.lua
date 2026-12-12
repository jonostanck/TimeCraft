-- Save file format (GDD 19), pure Lua: one state document in two alternating copies (A/B), each
-- with a generation number and a checksum. A write always goes to the copy not holding the
-- newest valid state; loading takes the highest valid generation, so a broken write never loses
-- the previous save. File I/O is injected (io = { read(path) -> string|nil, write(path, s) -> bool }).
local M = {}

M.MAGIC = 'TCSAVE1'

-- FNV-1a 32-bit, as a decimal string. Computed on two 16-bit halves so every intermediate stays
-- below 2^31: the browser simulator's Lua (Fengari) has 32-bit integers, where the plain
-- 64-bit form (2166136261, h * 16777619) breaks. Same value as the plain form (v0.4-0.6.0 saves).
-- prime 16777619 = 2^24 + 403
function M.checksum(s)
  local hi, lo = 0x811C, 0x9DC5 -- offset basis 2166136261
  for i = 1, #s do
    lo = lo ~ s:byte(i)
    local l = lo * 403
    hi = (hi * 403 + (lo & 0xFF) * 256 + (l >> 16)) & 0xFFFF
    lo = l & 0xFFFF
  end
  return string.format('%.0f', hi * 65536.0 + lo)
end

-- deterministic serializer for plain data (strings, numbers, booleans, nested tables)
local function ser(v, out)
  local t = type(v)
  if t == 'number' then
    if math.type(v) == 'integer' then out[#out + 1] = string.format('%d', v)
    else out[#out + 1] = string.format('%.17g', v) end
  elseif t == 'string' then out[#out + 1] = string.format('%q', v)
  elseif t == 'boolean' then out[#out + 1] = tostring(v)
  elseif t == 'table' then
    out[#out + 1] = '{'
    local n = #v
    for i = 1, n do ser(v[i], out) out[#out + 1] = ',' end
    local keys = {}
    for k in pairs(v) do
      if not (math.type(k) == 'integer' and k >= 1 and k <= n) then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do
      if type(k) == 'string' and k:match('^[%a_][%w_]*$') then out[#out + 1] = k
      else out[#out + 1] = '[' ser(k, out) out[#out + 1] = ']' end
      out[#out + 1] = '='
      ser(v[k], out)
      out[#out + 1] = ','
    end
    out[#out + 1] = '}'
  else
    error('cannot save a ' .. t)
  end
end

function M.encode(state, generation)
  local out = {}
  ser(state, out)
  local body = table.concat(out)
  return string.format('%s %d %s\n%s', M.MAGIC, generation, M.checksum(body), body)
end

--- Parse one copy: state, generation or nil when missing/broken.
function M.decode(s)
  if type(s) ~= 'string' then return nil end
  local magic, gen, sum, body = s:match('^(%S+) (%d+) (%d+)\n(.*)$')
  if magic ~= M.MAGIC then return nil end
  if M.checksum(body) ~= sum then return nil end
  local fn = load('return ' .. body, 'save', 't', {})
  if not fn then return nil end
  local ok, state = pcall(fn)
  if not ok or type(state) ~= 'table' then return nil end
  return state, tonumber(gen)
end

--- A store over two paths. store:load() -> state|nil; store:save(state) -> bool
function M.store(io, path_a, path_b)
  local st = { io = io, paths = { path_a, path_b }, gen = 0, slot = 2 }
  function st:load()
    local best, bgen, bslot
    for slot, p in ipairs(self.paths) do
      local state, gen = M.decode(self.io.read(p))
      if state and (not bgen or gen > bgen) then best, bgen, bslot = state, gen, slot end
    end
    if best then self.gen, self.slot = bgen, bslot end
    return best
  end
  function st:save(state)
    local slot = self.slot == 1 and 2 or 1
    local gen = self.gen + 1
    local ok = self.io.write(self.paths[slot], M.encode(state, gen))
    if ok then self.gen, self.slot = gen, slot end
    return ok and true or false
  end
  return st
end

return M
