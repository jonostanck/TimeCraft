# 0002 — Owner product decisions (2026-12-11)

Status: accepted unless marked *proposed*.

- **Audience:** children 4–8 who like block-building games (owner's son is 6, starting to read). UI uses icons **and** short text (supports learning to read).
- **Commercial product:** the watchface will be sold by the owner. Goal: install as simple as possible for ordinary users (ideally a paid companion phone app that pushes the face over Bluetooth). Notify is the developer install path for now.
- **No content cuts** to fit size: use indexed/RLE images, atlases, palette swaps and tile-composed scenes instead.
- **Lighting effects** (torches, windows, glow, night emissives) are required for the block-game mood.
- **Movement module:** no step targets or goals. Steps/activity just grant finds. Rename "Explorer Walk" to a general movement/activity concept (not only walking).
- **Break screen:** show the return time (e.g. "back at 15:20") — deliberately helps the child learn to read the clock. No ticking seconds countdown.
- **Hearts stay** (important to the child). *Proposed:* hearts = hero well-being filled by feeding, only gentle positive effects, never loss; **energy replaced by experience (XP orbs + level)**. Battery is never shown as hearts.
- **Art generation:** Vercel AI Gateway image generation is approved (small cost).
- **Repo:** private GitHub repository approved.
- **IP-safe originals (accepted in principle):** Mojang-specific creatures, materials and biomes get our own names and redrawn designs that kids can associate (similar role/feel) but that differ in silhouette, face, proportions and palette. Proposed mapping: `docs/content/ip-safe-renames.md` (65 IDs; save-alias migration). Not legal advice; run a trademark search on final names before release.
- **Input (hardware fact, 2026-12-11):** swipes belong to the band's system UI; the game uses taps, long-presses and on-screen arrow buttons only. Building "swipe/undo" from the GDD becomes buttons.
- **Art scale (2026-12-11):** classic variant (world texel = 2x2 screen px) chosen over the x1 "HD" variant, which had elements that were too small. No readable element uses 1-px detail (see docs/solutions/band-screen-no-1px-detail.md). The cabin is sized in proportion to the hero (about 2.2x the hero's height).
- **Watchface v0.2 composition (2026-12-11, owner pick: proposal 6 of `art/source/mockups/`):** top bar (battery %, steps) inside the rounded top; two-row block clock (hours mossy stone, minutes golden wood as in proposal 7; at night the minutes glow and two lanterns hang beside them as in proposal 4); date plaque with calendar icon; home scene; a smaller PLAY button (left/right margins) with the emerald counter as a badge on its top-right corner; 5 small hearts centred under PLAY on a half-dark rounded strip; a crystal cave band fills the rounded bottom.
- **Appearance slots (2026-12-11):** the watchface never hard-codes the cabin, hero or dog. `app.domain.appearance` names the home (default cabin, or the selected 8x12 build rendered from block tiles with doors in proportion to the hero), the hero outfit sprite set (armor/cosmetics later), the chosen pet (catalog pet id, default `wolf_white`), the clock skins and the wallet/hearts shown.
- **Home building = kit of painted parts (2026-12-11, owner decision):** the child builds and extends the house from parts drawn in the cabin's style and perspective (walls wood/stone/brick, roof, door, windows, chimney, porch, upper floor, tower, fence, lamps), so the watchface always shows a polished illustration. Supersedes the flat 8x12 block grid of GAME_DESIGN 11 for the house itself. The v0.2.0 flat tile mosaic is rejected.
- **Art resolution (2026-12-11, owner feedback on v0.2.0):** big elements as in mockup 6 but native-resolution detail (no x2/x3 texel upscaling of world art); bold thick font (strokes >= 2 px); digits never clipped. Every sprite sheet is generated to fit together (one style reference: mockup 6).
