# TimeCraft — installer preview comparison

These three watchfaces use the same direct-PNG game build and the same 256-color preview picture. Only the watchface ID, title and preview encoding differ. They use the existing PNG-test save files (`timecraft_png_test_a.sav`, `timecraft_png_test_b.sav`) so the three variants share that test progress, not the normal TimeCraft saves. Independent IDs do not guarantee that a given installer preserves all prior faces.

Build all variants: `experiments/preview_probe/build.sh`.

| Variant | File | Test |
| --- | --- | --- |
| A | `dist/TimeCraft_Preview_A.face` | 8-bit palette preview without RLE |
| B | `dist/TimeCraft_Preview_B.face` | 32-bit color preview with RLE |
| C | `dist/TimeCraft_Preview_C.face` | 8-bit palette preview with RLE |

For each file, use the same installation path that showed the `IMAGE TEST` preview and the same firmware/app. Before installing, check whether a picture of the placeholder face appears and whether it looks recognizable. If the installer allows, try the install and check that the clock, text, menu and a brief animation still appear. Record A/B/C separately (preview visible or missing, install success/failure, visible glitches). If a preview is missing or the install is refused, note that result and proceed to the next variant.

These are experimental preview encodings. Previous LVGL-based TimeCraft with indexed-RLE preview showed no preview for the owner, while the separate Image Test's uncompressed 32-bit preview did appear. This comparison checks the same encoding families using the direct-PNG game; it cannot establish compatibility across every app or firmware.

## Owner's result

The owner reported `Nie można pobrać podglądu` and a black thumbnail for all three variants A, B and C in their installation path. No successful installation or running-game result for these three variants was reported. This establishes that these preview encodings did not work for this installer/device path, not that every possible compressed format is unsupported.
