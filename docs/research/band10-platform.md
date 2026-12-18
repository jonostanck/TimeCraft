# Xiaomi Smart Band 10 — platform research (2026-12-11)

Legend: **[V]** verified in a source (repo code/docs), **[I]** inference, **[C]** sources conflict.
Nothing here has been tested on our own band yet.

## Verdict
- **Runtime: Lua 5.4.0 inside a watchface** (`app/lua/main.lua`), luavgl bindings over LVGL (v8 on fw 3.1.28, v9 symbols on 3.1.33 [C]). Proven by RedBand-GB (Game Boy emulator with touch, timers, saves on a stock Band 10). [V]
- **The game lives inside the watchface**: PLAY hides the clock panel and shows the game panel on the same 212×520 screen. A watchface cannot reliably launch a JS quickapp. [V/I]
- **Rust does not run on the band** in any supported way (no native SDK, no exposed WASM; only firmware replacement or the exploit-based Canopus framework). Rust is used **on the host**: asset pipeline, `.face` packer, validator, desktop simulator (Lua 5.4 via `mlua` + mock luavgl/dataman). [V/I]
- **Install: Notify for Xiaomi** (auth key fetched via Xiaomi login, Mi Fitness stays the main app). Linux-native alternative to evaluate: AstroBox + `astrobox-cli`. No watchface signing needed. [V]

## Runtime API (from community sources)
- Widgets: `lvgl.Object/Label/Image/Timer/Anim/Font`; **no canvas** — pixels only via image sources. [V]
- Touch: `obj:onevent(lvgl.EVENT.CLICKED|PRESSED|RELEASED|LONG_PRESSED…)`; single touch; `lvgl.indev.get_act():get_point()/get_gesture_dir()` (Redmi Watch 4 sample, unconfirmed on Band 10). [V]
- Data: `require('dataman')`, `dm.subscribe('timeHourHigh'|'healthStepCount'|…)`, values ×256. Battery name to confirm. `os.time/os.date/os.clock` work. [V]
- Lifecycle: `pageOnPause`, `pageOnResume`, `ScreenStateChangedCB(pre, now, reason)`. [V]
- Files: `io.open` on `/data` (YAFFS, persistent); `/tmp` is RAM. RedBand writes atomically (.tmp → verify → rename) plus a `.bak`. [V]
- Accelerometer on Band 10: read `/dev/uorb/sensor_accel…` with `string.unpack('<f')` from a timer (MB10-SensorTest). Some sensors can freeze or reboot the band. [V]
- Images: LVGL binary (`0x19` header, I8 palette is typical) or Xiaomi `.rle`. ~90% of stock images are I8; the VG-Lite GPU expands palettes. Avoid box shadows. [V]
- Performance: draw ~2 ms/frame, 10–30 fps achievable; keep the UI thread <80% busy (watchdog reset). Avoid per-frame string garbage; wrap callbacks in `pcall`. [V]

## Limits
- Package ≈3.5 MB practical budget; ≤10 faces installed; many transparent images can fail install; remove the old version before reinstall; unique face ID. [V, empirical]
- AOD cannot run Lua (static image + data-bound digits only). [V]
- Edge swipes: keep controls ≥20 px from side edges. [V]
- Firmware drift (3.1.28 / 3.1.33 / 3.2.x). The very first device test must check touch dispatch + file save on **our** firmware. [C]

## Package format (EasyFace Gen2, per RedBand `build_face.py`)
Magic `5A A5 34 12`, 272-byte header, ASCII ID @0x28, title @0x68, 16-byte entries per file, **sentinel entry pointing to `lua/main.lua`** (otherwise black screen), `main.lua` sorted last, preview = raw BGRA 212×520 at the end. `.fprj` with a single `Shape="34"` widget, DeviceType 466. We write a clean-room packer in Rust from this description.

## Simulation
RedBand `tests/mock_lvgl_band.lua` (headless luavgl mock) is the template. Host: `lua5.4` is installed (system `lua` is 5.5 — do not use it for tests). The simulator proves logic and layout, **not** hardware compatibility.

See [LINKS.md](../LINKS.md) for sources.

