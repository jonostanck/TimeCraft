# TimeCraft phone UI preview 0.9

The debug APK starts an offline Android companion UI in Polish or English. It presents the intended installation, update, backup, parent settings and purchase flows. The file picker accepts a local name ending in `.face` or `.rpk`; it does not inspect the file or send it anywhere. Connecting, installing, updating, backups, settings synchronization and purchase verification are not implemented in this UI and are disabled. The access screen does not assert that a license exists.

The legacy diagnostic activity is retained but has no launcher entry in this preview. Its Xiaomi login entry now records an attempt before opening the login page and applies a 24-hour local cooldown; cancelling also consumes that cooldown. This is a conservative local safeguard, not a Xiaomi account policy. App data removal or reinstall can clear it, and changing the device clock affects it. Do not use the Xiaomi account during the requested testing pause.

The prototype uses the existing TimeCraft wordmark, symbol and watch artwork, and Jersey 20 under the included OFL license. The APK is debug-signed; it is not a Play release or an iOS application. A real release still needs device verification, working data preservation and billing/access verification.
