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
local A = assert(TC_APP, 'face did not export test hooks')
local face = A.face
local function hidden(o) return o.flags[lvgl.FLAG.HIDDEN] == true end
local function check(c, msg) assert(c, msg) end

check(face.phase == 'day', 'mock time 12:48 should be day, got ' .. tostring(face.phase))
check(face.date.str == 'PIĄTEK, 11 GRUDNIA', 'date text: ' .. tostring(face.date.str))
check(face.steps.str == '4732', 'steps text: ' .. tostring(face.steps.str))
-- night at 21:37
dm.push('timeHourHigh', 2) dm.push('timeHourLow', 1) dm.push('timeMinuteHigh', 3) dm.push('timeMinuteLow', 7)
check(face.phase == 'night', 'phase after 21:37')
check(face.digit[1][1].props.x == -2 * face.digitW and face.digit[4][2].props.x == -7 * face.digitW, 'digit strips')
-- battery
dm.push('systemStatusBattery', 15)
check(hidden(face.battF) and not hidden(face.battL), 'low battery icon')
dm.push('systemStatusBattery', 50)
check(not hidden(face.battF) and not hidden(face.battCover), 'battery 50% partly covered')
dm.push('healthStepCount', 12345)
check(face.steps.str == '12345', 'steps grouping')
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
lvgl.tick(200)
local t0 = face.tick
check(scene.hit(lvgl, 106, 408) == face.play, 'tap on GRAJ hits PLAY')
face.play:fire(lvgl.EVENT.PRESSED)
check(not hidden(face.playDown), 'pressed state')
face.play:fire(lvgl.EVENT.CLICKED)
check(hidden(face.playDown), 'released after click')
check(game.current == game.ui.hub, 'PLAY opens the hub')
check(game.playing, 'play time runs in the game')
lvgl.tick(30)
check(face.tick == t0, 'face animation paused under the game')
-- mine: tap the mine tile, pick the shovel, dig a soft block
tap(58, 148)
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
check(A.P.read_file(A.P.SAVE_DIR .. 'timecraft_a.sav') or A.P.read_file(A.P.SAVE_DIR .. 'timecraft_b.sav'), 'saved after a find')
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
tap(154, 148)
check(game.current == game.ui.workshop, 'workshop tile')
tap(106, 146 + 26) -- first row: oak planks
check(game.workshop.recipe.id == 'craft_oak_planks', 'a row chooses the recipe')
local planks, logs = st.bag.oak_planks or 0, st.bag.oak_log
lvgl.tick(5)
tap(106, 146 + 4 * 54 + 32 + 17)
check((st.bag.oak_planks or 0) == planks + 4 and st.bag.oak_log == logs - 1, 'planks crafted')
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
tap(154, 236)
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
tap(58, 236)
check(game.current == game.ui.bag, 'backpack tile')
check(not hidden(game.bagSlots[1].clip), 'backpack shows items')
tap(106, 460)
-- world: the forest is open from the start; the watchface follows after playing (v0.6.10)
tap(106, 312)
check(game.current == game.ui.worlds, 'world tile')
lvgl.tick(5)
tap(106, 116 + 58 + 26) -- second row: the forest
check(st.world == 'forest', 'moved to the forest')
tap(106, 116 + 3 * 58 + 26) -- fourth row: lush caves (level 2) stays locked at level 1
check(st.world == 'forest' or require('app.domain.game').level(st.xp) >= 2, 'a locked world is not chosen')
tap(106, 460)
check(game.current == game.ui.hub, 'back from the worlds')
-- armour worn in the game shows on the watchface hero
st.armor.wooden_helmet = true
require('app.domain.game').equip(st, 'helmet', 'wooden_helmet')
-- leaving the hub ends play time and resumes the face
tap(106, 460)
check(face.world == 'forest', 'the watchface shows the chosen world: ' .. tostring(face.world))
check(face.look.armor.helmet == 1, 'the watchface hero wears the helmet')
check(game.current == nil and not game.playing, 'back to the watchface')
lvgl.tick(10)
check(face.tick == t0 + 10, 'animation resumed')
pageOnPause() lvgl.tick(5) check(face.tick == t0 + 10, 'paused on pageOnPause')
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
tap(106, 460)
check(game.current == nil, 'break screen closes')
now = now + 3301
game:refresh_face()
check(not face.resting, 'after the break PLAY is back')
TC_NOW = nil
lvgl.tick(3000)
check(#A.P.errors == 0, 'platform errors: ' .. table.concat(A.P.errors, '\n'))
-- v0.2 HUD: emerald badge, hearts, glowing minutes at night only
check(face.emeralds.str == tostring(game.state.wallet) and game.state.wallet >= 1, 'badge shows the wallet (first finds pay an emerald)')
face:update({ emeralds = 128, hearts = 3 })
check(face.emeralds.str == '128', 'emerald counter')
check(not hidden(face.hearts[3].f) and hidden(face.hearts[4].f) and not hidden(face.hearts[4].e), 'hearts 3 of 5')
-- wrist tilt: leaning right moves forest and mountains left (mountains most), the ground (meadow
-- and underground, one picture since v0.6.14) stays; leaning toward you moves the mountains up;
-- a still wrist drifts back to the centre
local mtn, fr, mea = face.layers[1], face.layers[2], face.layers[3]
tiltX, tiltY = -6, 6
lvgl.tick(20)
local dMtn, dFor, dMea = mtn.g.props.x - mtn.x0, fr.g.props.x - fr.x0, mea.g.props.x - mea.x0
check(dMea == 0 and dFor < 0 and dMtn < dFor, 'tilt depth: mtn ' .. dMtn .. ', forest ' .. dFor .. ', meadow ' .. dMea)
check(mtn.g.props.y < mtn.y0, 'lean toward you lifts the mountains: ' .. (mtn.g.props.y - mtn.y0))
check(math.abs(dMtn) <= -mtn.rx // 2, 'tilt clamped')
lvgl.tick(4000)
check(mtn.g.props.x == mtn.x0 and mtn.g.props.y == mtn.y0, 'still wrist settles back to the centre')
print('face smoke OK (v' .. A.version .. ', ' .. #lvgl.objects .. ' objects)')
