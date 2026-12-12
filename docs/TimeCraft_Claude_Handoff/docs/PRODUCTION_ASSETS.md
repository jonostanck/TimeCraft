# TimeCraft — production asset working pack 1.3

## Scope and provenance
This package extends v1.2 without removing any old IDs. The source boards are preserved under `art/reference/production_boards/`. The preferred logo-led watchface is retained at `art/screen-reference/preferred_logo_watchface.png`.

- 635 catalog records; 1653 asset manifest rows; 63 screen previews and 195 states.
- Runtime-format files are PNG/RGBA, actual dimensions listed in the manifest. Animation frames run horizontally. Atlases are lossless 512x512 pages, with a 1px margin and coordinates in `content/atlas_index.json`.
- Reference crops are sampled from irregular rendered illustrations, not authored pixel-perfect source sprites. Palette/family variants, motion strips and composites require review. Missing artwork has a visible magenta X marker, never a hidden substitute.
- The screen previews are composed at 212x520, not screenshots of a running watchface. They are illustrative, contain English example text, and are not runtime textures. Layout nodes define sprite placements, rectangles and separately localizable text. A full localization pass and functional layout implementation are required.
- The review queue gives a per-asset source and priority. Do not ship review-required assets without checking silhouettes, pixel grids, palette, animation timing, correct shapes and licensing. No firmware or real-device testing has been done.

## New content decisions
- Ten paired log/stem and plank families; added ore and building variants, stairs/slabs, Ancient Debris and Netherite gear. Six gear tiers (wood/stone/iron/gold/diamond/netherite); swords and armor are cosmetic only. Added raw/cooked beef, pork and chicken, fish, melon/pumpkin dishes, fruit and treats. No killing animals; meat is bought from the villager or prepared in the workshop. Mutton excluded as requested.
- Creeper, zombie, skeleton, enderman, spider and slime are non-damaging encounters or obstacles; villager is an offline buy/sell merchant. No internet, combat, account, competition or gold-coin economy.
- All nine Academy activities, Explorer Walk, gesture alternatives, and parental controls stay in scope.
- Mine hybrid layout combines an animated side view and the same tile-based domain state. The original full 4x6 mine is retained; the compact hybrid preview shows fewer visible rows, with paging/scrolling to be implemented.
- Building uses individually placed tile IDs on the 8x12 grid, not a baked illustration.
- New content balance and unlock flags are provisional, not validated. End-like assets are optional expansion art, not a required new chapter.

## Files
- `content/catalog.json` / `catalog.csv`: full technical content.
- `content/assets_manifest.json` / `assets_manifest.csv`: all asset IDs, file paths, sizes, sources, methods, hashes.
- `content/atlas_index.json`: atlas rectangles and frame coordinates.
- `content/screen_layouts.json`: all layout-state nodes.
- `content/art_review_queue.csv`: visual review backlog.
- `validation.json`: structural checks and remaining blockers.

This is a structurally populated working asset pack, not a final approved production library.
