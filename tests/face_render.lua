-- Run the bundled face under the mock and dump what LVGL would draw (for `tc render`).
-- usage: lua5.4 tests/face_render.lua <bundle.lua> <out.txt> <hour> <min> <ticks> [hub]
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
utf8 = nil -- not present on the band (fw 3.2.8)
SCRIPT_PATH = 'tmp/app_build/lua/'
local lvgl = require('lvgl')
local dm = require('dataman')
local bundle, out, hour, min, ticks, hub, home = arg[1], arg[2], tonumber(arg[3]), tonumber(arg[4]), tonumber(arg[5]), arg[6], arg[7]
-- preview value the game will provide later (wallet)
TC_LOOK = { emeralds = tonumber(os.getenv('TC_EMERALDS') or '128'), biome = os.getenv('TC_BIOME') }
dm.values.timeHourHigh, dm.values.timeHourLow = hour // 10, hour % 10
dm.values.timeMinuteHigh, dm.values.timeMinuteLow = min // 10, min % 10
dm.values.healthStepCount, dm.values.systemStatusBattery = 6482, 82
dofile(bundle)
require('app.domain.gate').OFF = os.getenv('TC_GATE_OFF') == '1' -- renders show the break screens
lvgl.tick(ticks)
TC_APP.face:update({ emeralds = TC_LOOK.emeralds })
-- TC_ARMOR=helmet,chest,legs,boots tiers (0-4): the hero dressed as in the game (v0.6.10)
if os.getenv('TC_ARMOR') then
  local t, a = {}, {}
  for n in os.getenv('TC_ARMOR'):gmatch('%d') do t[#t + 1] = tonumber(n) end
  for k, slot in ipairs({ 'helmet', 'chestplate', 'leggings', 'boots' }) do a[slot] = t[k] or 0 end
  TC_APP.face:set_look({ armor = a })
end
-- TC_PAN=-1|1: the scene panned to its right or left end
if os.getenv('TC_PAN') then
  TC_APP.face.pan = tonumber(os.getenv('TC_PAN'))
  for _ = 1, tonumber(os.getenv('TC_STEPS') or '60') do TC_APP.face:step() end
end
local g = TC_APP.game
if hub == 'daysleep' or hub == 'nightawake' then -- the parent's bedtime by day: the camp in its day colours;
  -- awake after dark: the figures in the night's shade
  TC_APP.face:set_look({ sleep = hub == 'daysleep' and { 700, 800 } or { 1380, 420 } })
  TC_APP.face:update({ hour = hour, min = min })
  lvgl.tick(5)
elseif hub == 'facerest' then
  g.state.time.blocked_until = os.time() + 47 * 60
  g:refresh_face()
elseif hub == 'rest' then
  TC_NOW = function() return os.time() + 0 end
  require('app.domain.parent').set_pin(g.state.parent, '1234') -- (the padlock shows once a PIN is set)
  g.state.time.blocked_until = os.time() + 47 * 60
  g:refresh_face()
  TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
  lvgl.tick(10) -- (the screen slides in)
elseif hub == 'restpause' or hub == 'restpause2' then -- paused by the parent: until switched off; 2: for an hour
  local pp = g.state.parent
  require('app.domain.parent').set_pin(pp, '1234')
  pp.pause = hub == 'restpause2' and 60 or 0
  require('app.domain.parent').set_pause(pp, true, os.time())
  TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
  lvgl.tick(10)
elseif hub and hub ~= '-' then
  TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
  if hub:match('^hublock') then -- locked tiles (level 2: the farm opens at 3), hublock2: its window
    require('app.domain.game').ALL_WORLDS_OPEN = false
    g.state.xp, g.hubPage = 40, 1
    g:show_hub()
    lvgl.tick(10)
    if hub == 'hublock2' then g.tiles[5].box:fire(lvgl.EVENT.CLICKED) end
  elseif hub:match('^hub') then -- the menu, page hub, hub2, hub3
    g.hubPage = tonumber(hub:sub(4)) or 1
    g:show_hub()
    lvgl.tick(10)
  elseif hub == 'mine' then
    g.state.mine.grid[6].id, g.state.mine.grid[6].hp = 'stone', 2 -- a cracked cell for the preview
    g.state.mine.grid[7].id, g.state.mine.grid[7].hp = 'coal', 1
    g:show_mine()
    -- TC_GEAR: the hero in iron helmet and diamond chestplate, a diamond pickaxe in hand
    if os.getenv('TC_GEAR') then
      g.state.equip.helmet, g.state.equip.chestplate = 'iron_helmet', 'diamond_chestplate'
      local uid = 900
      g.state.tools[#g.state.tools + 1] = { uid = uid, id = 'diamond_pickaxe', dur = 50 }
      g.state.equip.pickaxe = uid
      g:show_mine()
    end
    -- TC_SWING=<ticks after a blow>: the digging scene in that moment of the swing
    if os.getenv('TC_SWING') then
      g.swingAt = { t = 0, id = 'stone', hp = 1, max = 2 }
      for k = 0, tonumber(os.getenv('TC_SWING')) do g:dig_step(k) end
    end
  elseif hub == 'bag' then
    for k, n in pairs({ coal = 3, iron_ore = 1, copper_ore = 2, gravel = 5 }) do g.state.bag[k] = n end
    g:show_bag()
  elseif hub == 'workshop' or hub == 'craft' or hub == 'repair' then
    for k, n in pairs({ oak_planks = 2, cobblestone = 5, coal = 2, iron_ore = 1 }) do g.state.bag[k] = n end
    g.state.discoveries.cobblestone, g.state.discoveries.iron_ore, g.state.discoveries.coal = true, true, true
    g.state.tools[1].dur = 9
    g.workshop:open()
    if os.getenv('TC_PAGE') then g.workshop.page = tonumber(os.getenv('TC_PAGE')) g.workshop:paint() end
    if hub == 'craft' then g.workshop:open_recipe(2) end
    if hub == 'repair' then g.workshop:set_tab(2) end
  elseif hub == 'hero' or hub == 'picker' or hub:match('^hero_') then
    local G = require('app.domain.game')
    g.state.xp = 47
    g.state.stats.blocks, g.state.stats.finds = 128, 9
    -- hero_<tier>: a full set of one tier; hero_none: no armour (hair shown)
    local tier = hub:match('^hero_(%a+)$')
    local set = { 'iron_helmet', 'diamond_chestplate', 'stone_leggings', 'wooden_boots' }
    if tier == 'none' then set = {}
    elseif tier then set = { tier .. '_helmet', tier .. '_chestplate', tier .. '_leggings', tier .. '_boots' } end
    for _, id in ipairs({ 'iron_helmet', 'diamond_chestplate', 'stone_leggings', 'wooden_boots', 'wooden_helmet' }) do
      g.state.armor[id] = true
    end
    for _, id in ipairs(set) do g.state.armor[id] = true end
    for _, id in ipairs(set) do G.equip(g.state, require('app.content.mine_blocks').armor[id].slot, id) end
    g.hero:open()
    if hub == 'picker' then g.hero:pick('helmet') end
  elseif hub:match('^lexall_') then -- lexall_<zoom>: the 500 lexicon pictures through the academy's slot, in order
    local ac, zb = g.academy, tonumber(hub:match('%d+'))
    ac:open()
    local scr = lvgl.Object(nil, { w = 212, h = 520 })
    for i = 1, 500 do ac.slot(scr, zb).put({ 'lex', i }, 106, 260, zb) end
  elseif hub:match('^ac_') then -- AKADEMIA: ac_list, ac_levels, ac_wrong, ac_right, ac_<game>_<level>[_<task>] (a task), ac_done
    local ac = g.academy
    g.state.academy.seed = tonumber(os.getenv('TC_SEED')) or 1 -- (TC_SEED: another round; a task kind picked by its number)
    ac:open()
    local what, lv, n, how = hub:match('^ac_(%a+)_?(%d*)_?(%d*)_?(%a?)$') -- (how: w/r, the task answered wrong/right)
    if what == 'levels' then -- (levels 1-2 passed: 3 open, 4-6 shut)
      g.state.academy.done = { count1 = true, count2 = true }
      ac:levels_of('count')
    elseif what == 'done' then ac.game, ac.level, ac.right = 'math', 1, 5 ac:finish()
    elseif what == 'way' then -- the path game with three steps laid out (owner 2026-12-18)
      g.state.parent.age = 4
      ac.game = 'logic'
      g.state.academy.done = { logic1 = true } -- (level 2 opens after level 1)
      ac:start(2)
      for _, i in ipairs({ 2, 2, 4 }) do g.lastHit = nil ac:answer(i) end
    elseif what == 'wrong' or what == 'right' then -- a counting task answered (boards hint, correct)
      g.state.parent.age = 4
      ac.game = 'count'
      ac:start(1)
      local k = ac.task.right
      g.lastHit = nil
      ac:answer(what == 'right' and k or k % 3 + 1)
      if ac.wait then ac.wait = 1e9 end -- (held on the green tile)
    elseif what ~= 'list' then
      g.state.parent.age = 4
      ac.game = what
      g.state.academy.done = { [what .. (tonumber(lv) - 1)] = true }
      ac:start(tonumber(lv))
      for _ = 2, tonumber(n) or 1 do ac.wait = nil ac:next_task() end
      if how ~= '' and ac.task and ac.task.right then
        g.lastHit = nil
        ac:answer(how == 'r' and ac.task.right or ac.task.right % #(ac.task.ans or { 1, 2, 3 }) + 1)
        if ac.wait then ac.wait = 1e9 end
      end
    end
  elseif hub:match('^ar_') then -- the skill games: ar_<game>[_<frames played>], ar_<game>_end (its end)
    local what, n = hub:match('^ar_(%a+)_?(%w*)$')
    g.academy:open()
    g.academy:play(what)
    local A = g.academy.arcade
    if n == 'end' then A:finish(what == 'cart' and 148 or 42, '%d ' .. (what == 'cart' and 'M' or 'S'), 23)
    else
      local st -- (the cart rides on, its hearts kept: the hills and the archers come into view)
      for i = 1, 20 do local k, v = debug.getupvalue(A.tick, i) if k == 's' then st = v end end
      for _ = 1, tonumber(n) or 0 do if st and st.hearts then st.hearts = 3 end A:tick() end
    end
  elseif hub:match('^worlds') then -- level 4 (the board's): the plains home, the forest open; worlds2: page 2, a locked world's window
    require('app.domain.game').ALL_WORLDS_OPEN = false
    g.state.xp, g.state.world = 250, 'plains'
    g.worlds:open()
    if hub == 'worlds2' then
      g.worlds.page = 2
      g.worlds:paint()
      g.worlds.rows[3].box:fire(lvgl.EVENT.CLICKED)
    end
  elseif hub:match('^p_') then -- the parent panel: p_<screen>[2] (a sample week, sections off, page 2)
    local pp, now = g.state.parent, os.time()
    pp.off.fishing, pp.off.chest, pp.off.market, pp.quiet = true, true, true, true
    for i, m in ipairs({ 15, 36, 23, 54, 42, 30, 10 }) do
      local d = require('app.domain.parent').today(pp, now - (7 - i) * 86400)
      d.play, d.blocks, d.crafted = m * 60, 12 * i, i
    end
    require('app.domain.parent').count(pp, 'play', now, 3 * 3600) -- the month, year and all-time records
    if os.getenv('TC_BIG') then -- the longest counters: 7 digits
      for _, k in ipairs({ 'lessons', 'blocks', 'wood', 'fish', 'crops', 'steps', 'crafted', 'fed', 'placed', 'gear', 'entries', 'chests', 'quests', 'trophies', 'trades' }) do
        require('app.domain.parent').count(pp, k, now, 3888888)
      end
    end
    local scr, two = hub:match('^p_(%a+)(2?)$')
    g:open_parent(function() end)
    local pu = g.parent
    if two == '2' then pu.cpage, pu.ppage = 3, tonumber(os.getenv('TC_PAGE') or '2') end
    pu.period = tonumber(os.getenv('TC_PERIOD') or '2') -- POSTĘPY's period (1 today .. 5 from the start)
    if scr ~= 'pin' then pu[scr](pu) end
    if scr == 'continents' and two == '2' then pu:cities() end
    lvgl.tick(10)
  elseif hub == 'bag2' then
    for _, id in ipairs(require('app.content.mine_blocks').icons) do
      if require('app.content.mine_blocks').by_id[id] then g.state.bag[id] = 3 end
    end
    g.state.bag.oak_planks, g.state.bag.stick, g.state.bag.iron_ingot = 12, 7, 2
    g:show_bag()
  elseif hub == 'sum' then
    g.state.session = { blocks = 14, finds = 2, emeralds = 1 }
    g.state.time.play_from = os.time() - 400
    lvgl.tick(1)
    TC_APP.face:update({ emeralds = TC_LOOK.emeralds })
  end
end
assert(#TC_APP.P.errors == 0, table.concat(TC_APP.P.errors, '\n'))

local lines = require('scene').dump(lvgl)
local f = assert(io.open(out, 'w'))
f:write(table.concat(lines, '\n'), '\n')
f:close()
