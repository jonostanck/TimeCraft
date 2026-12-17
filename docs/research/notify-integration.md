# Notify integration (2026-12-17)

OneZeroBit publishes an [integration guide](https://www.mibandnotify.com/xiaomi-mi-band/notify-xms-app-instructions.php)
and an Android example with a custom `xms-wearable-lib_1.4_release.aar`. The guide
says the library connects an Android companion and a Vela quick app through
Notify, and describes installing an RPK manually through Notify. The guide
does not establish an API for automated face installation or key extraction.

The example archive was downloaded to `tmp/notify-xms-wearable-sdk.zip`. Its
`MessageFragment.kt` calls `Wearable.getNodeApi`, `getMessageApi`,
`connectedNodes`, `sendMessage`, `addListener`, and `removeListener`. Its
manifest declares package visibility for `com.mc.xiaomi1` and
`com.mc.xiaomi1.huawei`. These are sample/API observations, not a successful
test on our band. The archive includes a binary AAR and example source; it is
not the source code of the Notify application. No library license was found in
the archive. The [Notify application terms](https://mibandnotify.com/terms.html)
describe personal, non-commercial use and restrict copying and commercial
exploitation without consent; whether and how the separate SDK may be
distributed with TimeCraft needs clarification from the rightsholder.

This route could avoid implementing Bluetooth authentication and interconnect
in our app while Notify is running. It adds a second required phone app and
does not yet prove automatic watchface or quick-app installation, backup,
restore, PIN reset, or Band 10 fw 3.2.8 compatibility. It changes the owner
requirement that the parent need only the band and our app. The owner confirmed
that the parent app must remain independent of Notify. The SDK may be evaluated
as an optional developer test path without resetting the band.
