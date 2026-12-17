# TimeCraft tabula rasa — graphics and preview handoff

## Current state after owner-requested rollback

The owner requested an immediate return to the lightweight v0.6.24 placeholder-only project. The v0.6.25–0.6.26 artwork and scene changes described below are historical and are not the current design. The supplied source artwork and the removed working files were moved to `tmp/rollback_0.6.26/`, which is ignored and disposable; do not use them in builds without a new request. Preserve the fonts and existing PNG and preview findings.

## v0.7.0: plains watchface from the owner's transparent sheet

The owner supplied `art/source/plains/sheet.png`, a transparent 1536×1024 sheet in which one art pixel is about 10 source pixels, and the target preview `art/reference/plains-preview.png`. `art/build_plains.sh` cuts each element by its own alpha component and downscales it with area averaging: about 4 screen px per art pixel, no stretching and no recolouring. Codex's v0.6.25 used non-integer nearest-neighbour resizing with stretching, which tore the pixel grid. Do not do that again. `degrid` also fails on this sheet, because its module size is not uniform.

Compression is `target/release/tc quant` (libimagequant, quality 70–88, no dithering): palette PNG with alpha, RMSE under 1 %, checked at ×3 zoom. The build's lossless pass keeps it indexed.

`app/lua/app/ui/watchface.lua` was rewritten (~230 lines) for this one scene only. It has no worlds, house, lanterns, fireflies, sparkles or separate night copies. At night each scene picture fades in its own shade (`<name>_sh`, the night colour #081030 at 60 % in its shape), and the sky fades to a dark night gradient. Nothing is blended over the sky, because on the 16-bit band any blend breaks its dither (see `docs/research/band10-platform.md`). The watchface boy uses his own `face_band_*` strips (`art/sprites/hero/face_bands.lua`), and the game keeps its `wf_*` figure. Checklist: `docs/operator/v0.7.0-watchface.md`. Not yet verified on the band.

Sky banding (owner, v0.7.0 on the band): a box-band gradient that was smooth in the simulator showed steps on the band. The likely cause is a 16-bit (RGB565) screen or framebuffer, though this is unverified. The sky is now an 8×420 strip ordered-dithered to RGB565 levels (`tools/sky_strip.py`, about 1.5 KB) and repeated across the screen. The owner saw less banding but still bands at night. Cause: the veil is blended over the sky and every blend is rounded back to 16 bits, which merged a dither laid out for the strip's own (lightened) colours back into bands (simulated: dither survived in 173 of 420 rows). The night strip is now dithered in the colours that show after the veil (406 of 420 rows). Superseded: no veil over the sky (shades per picture).

Parallax: only sideways, with a deadzone (`tilt_dead`) against sensor wobble (owner: layers jittered and moved 1 px vertically).

## Scope and owner decisions

- Since 2026-12-17 this work is the main `/workspace/Apps/TimeCraft` project (formerly the separate tabula rasa copy of v0.6.24).
- The owner likes v0.6.24's functionality and wants a clean placeholder-only base, while keeping the Jersey 10, Jersey 20 and Geist Pixel fonts and game behavior.
- The owner explicitly said to **leave the clock digits alone**. Do not remove their separate generated atlas or change the clock design without a new instruction.
- Work towards very small `.face` packages, but preserve compatibility and functionality. PNG with transparency is welcome; avoid assuming the smallest file is also best for RAM or speed.

## Device evidence, reported by the owner

Device: Xiaomi Smart Band 10, fw 3.2.8 per the project records. Tests were performed through the owner's installation path; the installer name has not been confirmed in this conversation.

- Standalone Image Test 0.1: photographs show direct **PNG RGBA**, **indexed PNG with palette alpha**, **PNG RGB** and **JPEG RGB** displayed from Lua. The two transparent PNG samples visually matched the LVGL BIN reference, including transparent and half-transparent bands. Image opacity visibly changed. A PNG enlarged x2 was visible but shifted relative to its background; exact pivot behavior remains unknown. The owner reported that the square animation moved. These are small, specific test images, not proof for every PNG variant or size.
- The earlier 279 KB LVGL-image placeholder face installed, displayed placeholders and responded to taps. Its **indexed RLE compressed preview was missing** in the installer. Full gameplay and long-term stability were not established by that report.
- The initial direct-PNG full-face build was reported to look the same and animate equally smoothly. This was an initial subjective observation, not an FPS, memory, battery, gameplay or long-duration benchmark. Its installation preview was not separately confirmed.
- Preview test A (uncompressed indexed palette), B (BGRA RLE), and C (indexed RLE): owner reported black thumbnails and `Nie można pobrać podglądu` in all three. No install or gameplay result was reported for these variants. Do not generalize this to every installer or every possible encoding.
- Preview test D: **106×260 raw BGRA**, displayed and stretched by the installer; the owner judged its quality acceptable. Test E: 53×130 raw BGRA also displayed and stretched, but the owner considered it too ugly. Prefer D's dimensions and format on this installation path. Detailed gameplay and stability for D/E were not separately reported.
- Smooth animation does not prove which operations use hardware acceleration. Memory use, PNG decode/cache performance, wake behavior, long-term stability, GPU routing, advanced blending and rotation remain unverified on this firmware. See `docs/research/graphics-options.md` and `docs/research/band10-platform.md` for evidence and sources.

## Earlier compact PNG build and device checks

- Build: `TC_ASSETS=png TC_BUILD=tmp/app_build_png_compact app/build.sh classic`.
- Output: `dist/TimeCraft_PNG_Compact_0.6.24.face`, 280,260 bytes at last build. This combines direct, losslessly optimized PNG assets with the D-style 106×260 raw preview. Face ID `726310998`; save files `/data/timecraft_png_test_a.sav` and `/data/timecraft_png_test_b.sav` are shared with the earlier PNG test and separate from normal `timecraft_a.sav` / `timecraft_b.sav`.
- **This exact combination was built and checked locally but the owner has not yet reported a test on the band.** The appropriate checklist is `docs/operator/png-compact-test.md`. Simulator behavior is not hardware verification.
- `dist/` and `tmp/` are ignored build output: paths may be absent in a fresh checkout. Rebuild when needed. Do not publish this development variant to the original project's simulator site.
- `TC_ASSETS=bin` produces the LVGL variant with a full-size raw preview; `TC_ASSETS=png TC_PREVIEW=raw` produces the larger PNG comparison. `TC_PREVIEW=compressed` is experimental and did not display in the owner's prior A/B/C tests.

## How the graphics pipeline works

- New artwork goes into `art/new/<asset>.png`; the build checks original dimensions in `app/placeholders/assets.lua`. Preserve the sprite-strip structure. Existing source font files live under `art/font/ttf/`.
- `tools/placeholders.py` creates temporary stand-ins; placeholder assets are still encoded bitmap files, not original artwork. The current separate clock digits are white glyphs generated from Jersey 20, not the old stone/wood illustrations.
- `tools/compact_placeholder_strips.py` collapses identical cells only after comparing their RGBA pixels; different future artwork is left intact. `tools/deduplicate_assets.py` shares byte-identical assets while retaining separate logical names.
- For direct PNG, `tools/optimize_png_lossless.py` chooses indexed PNG only if smaller and verifies decoded RGBA byte-for-byte, including alpha. Images with more than 256 distinct RGBA colors remain true-color. This lossless pass is not equivalent to TinyPNG's optional lossy palette quantization.
- `tools/resize_raw_preview.py` reduces the known raw BGRA preview to 106×260 without changing game resources. `tc inspect` supports smaller raw previews. The original source-preview pixels are not losslessly preserved when resized.
- Full builds use `lua5.4`, not the system `lua` 5.5. Run `cargo test` and the selected `app/build.sh` mode; consult local `AGENTS.md` for project rules.

## Historical: owner-provided plains artwork — v0.6.25 (rolled back)

The owner provided `art/reference/watchface-preview.png` and an already transparent `art/source/watchface-sheet.png`. A previous assumption that the source lacked transparency was wrong. The implementation uses cropped and resized pixels from the owner's actual PNG, retaining alpha; generated reinterpretations are not used. Regenerate the watchface layers with `art/build_watchface_sprites.sh`.

The plains now use a sampled blue gradient, separate mountain and tree layers with wrist-tilt parallax, three drifting clouds, the moving sun, heart, supplied boy and dog, and a continuous grass/soil layer. Clock digit artwork remains unchanged, with the layout arranged on one line to follow the provided preview. GRAJ and the game's existing status data remain available. No night moon or house was supplied, so those slots are transparent. The boy and dog source each contains only one pose; watchface equipment/animation strip cells temporarily repeat it, while the existing hop/breathing motion and game state remain. Watchface figure geometry is separate from the original mining-figure geometry, so the existing digging sprite alignment is preserved. Other worlds and game-specific graphics still have placeholders.

In v0.6.26 the dark translucent backing behind GRAJ was removed because it covered the grass and visibly darkened it. The ground sprite itself is an alpha-preserving, nearest-neighbor crop and resize of the original sheet; a pixel comparison of the regenerated result matched the working ground image. Compositing semi-transparent source pixels over the sky can still change their displayed appearance. The owner has not yet verified this correction on the band.

Build with `app/build.sh classic` (PNG is now the default) or `TC_ASSETS=png TC_BUILD=tmp/app_build_watchface app/build.sh classic`. Last output `dist/TimeCraft_PNG_Compact_0.6.25.face` was 416,548 bytes before any further changes; the earlier v0.6.24 file remains separate. It uses ID `726310998` and the existing PNG-test save files, so installing it may replace that earlier experimental face and reuse its progress. The new artwork build has **not** been verified on the owner's band; see `docs/operator/v0.6.25-watchface.md`.
