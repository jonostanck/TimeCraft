# ADR 0007 — Package size budget (3.5 MB for the whole face)

Status: accepted (owner, 2026-12-12)

## Context
- The band's practical package limit is about 3.5 MB (`docs/research/band10-platform.md`, empirical).
  It covers the **whole** watchface: code, every sprite, fonts, backgrounds, the game.
- v0.6.0 already takes 1.31 MB (37 %), and most of the game is not built yet: 635 catalog items,
  biomes, pets, the farm, fishing, quests.
- The owner asked that size stays in view at every step, not only at the end.

## Measured cost (v0.6.0, I8 palette images)
| Asset | Cost |
|---|---|
| item icon, 44×44 cell, plain I8 | ~1.9 KB each |
| hero armour layer, full 70×130 frame per tier | ~9 KB per tier and slot (cut in v0.7, see below) |
| layered background (one of 4 parallax layers, day or night) | 9–39 KB |
| font atlas (one size) | ~10 KB |
| Lua code (bundled main.lua) | 118 KB |

## Decision
1. **Ceiling:** the build fails above 3.0 MB (`tools/size_budget.py`, run by `app/build.sh`).
   The remaining 0.5 MB is reserve for unknowns on the band.
2. **Allowance per group** (the plan for the full game; the build fails when a group passes it):

   | Group | Allowance | v0.6.0 |
   |---|---|---|
   | code | 450 KB | 118 KB |
   | item icons | 700 KB | 96 KB |
   | backgrounds | 600 KB | 246 KB |
   | characters (hero, armour, pets, buildings) | 450 KB | 170 KB |
   | fonts and digits | 200 KB | 112 KB |
   | ui (frames, buttons, nav icons, fx) | 400 KB | 119 KB |
   | **total** | **2.8 MB** | 1.31 MB |

3. **Rules for new art.**
   - Crop every sprite to its content. Never store a full frame for a small overlay; store the box
     and its offset. v0.7 crops the armour layers: 110 KB for 4 tiers became ~40 KB for 7 tiers.
   - Use RLE for every image not drawn through a clip.
   - Prefer palette swaps and procedural frames (`art/fx/`) over separate painted variants when the
     difference is only colour.
   - Each release report states the package size and its share of the 3.5 MB.
4. **Item icons are the main risk.** 635 items × 1.9 KB ≈ 1.2 MB, which is over the allowance. Plan:
   - ship icons only for items reachable in the released content (vertical slices);
   - one I4 file (16 colours) per icon: ~1 KB each, about half. I4 already draws on the band
     (platform notes); done in v0.8;
   - if more is needed, use 32-px icons for list-only items (~0.5 KB each in I4).

## Progress
- v0.7 and v0.8 were withdrawn by the owner (2026-12-12): the app went back to v0.6 (v0.6.1 adds
  only the browser simulator fix). Their size work (cropped armour strips, I4 icon files, a
  stripped bundle, an asset lint) is in git history (commits 32deeb5, 54851a6) for reuse.

- v0.6.5 (2026-12-12): the ten new worlds cost ~190 KB each (four layers, day + night, I8 RLE),
  ~1.9 MB together: over the 600 KB background allowance. They are simulator-only for now
  (`app/build.sh` keeps `w_*.bin` out of the face). Ways to put worlds on the band, to decide
  with the owner: ship only the worlds a release makes reachable; or store world layers at the
  AI's native grid (about half width) and draw them with image zoom x2 (zoom is crisp on the band,
  but five zoomed full-width layers moving at 15 fps are not yet measured), about a quarter the size.
- Full-set sprites at their native grid, I4 (16 colours, indistinguishable on review), RLE: ~0.3 MB
  for all items, pets, mobs, outfits, icons and fx (estimate, tools/cut_grid.py output).

- v0.6.20 (2026-12-13, test): night by image recolor (option 1 of the owner talk): the day
  pictures are tinted at night, no night copies packaged: 3.00 -> 2.44 MB. Unverified on the band;
  `TC_NIGHT=images` builds the night copies as before. The icon strip went back to plain I8 (its
  RLE in v0.6.17 came with broken letters on the band).
- v0.6.21 (2026-12-13): the band ignored the recolor (night stayed day-bright). Night is a dark
  blue semi-transparent veil over the landscape instead (the sea's since v0.6.16); the night sky
  bands are painted lighter so they show their colours under it; the cabin, hero and pet keep
  their small night pictures above the veil: 2.51 MB. The broken letters were the fonts' I4 RLE
  atlases (not the icon strip): fonts are plain I8 now.

## Consequences
- `app/build.sh` prints the budget table every build and fails over budget.
- Bigger features must state their size cost before art is generated.
- v0.6.10 (2026-12-12): nine worlds go into the face (the game now has a world choice). Lossless
  cuts: underground worlds keep one set of layers (no night), and `tools/world_crop.py` cuts away the
  rows of the mountains and of the painted backdrop that no wrist tilt can reveal. Backgrounds
  1.94 MB (allowance raised to 1.95 MB), face 2.98 MB: just under the 3.0 MB ceiling. Endless
  (~0.2 MB) waits: putting it in needs room elsewhere (zoom x2 for far layers, or fewer colours on
  the backdrops) and the owner's word. Any later growth must first win back space.
- v0.6.11 (2026-12-12): ADR 0008 (every asset at its smallest unnoticeable form): layer widths cut
  to what tilt can show, stripped code, unused images out. All ten worlds fit: 2.86 MB.
  Allowances: code 150 KB, backgrounds 1.9 MB.
- 2026-12-18 (owner): code allowance 150 KB -> 300 KB. The code was already lean (no clones, no dead code;
  renaming locals would win ~8 KB), the face is 1.79 MB of the 3.0 MB ceiling, and the 12 sections still to
  build need room.
