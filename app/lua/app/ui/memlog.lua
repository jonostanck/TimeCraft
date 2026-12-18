-- Memory test build only (TC_MEMLOG=1, owner 2026-12-18: restarts on world switches): a line on top of every
-- screen with the band's free memory (W), its largest free block (N) and the Lua heap (L), in KB, and the
-- last record before the previous start (PRZED). Records go to a file at each world switch, every 2 s for
-- 20 s after it, else every minute, so the one before a restart survives it.
local M = {}

function M.new(P, text, face)
  local file = P.SAVE_DIR .. P.SAVE_PREFIX .. '_memlog.txt'
  local log = {}
  for l in (P.read_file(file) or ''):gmatch('[^\n]+') do log[#log + 1] = l end
  local before = log[#log] or '-'
  local function mem()
    local s, head, row = P.read_file('/proc/meminfo') or ''
    for l in s:gmatch('[^\n]+') do
      if not head and l:find('free') then head = l elseif head and not row and l:find('%d') then row = l end
    end
    local m, i, nums = {}, 0, {}
    for n in (row or ''):gmatch('%d+') do nums[#nums + 1] = tonumber(n) end
    for w in (head or ''):gmatch('%a+') do i = i + 1 m[w] = nums[i] end
    local function kb(v) return v and tostring(v // 1024) or '?' end
    local ok, lua = pcall(collectgarbage, 'count') -- (the browser simulator has no GC call)
    return string.format('W %s N %s L %s', kb(m.free), kb(m.maxfree or m.largest), ok and tostring(math.floor(lua)) or '?')
  end
  local function now(tag) return os.date('%H:%M:%S ') .. (tag or face.world or '?'):upper() .. ' ' .. mem() end
  local function record(tag)
    log[#log + 1] = now(tag)
    while #log > 30 do table.remove(log, 1) end
    P.write_file(file, table.concat(log, '\n') .. '\n')
  end
  local over, line, fast, tick = nil, nil, 0, 0
  local function draw()
    -- kept over every screen: raised if the band's LVGL binding can (move_foreground), else made again
    -- (the newest top-level box lies over the others)
    local up = over and pcall(function() over:move_foreground() end)
    if not up then
      if over then P.delete(over) end
      over = P.box(nil, 4, 100, P.W - 8, 52, 0x000000, 80)
      line = text:text(over, 4, 4, '', 'left', P.W - 16)
      text:text(over, 4, 28, 'PRZED ' .. before, 'left', P.W - 16)
    end
    line:set(now())
  end
  local show = face.show_world
  function face.show_world(self, biome)
    if biome ~= self.world then record('+' .. biome) fast = 10 end
    return show(self, biome)
  end
  record('START')
  draw()
  P.timer(2000, function()
    tick = tick + 1
    if fast > 0 then fast = fast - 1 record() elseif tick % 30 == 0 then record() end
    draw()
  end)
end

return M
