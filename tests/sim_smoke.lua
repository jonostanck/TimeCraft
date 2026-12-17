-- The browser simulator's conditions under lua5.4: Fengari has no io library (and no files), so
-- the bundled face must boot, draw its text and open the game without `io`. Drives the face
-- through sim/web/driver.lua exactly as the web page does (SIM_start, SIM_down/SIM_up).
-- usage: lua5.4 tests/sim_smoke.lua <bundle.lua>
package.path = 'sim/mock/?.lua;' .. package.path
local bundle = arg[1] or 'tmp/app_build_classic/lua/main.lua'
local lvgl = require('lvgl')
require('dataman') require('scene')
io = nil -- like Fengari in the browser
collectgarbage = function() error('lua_gc not implemented') end -- Fengari's (the page's error, owner 2026-12-17)
SIM_main = function() dofile(bundle) end
dofile('sim/web/driver.lua')
SIM_start(12, 48, 11, 12, 4732, 82)
local A = assert(TC_APP, 'face did not start without io')
assert(A.face.date.str and #A.face.date.str > 0, 'date text drawn')
for _ = 1, 5 do SIM_tick() end
SIM_biome('mine') -- the page's world picker
assert(A.face.world == 'mine' and A.game.state.world == 'mine', 'the world picker shows the cave')
SIM_biome('plains')
local function click(x, y) SIM_down(x, y) SIM_up(x, y) end
click(8, 350) click(204, 350) click(106, 90) click(106, 460)
assert(A.game.current == nil, 'the strips beside the clock, the clock and the food do not open the menu')
click(106, 350) -- the boy and his pet
assert(A.game.current == A.game.ui.hub, 'GRAJ opens the menu in the simulator')
for _ = 1, 10 do SIM_tick() end -- the menu slides in
click(154, 142) -- the mine tile (menu page 1)
assert(A.game.current == A.game.ui.mine, 'menu tile opens the mine in the simulator')
assert(#A.P.errors == 0, table.concat(A.P.errors, '\n'))
assert(#SIM_frame() > 0)
print('sim smoke OK (no io, ' .. #lvgl.objects .. ' objects)')
