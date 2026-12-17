# TimeCraft — direct PNG comparison

Build: `TC_ASSETS=png TC_BUILD=tmp/app_build_png app/build.sh classic`.
Install: `dist/TimeCraft_PNG_Test_0.6.24.face`. This experimental build uses ID `726310992` and the distinct save files `/data/timecraft_png_test_a.sav` and `/data/timecraft_png_test_b.sav`; it does not intentionally read the normal TimeCraft saves. Whether a particular installer keeps both watchfaces is device/installer-dependent. The package preview uses the raw, full-color encoding displayed for the separate Image Test; not yet confirmed for this particular build.

## Check

- During import, is a preview visible? Is it the expected placeholder watchface?
- On the watchface, are the four large clock digits, date, step count, buttons and frames readable? Are any characters missing, cut up or flickering?
- Tap GRAJ, visit the menu, mine, bag, workshop and hero screens. Check that icons, text, controls and scrolling/page changes render and respond. Dig a few blocks and return to the watchface. These test saves are separate.
- Observe animation and interactions for a few minutes. Note delays, flickering, distorted/missing sprites, reboots or returns to the default face. Try sleep and wake once.
- Report what happened for the preview, clock text, GRAJ/menu, mine, workshop, animation, wake and stability. A photograph is useful if a visual issue occurs.

This test establishes observed behavior on the owner's firmware only. It is not a controlled FPS, memory or battery benchmark, and successful small PNG probes do not guarantee that larger atlases or many clipped glyphs work.

## Local comparison

Built from the same placeholders with the same raw preview: direct PNG package 648,468 bytes, LVGL package 702,144 bytes. PNG files total 76,286 bytes versus 129,965 bytes for LVGL image files. The savings are specific to these placeholder and font images; real art and on-device performance may differ. The browser simulator draws PNG source previews and cannot establish the firmware's decoder, clipping behavior, cache or RAM usage.

## Owner's initial report

The owner reports that the direct-PNG face looks the same and its animations seem equally smooth. This is a subjective functional observation, not an FPS, memory or battery measurement. The owner did not separately report the installation preview, gameplay, wake or extended stability in that message.
