-- Smoke test: the probe face loads and survives page switching and timer ticks under the mock.
-- Run from repo root: lua5.4 tests/probe_smoke.lua
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
os.execute('mkdir -p tmp/probe_smoke')
SCRIPT_PATH = 'tmp/probe_smoke/'
local lvgl = require('lvgl')
dofile('probe/app/main.lua')
assert(TC_PROBE, 'probe did not export its test hooks')
for i = 1, 6 do TC_PROBE.show((i % 3) + 1) lvgl.tick(40) end
TC_PROBE.pad:fire(lvgl.EVENT.CLICKED)
TC_PROBE.pad:fire(lvgl.EVENT.LONG_PRESSED)
assert(not TC_PROBE.results.cb_error, TC_PROBE.results.cb_error)
pageOnPause() pageOnResume() ScreenStateChangedCB('ON', 'OFF', 0) ScreenStateChangedCB('OFF', 'ON', 0)
local unknown = {}
for k in pairs(lvgl.unknown) do unknown[#unknown + 1] = k end
print('probe smoke OK; save=' .. TC_PROBE.results.save .. '; unmocked methods: ' .. table.concat(unknown, ','))
assert(TC_PROBE.frame() > 0, 'gfx timer never ran')
