# TimeCraft — image and graphics test 0.1

This standalone test is separate from the TimeCraft game. Package ID: `726310991`; no game saves are read or written. Its raw package preview deliberately uses the known RedBand layout, to isolate the image decoding experiments from the compressed-preview experiment in the main face. The test itself and its format are not yet verified on the owner's Band 10 firmware 3.2.8.

## Install

Build with `experiments/graphics_probe/build.sh`, then transfer `dist/TimeCraft_Image_Test_0.1.face` using the usual watchface installer. The test has its own ID, but the installer/device's treatment of IDs and replacement has not been verified. No installation or external account is controlled by this build.

## Screen 1 — image decoders

The background behind each sample alternates white and dark blue. A passing first row (`BIN control`) shows background in the left quarter, opaque red in the second, half-transparent red over the background in the third, and opaque cyan in the fourth. It uses an uncompressed LVGL I8 image with palette alpha.

- `PNG RGBA`: must match the first row, including the transparent and half-transparent quarters.
- `PNG palette`: must also match the first row. It is an indexed PNG with a palette alpha (`tRNS`), including both fully transparent and half-transparent colors.
- `PNG RGB`: should show a solid red left half and cyan right half; transparency is not expected.
- `JPEG RGB`: should show the same arrangement as PNG RGB, with possible JPEG edge differences; transparency is not expected.

If a row is blank, distorted, or shows a solid color where the background should be visible, note exactly which row and what is visible. `ERR` means the image constructor reported an error; a blank image without `ERR` is still a failure. Photograph the screen if convenient. Tap `NEXT` for the second screen.

## Screen 2 — transforms and animation

- `PNG normal`: the transparent RGBA sample, as on screen 1.
- `PNG x2`: a 40×24 PNG displayed at twice its width and height with anti-aliasing off. Compare its four bands and dimensions with `PNG normal`; position can differ because the transform pivot is device-dependent.
- `PNG opa 50%`: the sample should be visibly more transparent than `PNG normal`, including its formerly solid red and cyan regions.
- `Animation`: a cyan square should move horizontally. Check whether it stays smooth and responsive for about a minute, whether the page button works, and whether the face remains stable after sleeping and waking the display.

Tap `NEXT` to return to screen 1. Record each row as pass/fail/uncertain and any lag, redraw artifacts, or reset. This is a functional test, not an FPS, memory, battery or GPU benchmark. Passing does not establish that all PNGs, blend modes or image sizes work.

## Report

Firmware: ___; installation: ___; BIN: ___; RGBA: ___; palette + alpha: ___; RGB: ___; JPEG: ___; zoom: ___; opacity: ___; movement: ___; wake: ___; artifacts/resets: ___.

## Owner's result

The owner supplied photographs of both pages and reported that the animation runs. In those photographs the BIN control, direct RGBA PNG, indexed PNG with palette transparency, RGB PNG and JPEG RGB appear; the first three visually match, including transparent and half-transparent bands. The opacity example visibly differs from normal. The enlarged PNG is visible but shifted relative to the background; exact pivot behavior needs a targeted test. Touch navigation worked at least from page 1 to page 2. Motion was reported by the owner; frame rate, wake behavior, extended stability, memory use, battery use and GPU acceleration were not established by the photographs. Tested device: owner's Band 10; fw 3.2.8 per project records.

The owner also reported that the watchface preview during installation showed white `IMAGE TEST` text on a black background. This confirms display of this probe's raw preview through the owner's installation path; it does not test the different compressed preview used by the main TimeCraft build.
