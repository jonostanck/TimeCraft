# TimeCraft — Art Bible

**Approved visual direction, 10 December 2026 · production contract v1.2.** Three original approved boards are preserved byte-for-byte in `../art/reference/`. They are references, not final runtime assets. [Game Design](GAME_DESIGN.md) takes precedence for behavior and parental rules.

## 1. Canonical visual references

![01 — sprites and items](../art/reference/01_sprite_atlas.png)

**01_sprite_atlas:** item, tool, icon, silhouette and color-variant style. Monsters, swords, armor and other illustrative examples do not introduce new mechanics. Produce only catalog-approved content; do not copy Minecraft or third-party reference textures.

![02 — watchface and UI](../art/reference/02_watchface_gameplay.png)

**02_watchface_gameplay:** mood, scenery and relationship of character to environment. Production is flat orthogonal 2D, front/side, not isometric. No thick uniform black character or pet outline; separate by value and subtle shadows. Keep a small blocky hero, not a large mascot. Warm windows and torchlight, constrained palettes and subtle background layers.

![03 — coherent screen system](../art/reference/03_screen_library.png)

**03_screen_library:** dark backdrop, warm wood/dark frames, green active controls, short labels, large icons, modular slots and one main objective per screen. Illustrative numbers, seconds countdowns and proportions are not requirements. Actual mine 4x6, builder 8x12, no death or compulsory daily rewards, whole-minute break information only on request.

## 2. Pixel-art standard

- Terrain and inventory icons: original 16x16 px RGBA. Hero 16x16 or 16x24; small pets 16x16; larger pets 24x16 or 32x24 if needed for recognition. Nearest-neighbor integer 1x/2x/3x, no sprite antialiasing, blurred shadows or photorealism. Flat front-facing terrain; an item icon may have subtle dimensional cues, not world tiles. Clear silhouettes, original motifs and consistent light direction.
- Use layers of flat distant trees/mountains, sky, nearby foliage and ground. Day: blue and green; night: navy, indigo and warm amber. Local subtle animations, not continuous full-scene lighting or flashing. Emerald has distinct green elongated shape; diamond cyan rhombus. Tool families share silhouette but differ by material; pet variants share geometry and controlled palettes. Never communicate state by color alone.

| Role | Color | Use |
|---|---|---|
| UI background | `#171B22` | Dark neutral |
| Panel | `#302A28` | Slots and cards |
| Wood frame | `#78543C` | Edges and headers |
| Light wood | `#B98A55` | Highlights and borders |
| Text | `#F5EDD8` | Labels and headers |
| Secondary text | `#B9B6AD` | Captions |
| Action | `#478B37` | Primary button |
| Action highlight | `#8AC653` | Selection |
| Emerald | `#36C878` | Currency |
| Diamond | `#55C8D7` | Ore and gem |
| Stone | `#76797D` | Tiles, neutral UI |
| Dirt | `#795338` | Ground |
| Grass | `#609B43` | Terrain |
| Sky | `#5CBBD8` | Day |
| Night | `#192A46` | Night backdrop |
| Light | `#F4BD60` | Windows and torches |

Initial design palette, not measured colors from AI artwork. Tune on physical AMOLED for contrast/readability.

## 3. UI and native canvas

Final individual layouts 212x520 px; optional capsule preview mask, not necessarily baked into assets. Initial safe zone x=12..200, y=55..465; confirm on device. Touch targets ≥40x40 except justified grids. Body labels 18–22 px, headers 22–26 px, no tiny text to compensate for long translations. Vertical settings, no side-by-side control squeezing labels. Shared components: 9-slice panels, empty/active/locked slots, icon + label, normal/pressed/disabled buttons, durability bars, hearts, arrows, reward card, modal, header, list, back. Avoid heavy frames or glossy gradients. Clock time takes precedence over logo; no mandatory logo on each face. Battery is separate from energy/friendship hearts.

## 4. Localization and naming

**English is canonical everywhere outside locale values:** directories, filenames, code identifiers, asset IDs, catalog names, manifest records, documentation and tooling. Use lowercase `snake_case` for content IDs, conventional Minecraft-like English names where equivalent, and distinct English names for custom content. Example: `oak_log`, `iron_ingot`, `iron_pickaxe`, `chicken_white`, `chicken_white_spawn_egg`, `white_wool`. Asset IDs use `<role>.<id>`; paths use English names. File names never depend on language. `item.diamond` and `tile.diamond_ore` share `catalog_id: diamond`; do not create an extra resource solely for texture naming. IDs and gameplay never change when locale changes.

PL and EN initially, extensible language packs. `t(key, params)` with English fallback. Parent chooses language and it is persisted. Keys: `item.<id>.name`, `mission.<id>.title`, `biome.<id>.name`, `screen.<id>.title`, `ui.<key>`. `locales/en.json` and `locales/pl.json` supply initial strings; extend both for each new UI control. Text, quantities, units, dates and plurals are rendered dynamically, not part of PNG. Licensed font with glyph coverage; Latin plus Polish and western European diacritics initially; CJK/RTL support must be verified before adding. Pseudo-localize +40% length, wrap to two lines or scroll; avoid unreadably small text. Reading activities require separate pedagogical word/sentence sets per language. Reference boards may contain sample Polish text; production imagery must not bake in labels.

## 5. Asset pipeline and contract

`content/catalog.json` has stable canonical IDs. `assets_manifest.json` assigns asset role, path, width, height, frame count, phase, catalog reference and status. All 502 catalog IDs have records, not finished PNGs. Additional records include UI, biomes, animation, trophies and digit skins. `assets_manifest.csv` is the same registry in tabular form. One canonical item image across all modules; deterministic palette masks may generate variants. World tile and inventory icon roles may differ while sharing visual identity.

Source PNG RGBA with transparency for sprites, no labels, watermark or background shadow. Build atlases from individual files. Per frame: dimensions, pivot, optional hitbox, stable ordering; no bilinear scaling. Sizes 16x16, 24x16, 32x24 where needed; scenes at 212x520 or layers. Hero frames: idle 2, walk 4, mine 3, jump 2, hold 1. Pets: idle 2, react 2. UI graphics separate from labels. Runtime atlas/format selected after P0 tests; no assumptions about compression. Examples: `art/production/items/diamond.png` inventory/trade/book/discovery; `art/production/tiles/diamond_ore.png` matching world ore; `art/production/items/chicken_white.png` and `art/production/pets/chicken_white_idle.png` same animal identity. Do not mass-crop flattened AI artwork into production sprites; reference crops are concept-only.

## 6. Production phases and acceptance

A. Approved art direction: three boards and cropped reference library (done). B. Vertical slice art: two day/night faces, hub, 4x6 mine, inventory, crafting, cooldown, parent panel, 12–20 tiles, three tool tiers, hero, three pets, shared UI; compose all screens from same sprites. C. After P0: remaining screens, all IDs, variants and animations. D. QA: native resolution, unique IDs, paths, dimensions, alpha, pivots, visual coherence, localization, package size and device memory. `production_ready` only after validation. Reference imagery does not constitute a working game. Do not change approved style without explicit design decision.


## Revision 1.3
The latest production-board references and preferred logo-led watchface are retained. The PNG library is a reviewable working draft; see `PRODUCTION_ASSETS.md` and `art_review_queue.csv`. Do not treat board labels or game preview text as localized runtime assets.
