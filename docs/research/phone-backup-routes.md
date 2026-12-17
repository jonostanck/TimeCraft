# Parent phone app: install the face and back up / restore the save (2026-12-17)

Question: can our own Android parent app install the TimeCraft face over Bluetooth **and** read the save
(`/data/timecraft_a.sav`, `/data/timecraft_b.sav`) from the band and write it back?

Legend: **[V]** verified in a primary source I read (official doc, source code), **[I]** inference,
**[?]** unknown. "Verified" here means verified in a source. None of this has been tested on our band (fw 3.2.8).
Background facts: [band10-platform.md](band10-platform.md).

## Verdict

1. **No published command pulls an arbitrary file *by path* from the band**, but the band *does* push
   files to the phone. AstroBox implements a band → phone "reverse MASS" file transfer: named file,
   multi-part, reassembled on the phone. It uses it for the **device-log export** (System
   `REPORT_DATA`=80, `ReportData.Type.DEVICE_LOG`=1). Health sync is a second band → phone path:
   activity files listed by ID and fetched with a CRC32. Neither path is known to carry a file of our
   choosing. Whether the face can get its save into the log export is the most promising
   "piggyback" test (§5a). [V code / ? contents]
2. **Working route: a small companion quick app (Vela JS) on the band.**
   - The Lua face can read and write anywhere in `/data`. Community code that runs on a Band 10 maps a
     quick app's private `internal://files/` to **`/data/quickapp/files/<package>/`**.
   - So the face copies its save into our quick app's folder. The quick app reads that file with
     `@system.file` and sends it to the phone with `@system.interconnect`. Restore runs the same path
     in reverse.
   - A shipping open-source project (MiBand DevBox, tested on a Band 10) uses this exact
     Lua ↔ quick app ↔ Android chain. [V source / unverified on our band]
3. **The phone side has two options, and both carry a real cost:**
   - **Official (Mi Fitness + Xiaomi Wear SDK):** no auth key needed and the cleanest legally. However:
     - the quick app's package name and signing certificate must match our Android app's;
     - publishing a quick app needs Xiaomi's cooperation (email contact, no self-service store);
     - the SDK has **no install API**, so our app cannot install the face this way. [V]
   - **Own BLE stack (as Notify, Gadgetbridge and AstroBox do):** can install the face, install the
     quick app and exchange interconnect messages (proven on a Band 10 by Gadgetbridge). However:
     - it needs the device **auth key**, which in practice comes from the parent's Xiaomi account;
     - the reference code is AGPL-3.0, so we must write our own code from the protocol facts. [V/I]
4. **Restore-only fallback with no quick app:** ship the save inside a "restore" `.face`. A face can read
   files in its own package with `io.open(SCRIPT_PATH .. name)`, because RedBand-GB reads its ROM banks
   this way on a stock Band 10. [V source, unverified on ours]
