# Phone test 0.1 (our own app, direct Bluetooth)

`dist/TimeCraft_Phone_Test_0.1.apk`, built by `experiments/phone_probe/build.sh`. It asks the band
questions only: no key is made or changed, nothing is written to the band.

1. Force-stop Mi Fitness and Notify on the phone (the band serves one app at a time).
2. Install the APK, open it, allow Bluetooth, press "1. Połącz i sprawdź". Expected: `session: OK`.
3. "2. Zapytaj o parowanie": only after step 2 has passed and the band's "connect new phone" screen
   is understood (does it erase data?). Reads `verify_mode`: 2 = pairing without a Xiaomi account.
   If the band shows a question, decline it.

Checked so far: unit tests of the frames (vectors of `tools/bt_vectors.py`), and that the app starts
and searches on an Android 16 emulator.

## Result (2026-12-17, owner's phone with Android 16, band on fw 3.2.8)

Step 2 **passed at the first try**: the band is bonded with the phone (type 3, dual), "SPP service"
connects, and the band answers the session start: version 3.0.65, frame size 32768, window 3,
send timeout 16000 ms. So our sender must keep at most 3 frames in flight (not the 32 we offer) and
frames of at most 32768 B. 

Step 3: the band closed the link without an answer, as an already bound Redmi Watch 5 does. Harmless,
but `verify_mode` stays unknown until an unbound band is asked.
