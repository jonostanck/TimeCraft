-- Smoke test of the bundled watchface under the mock: boot, data changes, PLAY -> game (hub, mine,
-- backpack, play time, break) -> back,
-- lifecycle hooks, long animation run. Usage: lua5.4 tests/face_smoke.lua <bundle.lua>
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
utf8 = nil -- not present on the band (fw 3.2.8)
SCRIPT_PATH = 'tmp/app_build/lua/'
local tiltX, tiltY = 0, 0
SIM_TILT = function() return tiltX, tiltY end -- stands in for the accelerometer file
local lvgl = require('lvgl')
local dm = require('dataman')
dofile(arg[1] or 'tmp/app_build/lua/main.lua')
require('app.domain.gate').OFF = false -- the break is tested (testing builds switch it off)
local A = assert(TC_APP, 'face did not export test hooks')
local face = A.face
local function hidden(o) return o.flags[lvgl.FLAG.HIDDEN] == true end
local function check(c, msg) assert(c, msg) end

check(face.phase == 'day', 'mock time 12:48 should be day, got ' .. tostring(face.phase))
check(face.date.str == 'PT, 11 GRU', 'date text: ' .. tostring(face.date.str))
local cloud_x = face.clouds[1].x
lvgl.tick(10)
check(face.clouds[1].x > cloud_x, 'clouds drift over time')
face:update({ hour = 9, min = 30, month = 6 })
local sun_x = face.sun.g.props.x
face:update({ hour = 15, min = 30, month = 6 })
check(face.sun.g.props.x ~= sun_x, 'sun follows the time of day')
face:update({ hour = 12, min = 48, month = 12 })
-- night at 21:37
dm.push('timeHourHigh', 2) dm.push('timeHourLow', 1) dm.push('timeMinuteHigh', 3) dm.push('timeMinuteLow', 7)
check(face.phase == 'night', 'phase after 21:37')
local moon_f, star_f = {}, {}
local dot_f = {}
for _ = 1, 40 do
  face:step()
  moon_f[face.moon.img.props.x], star_f[face.stars[4].img.props.x], dot_f[face.stars[1].img.props.x] = true, true, true
end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
check(count(moon_f) == 3, 'the moon glow pulses through its 3 frames')
check(count(star_f) == 5, 'a cross star flares through its frames')
check(count(dot_f) == 2, 'a dot star blinks')
check(face.digits[1].props.x == -2 * face.digitW and face.digits[4].props.x == -7 * face.digitW, 'digit strips')
check(face.steps.str == '4732', 'steps text: ' .. tostring(face.steps.str))
dm.push('systemStatusBattery', 15)
check(not hidden(face.battLow) and hidden(face.battLevel), 'low battery icon')
dm.push('systemStatusBattery', 50)
check(hidden(face.battLow) and face.battLevel.props.w == 5 + 7, 'battery 50%: bar half full')
dm.push('systemStatusCharge', 1)
for _ = 1, 3 do face:step() end
check(face.battLevel.props.w == 5 + 8, 'charging: the bar grows from the level')
dm.push('systemStatusCharge', 0)
check(face.battLevel.props.w == 5 + 7, 'charging over: the level again')
dm.push('healthStepCount', 12345)
check(face.steps.str == '12345', 'steps grouping')
face:update({ food = 3.5 })
check(not hidden(face.food[3][1]) and not hidden(face.food[4][2]) and not hidden(face.food[5][3]) and hidden(face.food[5][1]), 'food 3.5 of 5')
face:update({ food = 5 })
-- the game behind PLAY (v0.4): hub, mine, backpack, play time, break
local scene = require('scene')
local game = A.game
local function Game_active_dur(st)
  for _, t in ipairs(st.tools) do if t.id == 'wooden_shovel' then return t.dur end end
end
local function tap(x, y)
  local o = scene.hit(lvgl, x, y)
  assert(o, 'nothing to tap at ' .. x .. ',' .. y)
  o:fire(lvgl.EVENT.CLICKED)
  return o
