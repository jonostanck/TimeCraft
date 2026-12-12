# Project instructions — TimeCraft

- Purpose and first result: `README.md`. Design source of truth: `docs/TimeCraft_Claude_Handoff/HANDOFF.md` → `docs/GAME_DESIGN.md`, `content/catalog.json`, `docs/ART_BIBLE.md`; owner decisions in `docs/adr/` override the handoff.
- Platform facts: `docs/research/band10-platform.md`. Never invent device APIs; anything not yet confirmed on the owner's band (fw 3.2.8) is marked unverified.
- Runtime: Lua 5.4.0 inside the watchface (`app/lua/main.lua`). Rust is host-only (tools, simulator). Test Lua with `lua5.4` — the system `lua` is 5.5.
- Domain logic is pure Lua with no LVGL; all device access goes through `app/lua/platform.lua`.
- English for code, IDs, paths, docs; player text only in locale files (PL, EN).
- Always separate "works in simulator" from "verified on the band" in reports.
- Working files go in `tmp/` (git-ignored). Learnings from solved problems go in `docs/solutions/`.
- Each release ends with a `.face` build, a manual on-band checklist in `docs/operator/`, and its browser simulator added to the simulator site: `python3 -I sim/web/site.py tmp/app_build_classic`, then publish `tmp/sim_site/index.html` and the new `sims/v<ver>.html` (patch, keeps older versions) to artifact `fbef4f26-54b7-442e-a853-8c619ad87e9b` ("TimeCraft — symulatory"). Older sims are never removed.

## Commands
- `cargo test` — host tool tests (image encoder, packer).
- `probe/build.sh` — builds `dist/TimeCraft_Probe_<ver>.face|.bin` (runs the Lua smoke test under `lua5.4`).
- `target/release/tc inspect <file>` — list a package (also reads EasyFace-built faces) or decode an LVGL image (`--png out.png`).
- `app/build.sh [classic]` — builds `dist/TimeCraft_<ver>.face|.bin`: sprites, bundle, Lua tests, desktop renders `tmp/app_build_classic/render_{day,night,hub}.png` and the simulator. Layout: `app/lua/app/content/layout_classic.lua`.
- `sim/open.sh` — builds and opens the browser simulator `tmp/app_build_classic/simulator.html` (Fengari runs the bundled face on the mock LVGL; live animation, mouse taps, time/steps/battery sliders). Approximate: it does not show the band screen's smearing of 1-px detail.
- `art/build_sprites.sh` (or `app/build.sh classic --sprites`) — re-slices raw AI sheets in `art/source/` into `art/sprites/`, applies pixel fixes from `art/patches/` (`tc patch`).
- `python3 -I tools/pixdump.py <png>` — print a sprite as a letter grid for pixel-level review.
- `python3 -I tools/cutsheet.py <sheet> <out> <scale> <names>` — cut an AI sheet into native-resolution sprites; `python3 -I tools/ttf2sprites.py <ttf> <grid_pt> <scale> <name> <out>` — glyph bitmaps at the font's grid, scaled by an integer factor (labels); `tools/ttf2atlas.py` — atlas at a given size (PLAY).
- `lua5.4 tests/probe_smoke.lua` — probe smoke test with the mock in `sim/mock/`.
- `lua5.4 tests/sim_smoke.lua <bundle>` — the face under browser-simulator conditions (no `io`), via `sim/web/driver.lua`; run by `app/build.sh`.
- `python3 -I tools/check_sources.py` — every catalog item has a source (rules: `docs/design/resource-sources.md`); writes the per-item table.
- Package file names: assets may sort anywhere; the entry sentinel must point at `lua/main.lua` (packer enforces it).
