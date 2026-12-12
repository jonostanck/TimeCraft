# Browser simulator dead since v0.4: `pcall(io.open, ...)` without `io`

Symptom (owner, 2026-12-12): the web simulator showed no text and GRAJ/menu did not react.
Cause: Fengari has no `io` library. `pcall(io.open, path)` evaluates `io.open` *before* pcall runs,
so the game's save loading raised "attempt to index a nil value (global 'io')" during boot and the
face never finished building. The band has `io`, so the device was fine.
Fix: look the function up inside the protected call: `pcall(function() return io.open(p) end)`.
Guard: `tests/sim_smoke.lua` runs the bundle with `io = nil` through `sim/web/driver.lua` (the web
page's own driver) and taps GRAJ and a menu tile; `app/build.sh` runs it on every build.
