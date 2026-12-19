# Phone test 0.5 — experimental installer

`dist/TimeCraft_Phone_Test_0.5.apk` is a debug-signed test, not a Play Store release.
It targets an already-owned, Bluetooth-bonded Band 10. The app can try to fetch a
key after signing in on Xiaomi's page, or accept an existing 32-hex-character key.
The cloud flow, login, and installs have not yet been verified on the owner's band.

1. Keep the existing band binding and save. Stop Mi Fitness, Notify, and other apps
   that might hold the band's Bluetooth connection. Do not unbind or reset the band.
2. Install the APK and grant Bluetooth permission. To try cloud login, enter the Xiaomi
   account region (`de` is the current default), tap **Pobierz klucz z konta Xiaomi**,
   sign in on the Xiaomi page, complete any verification and tap **Kontynuuj**.
   The key should fill the masked field. This route is experimental; failure does not
   mean the account or band is invalid. The app does not intentionally log the key.
   The test requests deletion of WebView cookies and site storage when the login screen
   closes, but a killed process may leave site data behind; do not treat this test build
   as having production-grade credential storage.
3. If a valid key is available by another route, enter it in the masked field instead.
   Never paste keys, account tokens, screenshots showing them, or login cookies in chat.
4. Choose **C. Wgraj tarczę .face** or **D. Wgraj aplikację .rpk**, then select the
   file. Keep the app in the foreground until it finishes. Installation changes the
   band; use test packages and preserve existing save data. An existing face with the
   same ID is refused rather than silently replaced.
5. Report the non-secret status messages, whether the band shows the intended item,
   and its behavior. The installer waits for acknowledgements and checks the item list;
   timeout or lack of a result can still leave an installation on the band, so check
   before retrying. Do not share messages containing account or device secrets.

The app's 8 MiB file limit, one-packet transfer window, foreground-only operation,
region handling, interruption recovery, initial local pairing, backup and restore are
prototype constraints. No compatibility or data-preservation claim is established by
the unit tests. Do not ship this build as an official or commercial installer.
