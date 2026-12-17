# Image and graphics options for Band 10

Scope: TimeCraft tabula rasa. Evidence about other devices or firmware is a lead, not proof on the owner's Band 10 fw 3.2.8.

- **LVGL I4/I8 and RLE:** previously rendered on the owner's band; some RLE paths had image/cache problems. Keep plain font and frequently clipped atlases unless verified. See `band10-platform.md` and ADR 0008.
- **Direct PNG and JPEG:** [AIR-pixel's maker](https://github.com/AIR-pixel/miband11-watchface-maker/blob/main/watchface-tool/watchface_tool/lua.py) packages and displays PNG/JPEG files from Lua for Band 11; this does not prove Band 10 fw 3.2.8 or palette alpha. Probe 0.1 checks RGB, RGBA and indexed-alpha PNG and JPEG on the owner's device. PNG source art can already be converted to LVGL images by the current build.
- **PNG decode cost:** [LVGL's LodePNG documentation](https://lvgl.io/docs/open/9.0/libs/lodepng.html) describes decoding a whole image and possible cache/RAM cost; exact firmware implementation and cost need measurement. A smaller package does not necessarily mean less working memory or faster animation.
- **2D accelerator:** [RedBand-GB](https://github.com/sahilsingh2402/RedBand-GB) reports VG-Lite and indexed-image acceleration for firmware 3.1.33. Specific operations, blend modes, performance and availability through Lua on 3.2.8 remain unverified. Smooth motion alone does not establish hardware acceleration.
- **Transforms, opacity, animation:** a previous owner probe verified zoom x3 without antialiasing and timer-driven movement for LVGL binary assets; PNG-specific zoom and image opacity are tested in probe 0.1. Other transforms, runtime blend modes, rotation and complex effects are unverified on this firmware.
- **Further measured work:** compare encoded size, visual quality, memory, responsiveness and cache behaviour for representative PNG versus I4/I8/RLE sprites and several simultaneous/animated assets. Test runtime rotation and blend operations only after identifying supported Lua calls from device-specific evidence; do not assume the desktop LVGL API is exported to Lua. Test compressed main-face preview independently from image rendering. Static AOD support and performance are separate experiments.

Evidence from the owner's device is recorded separately below; community sources alone do not prove behavior on the owner's firmware.

## Owner's Band 10 result — graphics probe 0.1

On the owner's Band 10, reported firmware 3.2.8, the owner installed and photographed both pages and reported that the square animation runs. Observed in the supplied photographs: BIN control, direct PNG RGBA, indexed PNG with palette alpha, PNG RGB and JPEG RGB are all displayed; the transparent and partially transparent test bands of both PNGs visually match the BIN control. The second page shows the opacity-reduced PNG and the x2 PNG. Page 2 was reached, confirming page navigation. The scaled image is shifted relative to the background, consistent with a transform pivot/position effect; this probe does not establish exact pivot semantics. The owner reported that the animated square moves; still photos cannot measure smoothness or frame rate.

Scope is the small, specific test images and operations only. Larger images, other PNG encodings or color profiles, runtime cost, battery, long-term stability, image caching, exact transform pivot, and GPU acceleration remain unverified. The separate probe used an uncompressed raw package preview, so this observation does not validate the compressed preview in the main TimeCraft face.

The owner additionally reported that the raw package preview appeared during installation as white `IMAGE TEST` text on a black background. This is evidence for the probe's raw preview, not for the main face's compressed preview.

## Owner's result — TimeCraft tabula rasa, compressed preview

The owner reports that the 279 KB main TimeCraft build installs, shows placeholders and responds to taps, but its compressed package preview does not show during installation. This establishes only the reported basic on-band behavior; it does not validate all gameplay, compressed preview formats or every optimization. Keep the known raw preview for the separate PNG-assets comparison build.

## Owner's initial direct-PNG face report

The owner reports that the full PNG-asset test face looks the same as the prior face and its animations seem equally smooth. This is an initial visual observation rather than a quantified performance or stability benchmark. The preview and individual game screens were not separately confirmed in that report.

## Owner's A/B/C preview comparison

The owner reported `Nie można pobrać podglądu` and a black thumbnail for all three PNG-game preview tests: A (uncompressed indexed palette), B (BGRA RLE), C (indexed RLE). The same installation path previously displayed the probe's raw 32-bit preview. Whether each experimental file installs or runs was not reported. The result is specific to this path and these encodings; do not conclude that all preview compression is impossible.

## Further preview experiment — smaller raw image

The owner reported black thumbnails and `Nie można pobrać podglądu` for A/B/C. Two additional experimental files, D and E, keep the same raw 32-bit BGRA format and the exact game/resource bytes of the earlier PNG test but reduce the preview dimensions to 106×260 and 53×130 respectively. Some other [Gadgetbridge-derived watchface software](https://github.com/calinhoria/watchface-installer) documents accepting matching aspect ratios, but it targets Redmi Watch 6 and does not establish support by the owner's installer or Band 10. See the owner's result below and `docs/operator/preview-size-test.md`.

## Owner's result — reduced-size raw previews

The owner reported that both 106×260 and 53×130 raw BGRA previews display and are stretched by the installer. The owner considers 106×260 acceptable, while 53×130 looks too degraded. This is evidence for preview rendering on the owner's current installation path, not a general claim for other installers or a separate verification of all game functionality.
