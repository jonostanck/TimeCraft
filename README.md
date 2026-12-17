# TimeCraft

Watchface game (work in progress; it grew from v0.6.24) for Xiaomi Smart Band 10 (212×520). The game, layouts, Polish and English text, and Jersey 10 and Jersey 20 fonts are retained. Scene and game graphics use neutral placeholders.

The game's rules, numbers and build order are in `docs/GAME_RULES.md` (ADR 0009).

## Build and preview

- `app/build.sh classic` builds the PNG watchface `dist/TimeCraft_PNG_Compact_0.6.24.face` and its `.bin` copy, and runs the Lua checks. It also creates renders and `tmp/app_build_classic/simulator.html`.
- `sim/open.sh` builds and opens the browser simulator.
- `cargo test` runs the host tooling tests.

Requirements are Lua 5.4, Rust/Cargo, ImageMagick, Python 3, Pango and the fonts registered by the existing build tools. The simulator approximates the watch; on-band evidence for earlier builds and the current build's pending checks are in `docs/solutions/band10-graphics-handoff.md`.

`app/placeholders/assets.lua` lists the original packaged asset dimensions. `tools/placeholders.py` creates temporary replacements in the build directory. Font atlases are generated from `art/font/ttf/`. To add artwork, put a PNG named after the asset in `art/new/` (for example `art/new/cabin_d.png`); the build uses it instead of the placeholder and checks its dimensions. Preserve the sprite-strip structure required by the Lua UI. `worlds.lua`, `swing.lua`, and the hero band tables retain layout and animation metadata, not artwork.

The version number identifies the functional base; this is a development variant, not a release of the original project. The default LVGL build uses the original watchface ID and may replace it on a device; the PNG Compact build has a separate ID.

The build stores identical encoded images once while retaining separate logical asset names. Replacing a single image in `art/new/` keeps it independent on the next build. The optional LVGL build uses an uncompressed full-color preview: the owner reported that the previously used compressed preview did not display during installation. A smaller experimental preview remains available with `TC_PREVIEW=compressed` but is not confirmed on the owner's installation path.

The default PNG build uses losslessly optimized PNG placeholders and the 106×260 raw preview accepted by the owner's installer. Its ID is separate and it shares the earlier PNG-test saves. See `docs/operator/png-compact-test.md` for the device checklist.

Identical cells in placeholder icon, crack, character, pet and tool strips are also stored once. The build compares every pixel before compacting; strips with different cells (including new artwork) remain intact automatically.

The separate graphics capability probe is built with `experiments/graphics_probe/build.sh`; its on-band checklist is `docs/operator/graphics-probe-0.1.md`. It does not modify the game or its clock.

The PNG build chooses lossless indexed PNGs only where they are smaller and their decoded RGBA pixels match exactly. For separate experimental installer-preview variants A/B/C, run `experiments/preview_probe/build.sh`; see `docs/operator/preview-comparison-0.1.md`. The owner reported black thumbnails for all three variants in the installer; their full device behavior was not verified.
