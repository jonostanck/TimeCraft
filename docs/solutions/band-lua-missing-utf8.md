# Band Lua has no `utf8` library

**Symptom (v0.1.0 on the band, fw 3.2.8):** the face drew partly, then showed a traceback
`attempt to index a nil value (global 'utf8')` from `pixeltext.width`.

**Cause:** the firmware's Lua 5.4 is built without the `utf8` standard library. The desktop `lua5.4`
has it, so the mock smoke test passed.

**Fix:** iterate characters with `s:gmatch('[%z\1-\127\194-\244][\128-\191]*')`
(`app/lua/app/ui/pixeltext.lua`). The smoke and render tests now set `utf8 = nil` before loading the
face, so a regression fails on the desktop.

**Rule:** use only standard-library modules that the probe verified (`string`, `math`, `table`, `os.date`,
`io`). Remove any other global in the tests until the band confirms it.
