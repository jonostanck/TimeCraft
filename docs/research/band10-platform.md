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
- Unverified: whether the `os.time()` wall clock stays correct after a reboot before the phone syncs. GameGate never shortens a break when the clock goes backwards.