5. **Backup-only fallback with no Bluetooth reading:** the band shows a digit code and the parent types it
   into the app (the owner's earlier idea). [I]

**Recommendation:** an own-BLE parent app (clean-room) with a companion quick app as the transfer agent. The
detailed plan, risks and test order are in §9. Before any app code, run the on-band tests in §10. Most of
them can be done today with existing tools (AstroBox or Gadgetbridge, plus a quick app built with Xiaomi's
toolkit).

## 1. Xiaomi official: Vela quick apps, interconnect, Xiaomi Wear SDK

| Claim | Status | Source |
|---|---|---|
| `@system.interconnect` lets a quick app exchange data with "the paired mobile app" (`interconnect.instance()`, `send`, `onmessage`, `getReadyState`, `diagnosis` → 1001 "counterpart app not installed"). | [V] | [interconnect doc](https://iot.mi.com/vela/quickapp/en/features/network/interconnect.html) |
| The quick app's `manifest.json` `package` must equal the Android app's package name, and the quick app must be signed with the Android app's certificate (PEM extracted from the `.jks`). | [V] | same page; [FAQ](https://iot.mi.com/vela/quickapp/en/guide/other/faq.html) ("the certificate used when packaging the rpk must be consistent with the … mobile phone app") |
| No message size limit is documented. | [?] | — |
| Phone SDK: "小米穿戴第三方APP能力开放接口文档 v1.4" (Xiaomi Wear third-party app capability doc). APIs: `NodeApi` (connected nodes, status query/subscribe, `isWearAppInstalled`, `launchWearApp`), `AuthApi` (DEVICE_MANAGER, NOTIFY permissions), `MessageApi.sendMessage(nodeId, byte[])` + `addListener`, `NotifyApi.sendNotify`, `ServiceApi` (connection to the Xiaomi Wear / Mi Fitness app). **No API to install a watchface or quick app, and no file API.** | [V] | [SDK PDF v1.4](https://vela-docs.cnbj1.mi-fds.com/vela-docs/files/%E5%B0%8F%E7%B1%B3%E7%A9%BF%E6%88%B4%E7%AC%AC%E4%B8%89%E6%96%B9APP%E8%83%BD%E5%8A%9B%E5%BC%80%E6%94%BE%E6%8E%A5%E5%8F%A3%E6%96%87%E6%A1%A3_1.4.pdf) (read in full) |
| The SDK routes through Mi Fitness: v1.3 notes "兼容未来小米穿戴和小米健康合并项目" (compatible with the merged Xiaomi Wear / Mi Health app), and `ServiceApi` reports the connection "与小米穿戴App" (with the Xiaomi Wear app). The AAR is `xms-wearable-lib_1.4_release.aar` (package `com.xiaomi.xms.wearable`). | [V] | SDK PDF; [DevBox Android](https://github.com/Sucharek233/MiBand-DevBox-Android) `app/libs` |
| Access for independent developers: "Vela third-party development needs: contact changjian@xiaomi.com". Mi Fitness third-party access is "provided through business group docking". Publishing: "contact zhangyuanpu@xiaomi.com for collaborative release". **There is no self-service store for quick apps.** | [V] | [FAQ](https://iot.mi.com/vela/quickapp/en/guide/other/faq.html), [Release](https://iot.mi.com/vela/quickapp/en/guide/publish/) |
| The docs do not list the Smart Band 10 as a quick app target. Band 10 does run third-party quick apps (DevBox, Gadgetbridge PR #7204). | [V] (community) | see §2, §3 |
| Quick app storage: `internal://files` (permanent, app-private: "the same internal URI will point to different files for different apps"), `internal://cache`, `internal://mass`, `internal://tmp` (read-only), `/…` = read-only package resources. `@system.file` has `readText`, `writeText`, `readArrayBuffer`, `writeArrayBuffer`, `list`, `copy`, `move`, `delete`, `mkdir`. **Arbitrary absolute paths such as `/data/timecraft_a.sav` are not documented.** | [V] / [?] for absolute paths | [project structure](https://iot.mi.com/vela/quickapp/en/guide/framework/project-structure.html), [file API](https://iot.mi.com/vela/quickapp/en/features/data/file.html) |
| **Physical path on Band 10:** `internal://files` = `/data/quickapp/files/<package>/` (the emulator uses `/data/files/<package>/`). `internal://mass` = `/data/quickapp/mass`. The `@system.storage` database is `/data/quickapp/system/usr.db`. | [V] in third-party code that its author runs on "my band 10"; unverified on ours | [DevBox Watchface `paths.lua`](https://github.com/Sucharek233/MiBand-DevBox-Watchface/blob/main/app/lua/constants/paths.lua) |
| Can a Lua face use interconnect itself? No messaging module is known for Lua; our probe found only `dataman/topic/vibrator/screen/navigator`. DevBox bridges Lua to the quick app through files (`mailbox.json`). | [I] (no Lua API found) | DevBox docs; band10-platform.md |
| Can a quick app be bundled with a face? No combined package format is known. They are installed separately (protobuf upload type 16 = watchface, 64 = rpk). | [I] | Gadgetbridge `XiaomiDataUploadService` |

## 2. AstroBox (AstralSightStudios)

| Claim | Status | Source |
|---|---|---|
| AstroBox-NG is a Rust/Tauri toolbox for Vela wearables. It installs quick apps, watchfaces and firmware, and runs on Windows, macOS, Linux, Android and iOS. | [V] | [AstroBox-NG README](https://github.com/AstralSightStudios/AstroBox-NG) |
| **License: AGPL-3.0 plus an extra attribution term.** The README also says "Tauri App（闭源）": the app shell is closed source, and some modules are private (`abtools init --private`). Reusing it in a closed commercial app would trigger AGPL obligations (source of the whole app to every user, including network users). | [V] license text / [I] consequence | README, module repos (all AGPL-3.0) |
| The protocol definitions are published: `AstroBox-NG-Module-Pb/protos/xiaomi/*.proto` (WearPacket types: 4 watch face, 13 factory, 20 third-party app, 22 mass, 23 interconnection). | [V] | [Module-Pb](https://github.com/AstralSightStudios/AstroBox-NG-Module-Pb) |
| Plugin system (WASI/WIT, `.abp`). The host interfaces include `interconnect.send-qaic-message(addr, pkg, data)`, `register-interconnect-recv(addr, pkg)`, `thirdpartyapp.launch-qa / get-thirdparty-app-list`, `watchface.get-watchface-list / set-current-watchface`, `queue.add-resource-to-queue(quickapp/watchface/firmware, path)`, and `dialog.save-file-*` / `pick-file` (phone or PC storage). **No interface reads or writes files on the band.** | [V] | [AstroBox-Plugin-WIT](https://github.com/AstralSightStudios/AstroBox-Plugin-WIT) `deps/astrobox-psys-host.wit` |
| A plugin **could** do our backup today: it talks to our quick app over interconnect (receive → save via `save-file-*`; restore → `pick-file` → `send-qaic-message`). Example of the pattern: FetchBridge (HTTP over interconnect, with chunking, ACK window and CRC). | [I] (pattern [V]) | [InterconnectFetch](https://github.com/AstralSightStudios/AstroBox-NG-Plugin-MiWear-InterconnectFetch) `PROTOCOL.md` |
| `astrobox-cli` (MIT, npm) drives a running AstroBox through its Local API: install a local resource, manage queues, and manage watchfaces and quick apps. It does not transfer files from the band. | [V] | [AstroBoxCli](https://github.com/AstralSightStudios/AstroBoxCli) |
| Band 10 device IDs `xmb10` / `xmb10nfc` are in AstroBox-Repo (already in LINKS.md). Band 10 support itself was not re-checked in code. | [V] index / [?] | [AstroBox-Repo](https://github.com/AstralSightStudios/AstroBox-Repo) |
| "Canopus" (exploit-based native modules) and "Corona" (resource packs written to `/data/canopus/m.corona/…`) can write band files, but they depend on an exploit. Not acceptable for a kids' commercial product. | [V] code / [I] judgement | `AstroBox-NG-Module-Core/src/device/canopus.rs`, `crpack.rs` |

## 3. Gadgetbridge (Xiaomi protobuf)

| Claim | Status | Source |
|---|---|---|
| The Mi Band 10 and 10 Pro are listed, with the note "support for most of these devices is still experimental". Features include "Flashing (watchface, firmware, rpk)" and "Watchface and app management". | [V] | [xiaomi-protobuf page](https://gadgetbridge.org/basics/topics/xiaomi-protobuf/) |
| Upload (phone → band) types: `TYPE_WATCHFACE=16`, `TYPE_FIRMWARE=32`, `TYPE_RPK=64`, `TYPE_NOTIFICATION_ICON=50` (command type 22). **There is no reverse transfer of arbitrary files.** The only band → phone data is activity/health files fetched by ID (`XiaomiActivityFileFetcher`). | [V] | [`XiaomiDataUploadService.java`](https://codeberg.org/Freeyourgadget/Gadgetbridge/src/branch/master/app/src/main/java/nodomain/freeyourgadget/gadgetbridge/service/devices/xiaomi/services/XiaomiDataUploadService.java) |
| RPK messaging (command type 20): 4 launch, 6 launched / status request, 7 session end / status, 8 message phone → app, 9 message app → phone. PR #7204 was **merged on 2026-11-02**. It was tested "on a Xiaomi Smart Band 10: messages reached a third-party band app … through the Intent API" (`…command.SEND_WATCH_APP_MESSAGE`, extras `device`, `appId`, `payload`; off by default). The app → phone direction (subtype 9) was requested in #7218 and was not handled at the time. | [V] | [PR #7204](https://codeberg.org/Freeyourgadget/Gadgetbridge/pulls/7204), [#7218](https://codeberg.org/Freeyourgadget/Gadgetbridge/issues/7218), `XiaomiRpkService.java` |
| So **the band delivers interconnect messages to a non-Mi-Fitness phone app**. The certificate match is checked by Mi Fitness, not by the band. | [V] that it works on Band 10 / [I] where the check is | same |
| The auth key is needed and comes from the Xiaomi cloud: Gadgetbridge points to "Xiaomi Cloud Tokens Extractor" (a login to the Xiaomi account) or to Mi Fitness logs. Unpairing in the vendor app or a hard reset invalidates the key. | [V] | [server pairing](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/) |
| License: AGPL-3.0. | [V] | [LICENSE](https://codeberg.org/Freeyourgadget/Gadgetbridge/src/branch/master/LICENSE) |

## 4. Notify for Xiaomi

| Claim | Status | Source |
|---|---|---|
| A commercial app (Onezerobit) for Band 8–11. It installs `.face` packages, and we use it today with Mi Fitness kept as the main app. | [V] | [APKMirror](https://www.apkmirror.com/apk/onezerobit/notify-for-xiaomi-mi-band-8-10), band10-platform.md |
| It integrates with Tasker (button actions, custom weather in the sister app). **No documented public intent API for files, watchface install or quick-app messaging.** | [V] Tasker / [?] any file API | APKMirror listing; no developer docs found |
| Whether Notify installs `.rpk` quick apps on Band 10. | [?] | — |

## 5. The Xiaomi BLE protocol's file service

| Claim | Status | Source |
|---|---|---|
| `Mass` (type 22) is a generic phone → band bulk channel (`PrepareRequest{data_type, data_id, data_length}`, then slices). It is used for uploads only. | [V] | `wear_mass.proto`, Gadgetbridge upload service |
| `Factory.DUMP_FILE` (type 13, `FileInfo{name, is_append, data}`) exists in the proto. Its direction, whether it needs factory mode, and whether retail firmware honours it are all unknown. It is not a basis for a product. | [V] exists / [?] behaviour | `wear_factory.proto` |
| Media file list / request (`wear_media.proto` 14–19) covers music/media files only. | [V] | `wear_media.proto` |
| No "watchface data" or "app data" sync message exists in the published protos. | [V] (absent in AstroBox protos) | Module-Pb |

## 5a. Band → phone data paths that exist (piggyback candidates)

| Path | How it works | Can our face put the save into it? | Source |
|---|---|---|---|
| **Reverse MASS (band pushes a named file)** | The phone registers a receiver (`MassSystem::begin_reverse_mass_receive_multi`). The band sends L2 packets parsed by `ReverseMassPacket` {`file_name`, `total_part`, `cur_part`, `header`, parts}, which the phone reassembles and saves. [V] | Only if a trigger makes the band push a file we control. Known trigger: the device-log export below. [?] | AstroBox `src/device/xiaomi/components/mass.rs`, `src/device/xiaomi/packet/mass.rs`, `src/rpc/transfer.rs` (`reverse_receive`) |
| **Device-log export** | The phone sends WearPacket System id 80 `REPORT_DATA` with `ReportData{type: DEVICE_LOG}`. The band answers `REPORT_DATA_RESULT` (81, status SUCCESS / NO_DATA / URL_DIRECT / BUSY / FAIL), then pushes the log over reverse MASS. Other types: `STATISTICS`=2, `DUMP_LOG`=3. [V] | **Unknown.** It depends on whether the bundle includes a directory the face can write to (e.g. a `/data/log/…` file), or Lua `print`/error output. That needs an on-band test: export, unpack, search for a marker string the face wrote. [?] | AstroBox `components/report.rs`, `rpc/transfer.rs::device_log_export`; `wear_system.proto` `ReportData` |
| **Health / activity sync** | Fitness (type 8): `GET_TODAY_FITNESS_IDS`=1 and `GET_HISTORY_FITNESS_IDS`=2 list 7-byte file IDs (timestamp, tz, type/subtype/detail, version). `REQUEST_FITNESS_ID(S)` fetches a file; `CONFIRM_FITNESS_ID`=5 acks it, after which the band may delete it. Data ends with a CRC32. [V] | Not realistic: we would have to forge firmware-owned activity files in an unknown store, Mi Fitness would ingest them as health data, and the ack may delete them. Last resort only. [I] | Gadgetbridge `XiaomiHealthService.java` (CMD 1/2/3/5), `XiaomiActivityFileId.java`, `XiaomiActivityFileFetcher.java` (CRC32); `wear_fitness.proto` |
| **Quick app interconnect** (type 20, subtype 9 app → phone) | JSON / bytes from our quick app to the phone. [V] | **Yes**, via the quick app's folder (§1, §9). This is the clean route. | Gadgetbridge `XiaomiRpkService.java`, AstroBox WIT `interconnect` |
| `Factory.DUMP_FILE` (type 13, `FileInfo{name, is_append, data}`) | The data field suggests phone → band (write a named file, optionally appending). It may need factory mode (`SET_MODE`). [?] | Would be a generic **restore** (file push), but unverified and risky (factory mode). Do not use on a child's band without a disposable-band test. | `wear_factory.proto` |

Can a quick app read `/data/timecraft_*.sav` directly? The docs show only `internal://` URIs and
read-only package paths. DevBox, which has full control of both sides, still copies files with **Lua**
into `internal://files/chunk` before QuickJS reads them (`docs/lua/io.md` `getStream`). That strongly
suggests QuickJS cannot open arbitrary `/data` paths [I]. Test #4 settles it. Either way, our face can
write the copy straight into the quick app's folder.

## 6. Auth key and commercial implications (facts, not legal advice)

| Fact | Status | Source |
|---|---|---|
| Every non-Xiaomi phone app (Notify, Gadgetbridge, AstroBox) needs the per-pairing auth key. It is created when the band is paired in Mi Fitness and stored in the Xiaomi cloud. Users get it by logging into their Xiaomi account (extractor tool or in-app login) or from Mi Fitness logs. | [V] | Gadgetbridge pairing page |
| The key changes when the band is unpaired in Mi Fitness or hard-reset, so the parent app must handle re-fetching. | [V] | same |
| A commercial app that asks parents for Xiaomi credentials processes third-party account credentials, uses an undocumented protocol and is not authorised by Xiaomi. Notify does this and is sold commercially. Whether Xiaomi's account or developer terms permit it was **not checked**. Legal review is needed before launch. | [V] Notify exists / [?] ToS | — |
| The official route (Xiaomi Wear SDK) avoids the key entirely. However, it requires (a) the same certificate on the rpk and the Android app, (b) Xiaomi distributing the quick app, and (c) a separate installer for the face. | [V] | §1 |
| Running alongside Mi Fitness: Notify coexists with Mi Fitness as the main app (our setup). Whether two phone apps can hold the band connection at the same moment is unverified. | [V] / [?] | band10-platform.md |

## 7. Fallbacks

| Route | Works for | Status | Notes |
|---|---|---|---|
| **Face reads files from its own package** (`io.open(SCRIPT_PATH .. "x")`). | restore | [V] in RedBand-GB (it reads `gbankNN.dat` / the ROM from `asset_dir()` = `SCRIPT_PATH`) on a stock Band 10; [?] on fw 3.2.8 | [RedBand `main_template.lua`](https://github.com/sahilsingh2402/RedBand-GB/blob/main/tools/main_template.lua). The package path is read-only, but reading is enough. |
| **Restore `.face`:** the parent app builds a face package containing `restore.sav` plus a restore ID. On boot the face copies it into `/data` once, only if the ID is new, and records the ID. | restore | [I] | The save already survives a reinstall [V], so the import must be one-shot, or it would roll the child back on every boot. Each restore needs one package build plus an install (our packer is host-side; it would need a phone port). |
| **Progress code shown on the band**, typed into the parent app. | backup (and restore by entering the code on the band, which is painful) | [I] | Works with zero Bluetooth reading. Code length depends on the save size. |
| Notifications, weather or calendar sync as a carrier. | — | [I] no | These go phone → band only and the face cannot read them as files. |

## 8. Routes compared

| Route | Install face | Back up (band→phone) | Restore | Phone-side dependency | Main risks |
|---|---|---|---|---|---|
| A. Own BLE app + companion quick app | yes (type 16) | yes (rpk subtype 9 ← quick app ← `/data/quickapp/files/<pkg>/`) | yes (subtype 8 → quick app → file → face imports) | auth key via Xiaomi login | undocumented protocol, firmware drift, ToS, clean-room effort, Mi Fitness reconnect conflicts |
| B. Official SDK + Mi Fitness + quick app | **no** (still needs Notify or other) | yes | yes | Xiaomi partnership for rpk distribution, shared signing cert | Xiaomi may refuse; two installers for the parent |
| C. AstroBox + our plugin | yes (AstroBox) | yes (plugin + quick app) | yes | users install AstroBox | not our app or brand, AGPL plugin host, Chinese-first UI |
| D. Restore `.face` + digit code | yes (any installer) | digit code only | yes | none extra | clumsy backup; package build on phone |

## 9. Recommendation

Owner direction: our own parent app installs the face; installing is proven, since Notify does it. Distribution
is through Play or a sideloaded APK. Priorities, matched to the facts above:

1. **Plain data transfer band → phone:** our quick app ↔ interconnect (route A). This is the only path
   with a verified band → phone channel for our own bytes on Band 10.
2. **Piggyback (last resort):** the device-log export via reverse MASS (§5a, test 9). Health-sync
   forging is ruled out.
3. **Restore phone → band:** interconnect to the quick app, which writes the file into its folder,
   and the face imports it. The fallback is a restore `.face` carrying the save.

**Route A with D's restore package as a no-quick-app safety net.** Steps:

1. Build a minimal companion quick app (package e.g. `com.<us>.timecraft.sync`) whose only job is to
   read and write `internal://files/save.sav` and exchange it over interconnect, in chunks with a CRC.
2. In the face, after every successful save, also copy the save to
   `/data/quickapp/files/<pkg>/save.sav`. On resume, import `restore.sav` from there if its restore ID is new.
3. Parent Android app with a clean-room Xiaomi protobuf client:
   - auth with the key;
   - upload types 16 (face) and 64 (rpk);
   - rpk subtypes 4/6/7/8/9 for messaging.

   Study Gadgetbridge and AstroBox as references, but copy no AGPL code.

Effort [I]: the quick app and face hook take a few days. The protocol client is weeks of work: auth/encryption,
the upload state machine, and testing across firmware versions. Key acquisition UX and legal review are separate work.

Main risks: the protocol is undocumented and can change with firmware, the ToS position on the auth key is
unknown, and Xiaomi may block third-party rpk. Ask Xiaomi (changjian@xiaomi.com) in parallel whether an
official partnership (route B) is possible.

## 10. Minimal on-band test plan (in order; each is a go/no-go)

| # | Test | Tool | Pass |
|---|---|---|---|
| 1 | Install a trivial quick app on our Band 10 (fw 3.2.8). | AstroBox (or Gadgetbridge "rpk" flashing) | The app appears and opens |
| 2 | Quick app writes `internal://files/probe.txt`; a probe face then lists and reads `/data/quickapp/files/<pkg>/probe.txt` (and `/data/files/<pkg>/` as fallback). | probe face + quick app | The face reads the exact text |
| 3 | Reverse: the face writes `/data/quickapp/files/<pkg>/from_face.txt` (does the folder accept writes from the face? Lua has no `mkdir`); the quick app reads it via `readText`. | same | The quick app shows the text |
| 4 | Quick app tries `readText({uri:'/data/timecraft_a.sav'})` (absolute path; probably refused). | quick app | Records the result (if it works, step 2 is unneeded) |
| 5 | Interconnect round trip: phone sends ~4 KB in chunks, the quick app echoes it back. | AstroBox plugin or Gadgetbridge Intent API (phone → app) + quick app log | Byte-identical; note the max single-message size |
| 6 | Face reads a file from its own package: `io.open(SCRIPT_PATH .. 'restore.sav')`. | probe face with an extra file | Content matches |
| 7 | Survival: does `/data/quickapp/files/<pkg>/` survive a face reinstall and a quick app reinstall? | — | Note which uninstall wipes it |
| 8 | Coexistence: our BLE client (or Gadgetbridge) connects while Mi Fitness is installed; then Mi Fitness reconnects. | — | No unpair; the key is still valid |
| 9 | Piggyback probe: the face writes a marker (e.g. `TCMARK-1234`) to `print`, to `/data/log/tc.txt` (if `/data/log` exists) and to `/tmp/tc.txt`. Then request the device-log export (System 80 / DEVICE_LOG) and search the received archive for the marker. | AstroBox (`report.device_log_export` + `mass.reverse_receive`) | Marker found means a no-quick-app backup path exists (then check the size limits) |

Tests 1–6 settle feasibility before any parent-app code is written.

### Results so far (2026-12-17, owner's band, probe 0.1; tests 6 and 9 ran before the app was installed)

| # | Result |
|---|---|
| 1 | **Passed**: Notify for Xiaomi installed our debug-signed `.rpk`; the app opens on the band |
| 2 | **Passed**: the face read the quick app's `probe.txt` from `/data/quickapp/files/com.timecraft.backupprobe/` (the folder exists once the app has run; `/data/files/` does not exist) |
| 3 | **Passed**: the face wrote `from_face.txt` there and the quick app read it. So the save can go both ways through the shared folder, on documented app storage |
| 4 | **Passed by a relative path**: `internal://files/../../../timecraft_png_test_a.sav` returned the real save (`TCSAVE1 551 ...`, result 1281 characters). Absolute `/data/...` paths: ERR 202 "invalid file type". So `internal://files` is `/data/quickapp/files/<package>/`. Undocumented behaviour: a firmware update may close it; the shared folder (2, 3) is the preferred route. Writing that way: not tried |
| 5 | Open: link state 2, "connection closed", sending 4 KB fails with 1006 "not connected". Expected, there is no phone app of ours yet. `diagnosis` does not exist on this firmware |
| 6 | **Passed**: the face reads a file from its own package, so a restore `.face` carrying the save is feasible (the copy into the save is not built yet) |
| 9 | **Half passed**: the marker file was written into `/data/log`, beside the system's `logNN.gz`. Open: does the device-log export contain it? |

### Decision (2026-12-17, owner): direct Bluetooth, no Mi Fitness

The parent must need nothing but the band. Protocol: `band10-bt-protocol.md`. First app:
`experiments/phone_probe/`, checklist `docs/operator/phone-test-0.1.md`. Open question that decides the
route: does firmware 3.2.8 accept local pairing (`verify_mode` 2) or want Xiaomi's server (1)?

### Rule for the parent app (owner, 2026-12-17)

The parent must not care whether the band is new or already paired with Mi Fitness: the app finds out by
itself and does the rest with as few steps as possible. What the band allows:

| Band | What the app does | Parent's part |
|---|---|---|
| New or reset | local pairing (to be proven: `verify_mode` 2) | confirm on the band |
| Already paired | key from the Xiaomi cloud after a login, as Notify does; keeps Mi Fitness and all data | one Xiaomi login |
| Already paired, no login wanted | back up what can be read, reset, local pairing | confirm the reset |
| ~~Already paired, "connect new phone"~~ | ruled out: the band asks for a reset first (owner, 2026-12-17) | |

Results so far: own app connects and starts a session (0.1); a pairing question to a bound band closes the link.