## Verified on the owner's band — fw 3.2.8, probe 0.0.1 (2026-12-11, photos)
| Check | Result |
|---|---|
| Install via Notify, Lua face boots | ✅ face path `…/face/market/726310001/lua/` (SCRIPT_PATH) |
| Lua / resolution | ✅ `Lua 5.4`, `lvgl.HOR_RES/VER_RES` = 212×520 |
| dataman time/date/weekday | ✅ matches `os.date` |
| battery `systemStatusBattery` | ✅ 98 |
| heart rate / kcal | ✅ hr 94, kcal 1 |
| steps `healthStepCount` | ⚠ 0 at 16:07 — must re-check after walking |
| free memory (`/proc/meminfo`) | ✅ ~6.1 MB free |
| write to `/data/` (atomic tmp+rename) | ✅ first launch; persistence across relaunch not yet seen |
| modules dataman/topic/vibrator/screen/navigator | ✅ all present |
| lvgl Anim, ImageLabel, indev, fs, Font, Timer | ✅ present; **Canvas absent** |
| I4 / I8 / RLE-compressed images | ✅ all render |
| image `zoom=768` + `antialias=false` | ✅ crisp ×3 (store sprites native, scale on device) |
| palette-alpha glow + opacity flicker | ✅ |
| parallax layers (3 images moved by timer) | ✅ at **14.7 fps** (66 ms timer) |
| sprite animation by clip container + moving strip | ✅ |
| sprite animation by image `offset_x` | ❌ shows a sliver — do not use |
| NEXT button CLICKED | ✅ |
| touch: CLICKED / PRESSED / LONG_PRESSED on an object | ✅ (taps 6, holds 1) |
| `lvgl.indev.get_act():get_point()` | ❌ fails — no raw coordinates |
| Lua `utf8` library | ❌ absent (`attempt to index a nil value (global 'utf8')`, 2026-12-11) — iterate UTF-8 with string patterns |
| 1-px detail (x1 pixel font) | ❌ unreadable on the AMOLED; x2 (2x2 px per texel) is sharp |
| swipe on a face | ❌ consumed by the system (switches band screens); gesture dir 0 → **game input = taps and buttons only** |
| fonts | ✅ MiSans-Regular 14/20 and MiSans-Demibold 26 with Polish; ❌ MiSans-Bold lacks Polish glyphs |
| screen shape | ⚠ pill-shaped: text at y≈22 is clipped near the corners; keep content in x 12..200, y 55..465 unless centred |

- Changing `bg_opa` of an existing box at runtime (day/night cross-fade of the sky bands, v0.3.2): **unverified**. Fallback if ignored: the box is hidden at night level 0 (HIDDEN flag is verified), so the sky switches at the start of dusk instead of fading.
- v0.3.3 on the band (2026-12-11): the face reset every few tens of seconds and one image (the badge) was not drawn. Suspected cause, **unverified**: day and night sets of large RLE images were visible at once (cross-fade), so the image cache overflowed, images were re-decoded every frame, and the UI thread overran the watchdog. Fix in v0.3.4: big art swaps at mid-dusk, per-frame calls skip unchanged values, the error log is bounded.
- v0.3.3–0.3.5 on the band: the widened emerald badge (`badge.bin`, RLE I8, 100x33) was not drawn, while the stretched plaque (RLE, 200x39) was. Cause **unknown**: an image cache keyed by path, or RLE. v0.3.6 ships it as `badge_e.bin` without RLE, to tell which.
- v0.3.7 wrist tilt: reads `/dev/uorb/sensor_accel0` (file read, as MB10-SensorTest, which reports that its `topic.subscribe` variant freezes bands) every 2nd frame. The newest 24-byte record (uint64 timestamp + float x, y, z, temp) gives x. **Unverified**: the record size, the axis sign, and whether reads block. Errors disable it; it is closed on pause.
- 2026-12-12, owner's band (fw 3.2.8), v0.3.10: wrist tilt from `/dev/uorb/sensor_accel0` (file read every 2nd frame, x from the newest 24-byte record) **verified**: it works, with no freeze or reset. v0.3.11 also reads y (2nd float). The y axis is still unverified.

