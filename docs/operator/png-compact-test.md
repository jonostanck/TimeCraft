# TimeCraft PNG Compact — on-band check

`dist/TimeCraft_PNG_Compact_0.6.24.face` combines the owner's accepted 106×260 raw BGRA preview dimensions (variant D) with the losslessly optimized PNG assets. This exact combination is not yet verified on the owner's band. Face ID is `726310998`; saves are shared with the earlier PNG test (`/data/timecraft_png_test_a.sav`, `/data/timecraft_png_test_b.sav`) and separate from normal TimeCraft saves.

1. At import, check that the preview appears. The owner's variant D preview was accepted and its quality was judged acceptable; the new build uses the same dimensions and format.
2. Check clock/date text, GRAJ, menu, mine, bag, workshop, hero and animation; note missing glyphs, flickering or lag.
3. Test sleep/wake and a few minutes of use. Record any crash or visual issue.

Build: `TC_ASSETS=png TC_BUILD=tmp/app_build_png_compact app/build.sh classic`. The default PNG preview is now 106×260 raw; `TC_PREVIEW=raw` builds a full-size preview for comparison. In local tests the watchface and game logic passed the usual smoke checks, 15 deterministic renders matched the previous optimized-PNG build, and the face parser accepted the smaller preview. The simulator does not prove decoder, cache, performance or device compatibility.
