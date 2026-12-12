# Screen Library — Production Contract

Each row in `../content/screens_manifest.json` describes an individual native 212x520 layout (minecart optional 520x212 after rotation test). Crops in `art/screen-reference/` are illustrative, not finished screenshots. Their proportions, labels and example numbers do not override the GDD. Exceptional states matter as much as normal views. Compose final mockups from shared components, catalog data and real English/Polish localized strings; no baked-in labels. All technical titles, states, IDs, layout descriptions and filenames use English.

Every game screen has back/clock navigation and GameGate validation. When locked, commit state and show short summary. No notification or encouragement to play immediately. Parent access cannot bypass PIN. Before game entry validate all locks. Shop has no paid random chests. Aquarium is within Friends. Mission trophies and badges are separate.

## Definition of done

- Native 212x520 preview PNG, optional 2x/3x preview and implementation layout (coordinates, z-order, component IDs, localization keys, actions).
- Corresponding simulator scene covering every registered state, not just a static picture.
- Original consistent sprites, label-free UI assets, correct scrolling, adequate touch targets, EN + PL + pseudo-localization.
- Test access, back navigation, empty state, missing resources, session expiry during action, cancel, preservation of acquired items and correct persistence.

## Priority

P0: minimal device API/layout verification. P1: watchface, mine, hub, inventory, workshop, shop, gate and core dependencies. P2: Friends, building, customization, trophies. P3: all biomes, Academy, adventures and optional motion. Art can precede implementation but hardware readiness requires device tests.


## Revision 1.3
See `content/screen_layouts.json` and `screens_manifest.json` for the native-sized layout previews, including all Academy games, Explorer Walk, hybrid mine, hero customization, and peaceful creature guide. The original game rules override any contradictory labels in reference artwork.
