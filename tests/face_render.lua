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
lvgl.tick(ticks)
TC_APP.face:update({ emeralds = TC_LOOK.emeralds })
-- TC_ARMOR=helmet,chest,legs,boots tiers (0-4): the hero dressed as in the game (v0.6.10)
if os.getenv('TC_ARMOR') then
  local t, a = {}, {}
  for n in os.getenv('TC_ARMOR'):gmatch('%d') do t[#t + 1] = tonumber(n) end
  for k, slot in ipairs({ 'helmet', 'chestplate', 'leggings', 'boots' }) do a[slot] = t[k] or 0 end
  TC_APP.face:set_look({ armor = a })
end
local g = TC_APP.game
if hub == 'facerest' then
  g.state.time.blocked_until = os.time() + 47 * 60
  g:refresh_face()
elseif hub == 'rest' then
  TC_NOW = function() return os.time() + 0 end
  g.state.time.blocked_until = os.time() + 47 * 60
  g:refresh_face()
  TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
elseif hub and hub ~= '-' then
  TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
  if hub == 'mine' then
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
  elseif hub == 'worlds' then
    g.state.xp = 160 -- level 5: the first seven worlds are open
    g.state.world = 'snow'
    g.worlds:open()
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