end
-- panning: the left edge slides the scene to its left end, the right edge back to the middle
local ground = face.scenes.plains.layers[3].g
local function settle() for _ = 1, 60 do face:step() end end
tap(4, 260) settle()
check(ground.props.x == 0 and face.pan == 1, 'left edge: the ground at its left end, got ' .. tostring(ground.props.x))
tap(208, 260) settle()
check(ground.props.x == -220 and face.pan == 0, 'right edge: back in the middle')
lvgl.tick(200)
local t0 = face.tick
check(scene.hit(lvgl, 106, 350) == face.play, 'a tap on the boy and his pet hits PLAY')
check(scene.hit(lvgl, 106, 108) == face.play and scene.hit(lvgl, 106, 448) == face.play, 'PLAY: from under the clock to over the food')
check(scene.hit(lvgl, 39, 300) ~= face.play and scene.hit(lvgl, 172, 300) ~= face.play, 'the 40 px edges pan, not PLAY')
face.play:fire(lvgl.EVENT.CLICKED)
check(game.current == game.ui.hub, 'PLAY opens the hub')
check(game.playing, 'play time runs in the game')
lvgl.tick(30)
check(face.tick == t0, 'face animation paused under the game')
-- mine: tap the mine tile, pick the shovel, dig a soft block
-- the menu (owner's boards): 6 tiles a page; page 1 academy, mine, chop, fishing, farm, walk
check(not hidden(game.tiles[1].box) and hidden(game.tiles[1].lock), 'menu tiles open in testing builds')
tap(154, 142)
check(game.current == game.ui.mine, 'mine tile opens the mine')
local st = game.state
local soft
for i, c in ipairs(st.mine.grid) do if c.id == 'dirt' or c.id == 'grass_block' or c.id == 'gravel' then soft = i break end end
if not soft then st.mine.grid[1].id, st.mine.grid[1].hp, soft = 'dirt', 2, 1 end
local id0 = st.mine.grid[soft].id
local before = st.bag[id0] or 0
tap(15 + 2 * 46 + 20, 224 + 3 * 46 + 6 + 20) -- third tool slot: wooden shovel
check(st.tool == 'shovel', 'shovel selected: ' .. tostring(st.tool))
local cx, cy = 15 + ((soft - 1) % 4) * 46 + 20, 224 + ((soft - 1) // 4) * 46 + 20
tap(cx, cy)
check((st.bag[id0] or 0) == before + 1, 'block in the bag after one shovel hit')
check(A.P.read_file(A.P.SAVE_DIR .. A.P.SAVE_PREFIX .. '_a.sav') or A.P.read_file(A.P.SAVE_DIR .. A.P.SAVE_PREFIX .. '_b.sav'), 'saved after a find')
-- debounce: an immediate second tap does nothing; after 250 ms it counts
local mined = st.mine.mined
st.mine.grid[soft].id, st.mine.grid[soft].hp = 'dirt', 2
tap(cx, cy)
check(st.mine.mined == mined, 'second tap within 250 ms ignored')
lvgl.tick(5)
tap(cx, cy)
check(st.mine.mined == mined + 1, 'tap after the debounce mines')
-- a hard block with a weak tool: nothing changes
st.mine.grid[2].id, st.mine.grid[2].hp = 'diamond', 6
lvgl.tick(5)
tap(15 + 46 + 20, 224 + 20)
check(st.mine.grid[2].hp == 6, 'diamond needs an iron pickaxe')
check(Game_active_dur(st) < 30, 'the shovel wears with use')
-- workshop: craft tab -> oak planks row (gold ring) -> MAKE
tap(106, 460) -- back to the hub
check(game.current == game.ui.hub, 'back from the mine to the hub')
tap(63, 399) -- the pager goes round: back from page 1 is the last page
check(game.hubPage == 3, 'menu pager round to 3')
tap(149, 399)
check(game.hubPage == 1, 'menu pager round to 1')
tap(149, 399) -- next page: workshop, backpack, pets, home, hero, worlds
check(game.hubPage == 2, 'menu page 2')
tap(58, 142)
check(game.current == game.ui.workshop, 'workshop tile')
tap(106, 146 + 26) -- first row: oak planks
check(game.workshop.recipe.id == 'craft_oak_planks', 'a row chooses the recipe')
local Text = require('app.ui.pixeltext').new(nil, require('app.content.font'), 'font')
for _, r in ipairs(require('app.content.mine_blocks').recipes) do -- names fit a workshop row
  local s = require('app.content.names_pl')[require('app.domain.workshop').result(r)]
  check(Text:width(s) <= 134, 'too long for a workshop row: ' .. s)
end
local planks, logs = st.bag.oak_planks or 0, st.bag.oak_log
lvgl.tick(5)
tap(106, 146 + 4 * 54 + 32 + 17)
check((st.bag.oak_planks or 0) == planks + 4 and st.bag.oak_log == logs - 1, 'planks crafted')
do -- the parent's counters: a new item is a card, a tool is gear
  local Parent, t, R = require('app.domain.parent'), os.time(), game.workshop.recipe
  local made, gear, cards = Parent.sum(st.parent, 'crafted', t), Parent.sum(st.parent, 'gear', t), Parent.sum(st.parent, 'entries', t)
  check(made == 1 and gear == 0, 'planks: made, not gear')
  local bag, pick = {}, nil
  for k, v in pairs(st.bag) do bag[k] = v end
  local disc, armor = {}, st.armor.wooden_helmet
  for k, v in pairs(st.discoveries) do disc[k] = v end
  for _, r in ipairs(require('app.content.mine_blocks').recipes) do if r.armor == 'wooden_helmet' then pick = r end end
  for _, inp in ipairs(pick.inputs) do st.bag[inp[1]] = inp[2] end
  st.armor.wooden_helmet, st.discoveries.wooden_helmet, game.workshop.recipe = nil, nil, pick
  lvgl.tick(5)
  game.workshop:craft()
  check(Parent.sum(st.parent, 'gear', t) == 1 and Parent.sum(st.parent, 'entries', t) == cards + 1, 'a helmet: gear and a new card')
  st.bag, st.discoveries, st.armor.wooden_helmet, st.equip.helmet, game.workshop.recipe = bag, disc, armor, nil, R
  lvgl.tick(5)
end
-- repair tab: the worn shovel is preselected; one plank repairs it
tap(148, 117)
check(game.workshop.tab == 2, 'repair tab')
local sh
for _, t in ipairs(st.tools) do if t.id == 'wooden_shovel' then sh = t end end
check(game.workshop.repUid == sh.uid, 'the most worn tool is preselected')
local d0 = sh.dur
lvgl.tick(5)
tap(106, 146 + 4 + 46 + 16 + 44 + 18 + 17) -- REPAIR under one row of tools
check(sh.dur > d0, 'repaired: ' .. d0 .. ' -> ' .. sh.dur)
tap(106, 460) -- repair tab -> hub
check(game.current == game.ui.hub, 'workshop back to the hub')
-- hero: carried tools, picker for the pickaxe slot
tap(58, 318)
check(game.current == game.ui.hero, 'hero tile')
tap(212 - 12 - 22, 158 + 6 + 22) -- pickaxe slot
check(game.hero.slot == 'pickaxe', 'pickaxe picker')
lvgl.tick(5)
tap(15 + 20, 158 + 10 + 20) -- the only pickaxe
check(game.hero.slot == nil, 'choosing returns to the hero')
tap(12 + 22, 158 + 6 + 22) -- helmet slot (none owned: only "take off")
check(game.hero.slot == 'helmet', 'helmet picker')
tap(106, 460)
check(game.hero.slot == nil and game.current == game.ui.hero, 'back from the picker')
tap(106, 460)
-- backpack
tap(154, 142)
check(game.current == game.ui.bag, 'backpack tile')
check(not hidden(game.bagSlots[1].clip), 'backpack shows items')
tap(106, 460)
-- world: the forest (open in testing builds); the watchface follows after playing (v0.6.10)
tap(154, 318)
check(game.current == game.ui.worlds, 'world tile')
lvgl.tick(5)
tap(106, 102 + 64 + 28) -- second row: the forest
check(st.world == 'forest', 'moved to the forest')
require('app.domain.game').ALL_WORLDS_OPEN = false -- the level locks (testing builds open every world)
game.worlds:paint() lvgl.tick(5) -- (the rows painted locked; taps that change the state are debounced)
tap(106, 102 + 3 * 64 + 28) -- fourth row: lush caves (level 7) stays locked at a low level, its window opens
check(st.world == 'forest' or require('app.domain.game').level(st.xp) >= 7, 'a locked world is not chosen')
check(require('app.domain.game').level(st.xp) >= 7 or not hidden(game.worlds.window.box), 'a locked world opens its window')
tap(30, 470)
check(hidden(game.worlds.window.box), 'a tap anywhere closes the window')
require('app.domain.game').ALL_WORLDS_OPEN = true
tap(106, 460)
check(game.current == game.ui.hub, 'back from the worlds')
-- a locked menu tile keeps its name and shows its level; a tap opens its window, a tap anywhere closes it
do
  local G = require('app.domain.game')
  G.ALL_WORLDS_OPEN = false
  local xp = st.xp
  st.xp, game.hubPage = 0, 1
  game:show_hub()
  check(game.tiles[4].locked and not game.tiles[4].name.str:match('%d') and game.tiles[4].lv.str == '2', 'a locked tile keeps its name, its level in the corner')
  tap(154, 230)
  check(not hidden(game.locked.box), 'a locked tile opens its window')
  tap(30, 470)
  check(hidden(game.locked.box) and game.current == game.ui.hub, 'a tap anywhere closes the window')
  st.xp = xp
  G.ALL_WORLDS_OPEN = true
  game:show_hub()
end
-- the parent panel (settings tile, page 3): a PIN set twice, the panel, a section switched off, built on
-- entry and gone after leaving; wrong PINs wait
do
  local Parent = require('app.domain.parent')
  local before = #lvgl.objects
  game.hubPage = 3 game:show_hub()
  tap(154, 318) -- the settings tile
  local pu = game.parent
  check(pu and game.current == pu:shown() and not Parent.has_pin(st.parent), 'settings asks to set a PIN')
  local function key(n) -- the keypad: 1-9, then del 0 ok
    local i = n == 0 and 11 or n == 'del' and 10 or n == 'ok' and 12 or n
    tap(16 + (i - 1) % 3 * 64 + 28, 160 + (i - 1) // 3 * 64 + 28)
  end
  for _, n in ipairs({ 1, 2, 3, 9, 'del', 4, 'ok', 1, 2, 3, 4, 'ok' }) do key(n) end
  check(game.current == pu:shown() and Parent.has_pin(st.parent) and st.parent.pin ~= '1234', 'the PIN set (hashed), the panel open')
  do -- a row turns green while held (owner 2026-12-18: every tile), back when let go
    local o = scene.hit(lvgl, 106, 174 + 32)
    local frame = o.children[1]
    o:fire(lvgl.EVENT.PRESSED)
    local held = frame.props.src
    o:fire(lvgl.EVENT.RELEASED)
    check(held:match('f_row_64_on') and not frame.props.src:match('_on'), 'a parent row green while held, got ' .. tostring(held))
  end
  tap(106, 174 + 32) -- TREŚCI
  check(game.current == pu:shown(), 'content')
  tap(60, 102 + 4 * 48 + 21) -- the fishing switch (AKADEMIA: WYBÓR GIER is the second row)
  check(st.parent.off.fishing, 'fishing switched off')
  tap(106, 460) tap(106, 460)
  check(game.current == game.ui.hub, 'back to the menu')
  lvgl.tick(3)
  check(pu:shown() == nil and #game.drops == 0, 'the panel is deleted after leaving')
  game.hubPage = 1 game:show_hub()
  check(game.tiles[4].locked and game.tiles[4].lv.str == '', 'a section switched off: dimmed with the padlock, no level')
  tap(154, 230)
  check(not hidden(game.locked.box) and hidden(game.locked.bar), 'its window says the parent switched it off')
  tap(30, 470)
  local now = os.time()
  for _ = 1, Parent.TRIES do Parent.try(st.parent, '0000', now) end
  check(Parent.try(st.parent, '1234', now) == 'wait' and Parent.try(st.parent, '1234', now + 61) == 'ok', 'wrong PINs wait 60 s')
  -- the periods: a counter reaches today's, the month's, the year's and the all-time records
  Parent.count(st.parent, 'blocks', now, 5)
  for _, per in ipairs(Parent.PERIODS) do check(Parent.sum(st.parent, 'blocks', now, per) >= 5, 'blocks counted for ' .. per) end
  check(#Parent.bars(st.parent, now, 'month') == 7 and #Parent.bars(st.parent, now, 'all') == 0, 'bars by months, none from the start')
  st.parent.off.fishing = nil
  game:show_hub()
  -- every switch does what it shows, at once (owner 2026-12-17: the hours worked with the switch off)
  local G, p = require('app.domain.game'), st.parent
  local d = os.date('*t')
  local m = d.hour * 60 + d.min
  p.sleep = { (m - 60) % 1440, (m + 60) % 1440 } -- now is inside the hours
  local data = { hour = face.data.hour, min = face.data.min }
  face.data.hour, face.data.min = d.hour, d.min
  local by_sun = require('app.domain.clock').night_level(d.hour, d.min, face.rise, face.set) >= 0.5
  local function asleep() face:set_look(G.look(st)) return face.asleep == 1 end
  game.hubPage = 3 game:show_hub()
  tap(154, 318)
  for _, n in ipairs({ 1, 2, 3, 4, 'ok' }) do key(n) end
  game.parent:time()
  p.quiet, p.paused = nil, nil
  check(asleep() == by_sun and not Parent.blocked(p, os.time()), 'quiet hours off: sleep by the sun, play open')
  tap(160, 294 + 28)
  check(p.quiet and asleep() and Parent.blocked(p, os.time()) == 'quiet', 'quiet hours on: asleep, play closed')
  local play = Parent.today(p, os.time()).play
  lvgl.tick(60)
  check(game.current == pu:shown() and game.playing and Parent.today(p, os.time()).play == play, 'a rule switched on does not throw the parent out; settings are not play time')
  p.sleep = { (m + 60) % 1440, (m + 120) % 1440 }
  check(not asleep() and not Parent.blocked(p, os.time()), 'on, outside the hours: awake, play open')
  tap(160, 294 + 28)
  check(not p.quiet and asleep() == by_sun, 'switched off again: by the sun')
  tap(160, 358 + 28)
  check(p.paused and Parent.blocked(p, os.time()) == 'paused', 'pause on')
  tap(160, 358 + 28)
  check(not p.paused and not Parent.blocked(p, os.time()), 'pause off')
  -- the pause for a time: the row opens its length; it ends by itself
  tap(50, 358 + 28)
  tap(12 + 114 + 36 + 15, 102 + 28) tap(12 + 114 + 36 + 15, 102 + 28) -- + twice: 30 minutes
  check(p.pause == 30 and not p.paused, 'a pause of 30 minutes chosen, not yet on')
  tap(106, 460)
  tap(160, 358 + 28)
  check(math.type(p.paused) == 'integer' and Parent.blocked(p, os.time()) == 'paused', 'paused with an end')
  check(not Parent.blocked(p, os.time() + 1801) and not p.paused, 'the pause ends by itself')
  p.sleep = { 1200, 420 }
  face.data.hour, face.data.min = data.hour, data.min
  face:set_look(G.look(st))
  tap(106, 460) tap(106, 460)
  lvgl.tick(3)
  check(game.current == game.ui.hub, 'back to the menu')
  game.hubPage = 1 game:show_hub()
end
-- armour worn in the game shows on the watchface hero
st.armor.wooden_helmet = true
require('app.domain.game').equip(st, 'helmet', 'wooden_helmet')
-- leaving the hub ends play time and resumes the face
tap(106, 460)
check(face.look.armor.helmet == 1, 'the watchface hero wears the helmet')
check(game.current == nil and not game.playing, 'back to the watchface')
lvgl.tick(10)
check(face.tick == t0 + 10, 'animation resumed')
pageOnPause() lvgl.tick(5) check(face.tick == t0 + 10, 'paused on pageOnPause')
pageOnResume()
do -- paused by the parent: no empty clock on the break screen; the padlock, the PIN, then the menu for one play
  local p = st.parent
  local function pin(s) for c in s:gmatch('.') do
    local i = c == 'k' and 12 or tonumber(c)
    tap(16 + (i - 1) % 3 * 64 + 28, 160 + (i - 1) // 3 * 64 + 28) end end
  p.paused, p.wait = true, 0
  face.play:fire(lvgl.EVENT.CLICKED) lvgl.tick(10)
  check(game.current == game.ui.rest and hidden(game.restTime.holder.parent), 'paused until switched off: no clock')
  tap(184, 118)
  check(game.current == game.parent:shown(), 'the padlock asks for the PIN')
  tap(106, 460)
  check(game.current == game.ui.rest, 'BACK: the break screen again')
  tap(184, 118) pin('4321k')
  check(game.current == game.parent:shown() and not game.playing, 'a wrong PIN lets nobody in')
  pin('1234k') lvgl.tick(40)
  check(game.current == game.ui.hub and game.playing and p.paused, 'the PIN opens the menu; the pause stays set')
  game.hubPage = 3 game:show_hub()
  tap(154, 318)
  check(game.parent:shown() and game.current == game.parent:shown(), 'the settings open')
  tap(106, 134) -- CZAS GRY: the panel is there at once, no PIN asked again
  tap(160, 358 + 28)
  check(not p.paused, 'no second PIN: the pause switched off in the settings')
  p.paused = true
  tap(106, 460) tap(106, 460) lvgl.tick(3)
  check(game.current == game.ui.hub, 'back in the menu')
  tap(106, 460) lvgl.tick(10)
  face.play:fire(lvgl.EVENT.CLICKED) lvgl.tick(10)
  check(game.current == game.ui.rest and not game.passed, 'the next play is closed again')
  tap(184, 118) tap(106, 460)
  check(game.current == game.ui.rest and not game.playing, 'and asks for the PIN again')
  tap(106, 460) lvgl.tick(10)
  p.paused = nil
end
pageOnResume() ScreenStateChangedCB('ON', 'OFF') ScreenStateChangedCB('OFF', 'ON')
-- play time runs out: summary, then the break; PLAY shows the return time
local now = os.time()
TC_NOW = function() return now end
face.play:fire(lvgl.EVENT.CLICKED)
check(game.current == game.ui.hub, 'second session')
now = now + 400
lvgl.tick(1)
check(game.current == game.ui.sum, 'summary when the time is used up')
lvgl.tick(130)
check(game.current == nil, 'summary closes by itself (8 s)')
check(face.resting, 'PLAY shows the break')
face.play:fire(lvgl.EVENT.CLICKED)
check(game.current == game.ui.rest, 'break screen on PLAY during the cooldown')
check(game.restTime.str:match('^%d%d:%d%d$'), 'return time HH:MM: ' .. tostring(game.restTime.str))
check(game.ui.rest.props.y > 0, 'the break screen slides in from the bottom')
lvgl.tick(10)
check(game.ui.rest.props.y == 0, 'slide-in done after 10 frames')
tap(106, 460)
check(game.current == nil, 'break screen closes')
check(not hidden(game.ui.rest), 'the break screen slides down out of view')
lvgl.tick(10)
check(hidden(game.ui.rest) and game.ui.rest.props.y == 0, 'slid out: hidden and back in place')
now = now + 3301
game:refresh_face()
check(not face.resting, 'after the break PLAY is back')
TC_NOW = nil
lvgl.tick(3000)
check(#A.P.errors == 0, 'platform errors: ' .. table.concat(A.P.errors, '\n'))
-- wrist tilt: leaning right moves the tree and the mountain left (the mountain most), the ground
-- stays; only sideways; a still wrist drifts back to the centre
ScreenStateChangedCB(nil, 'OFF') ScreenStateChangedCB(nil, 'ON')
check(face.tilt == nil, 'the tilt sensor waits after waking')
lvgl.tick(11)
check(face.tilt ~= nil, 'the tilt sensor opens ~0.7 s after waking')
local sl = face.scenes[face.world].layers -- the start world's: far, middle, front
local mtn, fr, mea = sl[1], sl[2], sl[#sl]
tiltX, tiltY = -6, 6
lvgl.tick(20)
local dMtn, dFor, dMea = mtn.g.props.x - mtn.x0 - mtn.ox, fr.g.props.x - fr.x0 - fr.ox, mea.g.props.x - mea.x0 - mea.ox
check(dMea == 0 and dFor < 0 and dMtn < dFor, 'tilt depth: mtn ' .. dMtn .. ', forest ' .. dFor .. ', meadow ' .. dMea)
check(mtn.g.props.y == mtn.y0, 'the layers move only sideways')
check(math.abs(dMtn) <= -mtn.rx // 2, 'tilt clamped')
lvgl.tick(4000)
check(mtn.g.props.x == mtn.x0 + mtn.ox and mtn.g.props.y == mtn.y0, 'still wrist settles back to the centre')
-- the cave (world 'mine'): its own scene, the figures on its floor; the torch flickers, the crystal and ores glint
local plainsScene = face.cur
local function live() -- objects not deleted, nor inside a deleted one
  local n = 0
  for _, o in ipairs(lvgl.objects) do
    local p = o
    while p and not p.deleted do p = rawget(p, 'parent') end
    if not p then n = n + 1 end
  end
  return n
end
local before = live()
face:set_look({ biome = 'mine' })
local cave = face.scenes.mine
check(not hidden(cave.g) and plainsScene.g.deleted and plainsScene.near.deleted and plainsScene.camp.g.deleted and hidden(face.skyG),
  'the mine world shows the cave, no sky; the plains deleted first (owner: the old world out of memory)')
check(hidden(cave.layers[1].g) and not hidden(face.cover), 'a new world shows a layer a frame, the loader over it')
for _ = 1, #cave.layers + 1 do face:step() end
check(not hidden(cave.layers[#cave.layers].g) and not hidden(cave.near) and not cave.reveal and hidden(face.cover), 'all its layers shown, back to front; the loader gone')
local fl, sp = {}, {}
for _ = 1, 40 do face:step() fl[cave.anims[2].img.props.x], sp[cave.anims[3].img.props.x] = true, true end
check(count(fl) == 4 and count(sp) == 7, 'torch flame 4 frames, glint 6 frames and a pause')
tap(4, 260) settle()
check(cave.layers[2].g.props.x == 0 and face.front.g.props.x == 222 - face.E, 'the cave pans 222 px, the figures with it')
check(cave.layers[1].g.props.x == -222 + 120 + cave.layers[1].ox, 'the far cave less (parallax)')
tap(208, 260) settle()
face:set_look({ biome = 'snow' }) -- the snowy taiga: the plains' layout in winter, under the same sky
check(not hidden(face.scenes.snow.g) and cave.g.deleted and not hidden(face.skyG), 'the snow world shows the taiga under the sky')
face:set_look({ biome = 'jungle' }) -- the jungle: vines sway, fireflies wander only at night
local jg, vf, fx, night = face.scenes.jungle, {}, {}, face.night
face:set_night(1)
for _ = 1, 40 do face:step() vf[jg.anims[3].img.props.x], fx[jg.anims[5].g.props.x] = true, true end
check(not hidden(jg.g) and not hidden(face.skyG) and count(vf) == 4, 'jungle shown, its vine sways through 4 frames')
check(not hidden(jg.anims[5].g) and count(fx) > 3, 'at night the fireflies wander')
tap(4, 260) settle()
check(jg.near.props.x == jg.layers[3].g.props.x and jg.near.props.x == 0, 'the fireflies pan with the grass (fastest)')
tap(208, 260) settle()
face:set_night(0) face:step() face:step()
check(hidden(jg.anims[5].g), 'no fireflies by day')
face:set_night(night)
face:set_look({ biome = 'desert' }) -- the desert: its night a veil over the day pictures; a gust runs along
local ds, gx = face.scenes.desert, {}
for _ = 1, 100 do face:step() gx[ds.anims[3].g.props.x] = true end
check(not hidden(ds.g) and count(gx) > 10, 'the desert gust drags sand along')
face:set_look({ biome = 'ocean' }) -- the ocean: fish swim by, bubbles rise
local oc, fx2, by2 = face.scenes.ocean, {}, {}
for _ = 1, 100 do face:step() fx2[oc.anims[2].g.props.x], by2[oc.anims[15].g.props.y] = true, true end
check(not hidden(oc.g) and count(fx2) > 10 and count(by2) > 10, 'the ocean fish swim and its bubbles rise')
face:set_look({ biome = 'forest' })
check(not hidden(face.scenes.forest.g) and not face.scenes.plains and not hidden(face.skyG), 'the forest: its own scene under the sky')
-- the shooting star: at night across the shared sky and the starfall isles' own sky, gone after its flight and by day
for _, w in ipairs({ 'forest', 'endless' }) do
  face:set_look({ biome = w })
  local n0, m = face.night, face.scenes[w].meteor or face.meteor
  face:set_night(1)
  m.at = face.tick + 1
  face:step() face:step()
  local up = not hidden(m.g)
  for _ = 1, 40 do face:step() end
  check(up and hidden(m.g), w .. ': a shooting star flies at night and is gone after it')
  face:set_night(n0)
end
face:set_look({ biome = 'plains' })
check(live() <= before + 40, 'switching worlds does not pile up objects: ' .. before .. ' -> ' .. live())
face:set_look({ biome = 'forest' })
print('face smoke OK (v' .. A.version .. ', ' .. #lvgl.objects .. ' objects)')
