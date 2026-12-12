# Useful links

## Proven Band 10 projects
- https://github.com/sahilsingh2402/RedBand-GB — Game Boy emulator as a Lua watchface on Band 10; firmware findings, packer, test harness, "References and credits".
- https://github.com/sahilsingh2402/RedBand-GB/blob/main/RedBandLuaWatchface/build_face.py — minimal `.face` packer for Lua faces (with/without AOD).
- https://github.com/utsabfdahal/band10-toolkit — TS toolkit + browser studio for static/AOD Band 10 faces; format and Notify install docs (no Lua/touch).
- https://github.com/Sucharek233/MB10-SensorTest — Band 10 Lua face reading `/dev/uorb` sensors, tiny games.
- https://github.com/m0tral/MiWatchLuaWatchfaces — Lua face samples: dataman, accelerometer, touch, timers, mock simulator.
- https://github.com/AIR-pixel/miband11-watchface-maker — MIT `.face` maker for 212×520 (DeviceType 466); AOD records, data-source IDs, size budget.
- https://mateusznowak.dev/articles/designing-watchfaces-xiaomi-band-10/ — practical Band 10 face design + Notify install notes.

## Runtime and graphics
- https://github.com/XuNeo/luavgl — the Lua↔LVGL binding used by the firmware (has an SDL simulator).
- https://docs.lvgl.io · https://github.com/lvgl/lvgl · https://lvgl.io/tools/imageconverter — LVGL docs, image formats, converter.
- https://www.lua.org/manual/5.4/ — Lua 5.4 (device runs 5.4.0).
- https://github.com/apache/nuttx — RTOS under Xiaomi Vela.

## Tools and editors
- https://github.com/m0tral/EasyFace — Windows face editor/compiler (closed).
- https://github.com/ooflet/Mi-Create · https://ooflet.github.io/docs/quickstart/intro/ — GPL face editor; data-source IDs.
- https://github.com/m0tral/UnpackMiColorFace · https://github.com/kindyear/UnpackMiColorFace — face unpackers (.NET 8 port runs on Linux).
- https://github.com/GZ-920/MI-Band-WatchFace — Vela Lua dev template with hot reload.
- https://github.com/m0tral/MiWatchEmulator — Windows Xiaomi watch emulator.
- https://github.com/AstralSightStudios/Mirage — QEMU Vela emulator manager (Band 10 profile; needs a firmware image).

## Installing
- https://www.apkmirror.com/apk/onezerobit/notify-for-xiaomi-mi-band-8-10 — Notify for Xiaomi (handles `.face`).
- https://github.com/AstralSightStudios/AstroBox-NG · https://github.com/AstralSightStudios/AstroBoxCli — Rust/Tauri installer for Vela wearables (Linux) + CLI.
- https://github.com/AstralSightStudios/AstroBox-Repo — community index (device IDs `xmb10`/`xmb10nfc`).
- https://gadgetbridge.org/gadgets/wearables/xiaomi/ · https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/ · https://gadgetbridge.org/internals/features/installer/ — Gadgetbridge support, auth key, installer.
- https://github.com/PiotrMachowski/Xiaomi-cloud-tokens-extractor — extract the BLE auth key from a Xiaomi account.
- https://www.mi.com/global/support/faq/details/KA-579104 — official Band 10 FAQ.

## JS quickapps (not chosen; reference)
- https://iot.mi.com/vela/quickapp/en/features/system/sensor.html · https://iot.mi.com/vela/quickapp/en/tools/ — Vela JS APIs and tools.
- https://codeberg.org/Freeyourgadget/Gadgetbridge/pulls/5864 — Gadgetbridge RPK install.

## Native / risky (not for this project)
- https://github.com/AstralSightStudios/Canopus — exploit-based native modules with a Rust no_std SDK.
- https://github.com/atc1441/MiBand10-BES2700iMP-BEST1503-Hacking — custom firmware (replaces stock, UART).
