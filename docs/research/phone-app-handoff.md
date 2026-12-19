# Parent phone app: conclusions and plan (handoff, 2026-12-17)

Read with: `phone-backup-routes.md`, `band10-bt-protocol.md`, `xiaomi-cloud-key.md`,
`docs/operator/phone-test-0.1.md`, `phone-test-0.2.md`. Code: `experiments/phone_probe/` (Kotlin, `build.sh`,
unit tests, APK in `dist/TimeCraft_Phone_Test_<ver>.apk`), `experiments/backup_probe/` (band side), `tools/bt_vectors.py`.

New lead: OneZeroBit publishes a Notify-specific Android interconnect library and example; see
`notify-integration.md`. This may simplify a companion-app prototype but requires Notify and does not
establish automatic face installation. It is not yet verified on the owner's band.

Independent alternative: the MIT-licensed OpenMemeBand project reports on-band-tested login,
face/RPK installation and quick-app messaging, and documents non-root key import from Mi Fitness logs.
See `openmemeband.md`; its fresh-band binding is unverified, and the log import is an optional test or
migration path, not a replacement for the standalone onboarding requirement.

New research: `band10-onboarding-alternatives.md` compares other implementations, including a Kotlin
WebView Xiaomi login and device-discovery example. Their combined no-log-export path has not yet been
tested end-to-end or on the owner's band; review the source's licensing and token-handling concerns.

## Owner's rules
- The parent bought a band and needs nothing else. No choice of mode: the app finds out whether the band is new,
  or already paired with Mi Fitness, and does the rest with the fewest steps.
- Must do: install the face, back up and restore the save, reset a forgotten PIN. Own app, direct Bluetooth, no Mi Fitness.
- Digit progress code stays as a fallback. QR and a factory/service command were rejected.
- Resetting a used band is unwanted. Always separate "works in the simulator" from "verified on the band".

## Verified on the owner's band (fw 3.2.8)
- Our debug-signed quick app installs through Notify; it reads and writes its own folder
  `/data/quickapp/files/com.timecraft.backupprobe/`. The face reads and writes there too, in both directions.
  So a backup can travel as a plain file in that shared folder.
- The quick app also read the real save through a relative path; undocumented, keep only as a fallback.
- The face reads files of its own package (a restore face can carry the save).
- Our own Android app connects to the bonded band over Bluetooth Classic (SPP service UUID), first try, with
  Mi Fitness and Notify stopped. The band answers the session start: version 3.0.65, frame size 32768,
  window 3, send timeout 16000 ms. Use the band's numbers.
- Pairing question sent to the already owned band: 0.1 the link closed; 0.2 `ERROR 9 USER_CHANGED`
  (it compares the account). The band's own "add new phone" screen demands a reset first.
- The quick app's phone link is closed only because no phone app answers; the protocol notes say the phone
  must answer the band's request with "phone app CONNECTED" (message 20/7). Not yet tried.

## Not verified
- Login with an existing 16-byte key (code written, unit-tested against the vectors; never run on a band;
  Notify does not show its key, so there was nothing to type).
- The order of the two signatures (the sources disagree; the probe tries both).
- Local pairing without any account on a band with no owner (needs a new or reset band).
- Message exchange with the quick app; watchface install (MASS type 16); quick app install (type 64).
- The route that fetches the key from the Xiaomi cloud: researched in `xiaomi-cloud-key.md`; the model
  that did this session's work was stopped by a safeguard when starting to implement it, so the work
  continues in another model. `CloudRequest` now implements encrypted request parameters and response
  decryption against local vectors; `CloudDevices` selects a unique matching address with a valid key.
  `CloudSession` parses example JSON login responses and restricts redirect hosts; it does not yet read
  credentials delivered in response headers or cookies. These pieces are not wired into the probe. No
  login, network request, or key retrieval has been implemented or tested against Xiaomi. Needs the
  owner's and a legal review before shipping.
- Upload chunks are prepared by `MassUpload` for types 16 and 64, but are not sent yet. Until the
  sender streams files, the prototype caps input at 8 MiB to limit memory use. `CloudHttp` is likewise
  unwired and has connect/read timeouts, but no deadline covering the whole operation.

## Plan
1. Run test 0.2 B once a key exists (from the cloud route or a pairing), then check battery, face list,
   app list and the quick app exchange (`Band.talk`).
2. Build the Xiaomi login: parent types the password only on Xiaomi's own page (WebView), app keeps tokens,
   fetches the key, never stores the password. Handle failures calmly (2-step check, region, rate limits).
3. Use the band's session values (window 3, frame 32768). One write queue, ack every data frame, resync after a bad checksum,
   foreground service while transferring.
4. Watchface install through the upload service, with our own version code; then the quick app install.
5. Backup: the face writes the save to the shared folder, then the quick app reads it and sends it to the
   phone over interconnect in acknowledged chunks. Restore follows the reverse path: the quick app writes
   received chunks to the shared folder for the face. The shared folder is verified on the band, but
   interconnect delivery and the complete transfer are not. No arbitrary phone-side file fetch or MASS
   upload to that folder is established; see `phone-backup-routes.md` §§5, 5a. Design the payload integrity
   check and its key management before relying on HMAC; the link itself has no integrity.
6. PIN reset in the app; progress digit code as a fallback.
7. Used band without a way in: explain, offer the reset only as a clearly marked last step.
8. A new band: local pairing, to be proven on a band without an owner.
9. Parent-facing screens in PL and EN, minimal steps; Play Store or APK from our own server.
