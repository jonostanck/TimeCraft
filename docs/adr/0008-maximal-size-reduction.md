# ADR 0008 — Every asset at its smallest form that looks the same on the band

Status: accepted (owner, 2026-12-12: "it must be our ADR to always do the maximal reduction of
graphics, when it is roughly lossless and unnoticeable on the small watch screen")

## Decision
Everything packaged into the `.face` is stored in the smallest form that is **not noticeable on
the band** (212×520, ~0.1 mm pixels, an AMOLED that smears 1-px detail). This is a standing rule
for every release, not a one-off clean-up, and it is enforced by the build where it can be.
ADR 0007 still sets the ceiling and allowances; this ADR says how to stay far below them.

## Required reductions (1–5 are done or enforced by `app/build.sh`)
1. **Native resolution.** AI art is cut at its own pixel grid (`tools/cut_grid.py`, `grid_of`);
   1 AI pixel = 1 stored pixel. Nothing is stored upscaled; larger display uses image zoom
   (verified crisp on the band).
2. **Nothing that can never show.** Crop what no state of the face reveals:
   - layer width = screen + |tilt shift| (a layer moves at most half its tilt value each way);
   - rows of far layers and painted backdrops below the deepest hole of the nearer layers under
     the worst tilt (`tools/world_crop.py`);
   - one set of layers where day and night look the same (underground worlds).
   Check: renders before and after must be pixel-identical at the centre and at the tilt extremes.
3. **No duplicates, nothing unused.** `tools/asset_lint.py` fails the build on a packaged image
   the code never names.
4. **Lean code.** `tools/strip_lua.py` drops comments, indentation and blank lines from the bundle;
   tests, renders and the simulator run the stripped bundle.
5. **Smallest encoding.** Each image is written as RLE or plain, whichever is smaller (except the
   images drawn many times through clips, kept plain on purpose).
6. **Fewest colours that still look the same.** I4 (16 colours, half the bytes of I8, verified on
   the band) where `tools/quantize4.py` keeps every colour within a small Lab error (max ΔE ≤ 6),
   else I8. Not run by the build yet: on the v0.6.11 images it would save under 5 KB; run it on
   new asset groups (item icons, pets) and wire it in where it pays.

## What was measured and rejected (v0.6.11)
- **16 colours for the AI backgrounds:** a plain quantizer drops the accents (gems, flowers, the
  dog's collar); an accent-keeping one (`tools/quantize4.py`) flattens stone and mountain shading.
  Visible at 1:1 → backgrounds stay I8. Only a few small images pass the strict check.
- **LZ4 instead of RLE:** only 9 % smaller on the backgrounds, and LZ4 is not verified on the band.
- **Far layers at half resolution with zoom ×2:** about 3.6× smaller, but visibly coarser than the
  foreground at 2× and against the owner's "no chunky upscales". Would need an on-band A/B
  comparison and the owner's decision first.

## Results
- v0.6.10 → v0.6.11: 2.98 MB with nine worlds → 2.86 MB with all ten worlds (Endless included):
  layer width cut −0.29 MB, stripped code −38 KB, unused images removed.

## Consequences
- A new asset type comes with its reduction (and the check that it is invisible) in the same change.
- A reduction that is not pixel-identical needs a side-by-side review at 1:1 and 3× before it ships,
  and anything not yet verified on the band is marked so in the release checklist.
