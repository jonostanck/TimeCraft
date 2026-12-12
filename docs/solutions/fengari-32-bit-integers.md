# Browser simulator: Fengari integers are 32-bit

**Symptom:** the web simulator showed "[string "main.lua"]:N: number (local 'h') has no integer
representation", and taps did nothing after it.

**Cause:** Fengari (Lua 5.3 in JS) uses 32-bit integers. A decimal literal above 2^31−1 (for example
the FNV offset 2166136261) becomes a float there, so bitwise operators on it fail. Products that
overflow 32 bits break the same way. Lua 5.4 on the band has 64-bit integers, so desktop tests
missed it.

**Fix:**
- Hash and RNG code works on 16-bit halves or on hex literals masked to 32 bits (`save.checksum`,
  `mine.rand`).
- `tests/int32_lint.lua` fails the build on decimal literals above 2^31−1 in the bundle.

**Rule:** domain code that does bit arithmetic must stay inside 32 bits.
