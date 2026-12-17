-- Structural smoke test only: the mock does not decode images or emulate the band.
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
SCRIPT_PATH = 'test/'
local lvgl = require('lvgl')
dofile(assert(arg[1]))
assert(TC_IMAGE_PROBE and #TC_IMAGE_PROBE.images == 5)
local expected = { 'control.bin', 'rgba.png', 'palette.png', 'rgb.png', 'photo.jpg' }
for i, name in ipairs(expected) do
  assert(TC_IMAGE_PROBE.images[i].props.src == 'test/' .. name)
end
assert(TC_IMAGE_PROBE.scaled.props.zoom == 512)
assert(TC_IMAGE_PROBE.faded.props.opa == 128)
TC_IMAGE_PROBE.button:fire(lvgl.EVENT.CLICKED)
assert(TC_IMAGE_PROBE.first.flags[lvgl.FLAG.HIDDEN] and not TC_IMAGE_PROBE.second.flags[lvgl.FLAG.HIDDEN])
lvgl.tick(2)
assert(TC_IMAGE_PROBE.moving.props.x == 34)
TC_IMAGE_PROBE.button:fire(lvgl.EVENT.CLICKED)
assert(not TC_IMAGE_PROBE.first.flags[lvgl.FLAG.HIDDEN] and TC_IMAGE_PROBE.second.flags[lvgl.FLAG.HIDDEN])
print('graphics probe structure and page switching OK (mock does not decode images)')
