# Phone test 0.2 (login with an existing key, pairing question with the account number)

`dist/TimeCraft_Phone_Test_0.2.apk` (updates 0.1). It makes no key, installs and deletes nothing; the
typed number and key are neither saved nor logged.

Before each part force-stop Mi Fitness and Notify.

**B. Login (no reset, nothing to confirm on the band).** Type the band's 32-character key (Notify keeps
it after its Xiaomi login; where it shows it: not verified), press B. Expected: battery, faces, apps;
then open "TC Backup Test" on the band: `WYMIANA DANYCH DZIAŁA`.

**A. Pairing question.** Open the band's "connect new phone" screen (if it exists), type the numeric
Xiaomi account id, press A. Expected: `verify_mode 2` (local, no server) or `1` (server).
Decline everything the band asks, above all a reset.

Checked: unit tests against `tools/bt_vectors.py`; starts on an Android 16 emulator. Not tried on a band.

## Result (2026-12-17, owner)

A, without the account number (hash of a made-up id): first try, every way of connecting was refused
(the band busy); second try: the band answered `ERROR 9 USER_CHANGED` instead of closing the link as in
0.1. So it compares the account: with the owner's real account number it may go on to `verify_mode`.
B: no key (Notify does not show it), waits for the Xiaomi login.
The band's own "add a new phone" screen says the band must be reset first. So pairing a used band
anew means a reset; the way without one is the key from the Xiaomi cloud.