## Game saves (v0.4.0, 2026-12-12)
- The game writes `/data/timecraft_a.sav` and `/data/timecraft_b.sav` alternately, each through tmp, read-back and rename (the probe-verified pattern).
- **Verified on the band (2026-12-12, owner, v0.4.0):** the save in `/data/` survives a restart. The mine works on the band.
- **Verified on the band (2026-12-17, owner, v0.7.0):** the save in `/data/` survives **uninstalling and reinstalling the face** (the bag's items were still there).
- **Verified on the band (2026-12-17, owner, v0.7.0 KONTO line):** `TZ +0100, UTC+1, PLIKI TAK`: `os.date('%z')` and the local/UTC difference both give the zone, and the face can open its own package files with `io.open`.
- **Verified on the band (2026-12-17, owner, backup probe 0.1):** a plain text file shipped in the face package is read whole (`restore.txt`); the face can write `/data/log/tc_mark.txt` and `/tmp/tc_mark.txt`; `lvgl.fs.open_dir` lists `/data/log` (`tmp.log`, `log72.gz`..`log84.gz`: the system log's archives). `/data/quickapp/files` could not be opened and nothing could be written there; the quick app was **not installed yet**, so tests 2 and 3 are still open.
- **Verified on the band (2026-12-17, owner):** Notify for Xiaomi installs our own `.rpk` quick app, and that app can read the face's save (`internal://files/../../../<name>.sav`). Details: `phone-backup-routes.md`.
- **Band restart on waking (2026-12-18, owner, v0.7.0, Never world, ~10:00 after a night):** Mi logo, then HyperOS, then the face again: a full band restart, not a Lua error. A desktop night run shows no leak (objects and Lua memory flat). Changes, unverified on the band: the tilt sensor opens ~0.7 s after waking (3 s first: the parallax missed the first tilt), not during the full redraw; only the shown world's layout is kept (−~207 KB Lua).
- **Band restart switching forest → lush (2026-12-18, owner, after a long time on the ocean world).** A memory
  test build (free memory and largest free block on screen, logged at switches) showed nothing usable on the band
  and was dropped. Desktop estimate of the decoded pictures shown (day / dusk): lush 3.0 / 5.9 MB, mine 2.5 / 4.9,
  never 4.2 / 6.8 → 3.7 / 5.8 and endless 4.9 / 9.0 → 2.7 / 4.6 after `tools/trim_layers.py` (scene layers cut to
  their ink, never_front in two pieces), against ~6.1 MB free. Suspected, **unverified**: memory, maybe
  fragmentation after long uptime. Lush and mine need lighter art (fewer or smaller full-screen layers) if it recurs.
- **Band restarts in the Academy (2026-12-18, owner, v0.7.0: WAGONIK, RACHUNKI, entering MONETY after the parent's
  quiet-hours screen).** Lua errors are caught (`P.errors`), so a reset is the system's. A desktop run of the same
  path shows no object or Lua-memory growth. Suspected, **unverified**: decoded-picture memory. Changes: the
  Academy's pictures in small strips (lexicon ten a strip, the clock hands an hour a strip: no strip over ~100 KB
  decoded), the Academy built lazily, and the world's scene deleted while the game's screens cover the face
  (`face:unload`, rebuilt by `set_look` on the way back).
- **Other Band 10 projects (read 2026-12-18).** RedBand-GB (a Game Boy emulator face) reports from firmware 3.1.33:
  LVGL 9.1 decodes images into **its own 6 MB image-cache heap** (LRU, keyed by source), separate from the system
  heap; the face's Lua has no limit of its own and shares the user heap (`Umem` in `/proc/meminfo`, readable); a
  hardware watchdog restarts the band if the system stops responding; they keep the UI thread under 80 % busy and
  keep 4 MB free; precompiled Lua **5.4.0** bytecode (`luaL_loadfilex` mode "bt") loads ~10x faster with ~20 % less
  memory; a black box line every 10 s in `/data` says after a crash whether it was memory or the CPU.
  luavgl issues #90-#93 (fixed upstream 2026-10, the band's copy unknown): a `Timer` with `repeat_count`, an `Anim`
  without `exec_cb` and `get_parent()` on a screen crash the process; TimeCraft uses none of them.
  TimeCraft adopts all of it (2026-12-18): the black box `timecraft_box.txt` in `/data` (where; W free KB, N largest
  block, L Lua KB; C our callbacks' share of the time, M the longest in ms), its last lines on the face for 20 s
  after a start; under 2 MB free the Lua heap is collected; the package's `main.lua` is Lua 5.4.0 bytecode
  (`tools/lua540.sh`, `luac -s`; **verified on the band 2026-12-18, owner, fw 3.2.8**: the face loads it, "works
  much better", no restart so far); the build
  fails on the crashing luavgl calls; pictures in small strips.
- **Black box after a restart (2026-12-18, owner, bytecode build):** `WORDS 1 W732 N367 L1919 C6 M190`, so it
  was memory, not the CPU: 0.7 MB free (largest block 0.37 MB), the Lua heap 1.9 MB. The code alone is ~0.84 MB
  of Lua heap (all of it loaded at the start). Every section's screen was built at the start and kept (2046
  objects in the Academy's WORDS). The mine, the backpack, the workshop, the hero and the worlds are now built when
  opened and deleted back in the menu: 1242 objects there (desktop count).
- **Next restart (2026-12-18, owner):** `LETTERS 1 W1263 N612 L1673 C5`: 1.2 MB free, yet it restarted 4 s after
  the level opened. Measured on the desktop (Lua 5.4.0, the bytecode): with Lua's default collector (pause 200 %)
  opening a level grew the heap by up to 2.25 MB of garbage (the lexicon, the round's drafts) before a cycle ran;
  with `collectgarbage('incremental', 110, 400)` at the start of main.lua it grows by 0.6 MB. A full collection
  also runs after each round is made. The 500 lexicon words compute their plural forms when asked.
- Unverified: whether the `os.time()` wall clock stays correct after a reboot before the phone syncs. GameGate never shortens a break when the clock goes backwards.


## Graphics probe 0.1 — owner Band 10 (photos and owner report)

Direct PNG RGBA, indexed PNG with palette alpha, PNG RGB and JPEG RGB displayed in the small probe samples. Full and partial transparency visually matched the LVGL BIN reference. Image opacity was visibly reduced; PNG x2 displayed with a position shift. Page navigation worked and the owner reported that the square animation moved. Scope and unresolved limitations: `docs/research/graphics-options.md`.

## Owner's report — TimeCraft tabula rasa 279 KB

The owner reports that the compressed-preview build installed and displayed clickable placeholders, but the preview was absent in the installer. Further gameplay and stability are not established. The PNG-assets comparison build uses the known raw preview and a separate watchface ID and saves.

## Display colour depth (2026-12-13)
- Panel: Raydium RM690B0/C0 AMOLED over Quad-SPI. Source: atc1441/MiBand10-BES2700iMP-BEST1503-Hacking, README and `platform/main/rm690_init.h`.
- Every panel init table auto-extracted from the stock firmware (`vela_ap.bin`, `rm690c0_panel_init`) sets COLMOD `0x3A = 0x55`, so the panel receives 16-bit RGB565. Status: reverse-engineered, not measured on the owner's band.
- Unknown: the depth LVGL renders at in the stock Vela UI, and whether the display path dithers when it converts to RGB565. The owner reports smooth system icon gradients.
- Owner on-band A/B test, v0.7.0: an 8-bit gradient (left half of the sky) banded more than the same gradient dithered for RGB565 (right half). So the face renders at 16 bits with no dithering by the system; a face's own RGB565 dither is the right method. Some banding remained.
- Next step (`tools/sky_strip.py`), pending on the band: an 8x8 Bayer dither instead of 4x4; a smooth monotone curve through the stops, since straight segments kink at each stop and show Mach bands; strip levels that hold under both the LVGL 8 and the LVGL 9 RGB565 veil blend.
- Owner test of the 8x8 / smooth-curve sky: the sharp bands were gone, but the hue drifted along the gradient (violet, then teal, then navy). The likely cause was per-channel dither: R/B have 32 levels and G has 64, so pixels sat off the hue, and the AMOLED's uneven dark levels did not average them out. The strip now dithers between whole colours: the chain of RGB565 colours nearest the curve, two neighbours per pixel. Simulated after the veil, the per-pixel hue spread went from mean 2.1° / max 20° to 0.8° / 12.7°. Pending on the band.
- Owner test of the whole-colour dither: worse. Owner's idea, now built: no veil over the sky. The veil blend is rounded per channel, which broke every dither (bands, then hue drift). The night sky is a dark gradient drawn as shown, and each scene picture (mountain, tree, ground, boy, dog, heart) has its own night shade (`<name>_sh`, the night colour in its shape, 6 KB in all) that fades in over it and moves with it. The sky strip went back to per-channel Bayer 8x8 on a smooth curve. Pending on the band.
- Charging state: `systemStatusCharge` (0x4110) is in m0tral's Mi Band 8 Pro dataman source list (`MiWatchLuaWatchfaces/MiBand8Pro/dataman_dataSrc_list.txt`), next to `systemStatusBattery` (0x4108). The face subscribes to it (guarded) and treats any value > 0 as charging. On Band 10 fw 3.2.8 the source and its values are **unverified**.
