# Resource sources — where each kind of thing comes from

Status: plan (ADR 0006). Owner request 2026-12-12: every kind of resource has a defined way to get
it, fitted to the activity (fish by fishing, vegetables and wheat by walking and farming, ...);
rare things are harder; inspired by the block-building game the child knows.
Checked by `python3 -I tools/check_sources.py`: it applies these rules to all 635 catalog items,
fails when one has no source, and writes the per-item table `resource-sources-table.md`.

## Activities (sources)

| Source | Where in the game | What it gives | Module / release |
|---|---|---|---|
| `mine` | Mine grid of the current biome | blocks of that biome, ores, gems | Mine (v0.4+) |
| `mine_deep` | Mine, from mine level 5 | treasures of the underground (crown, old key, crystal star...) | Mine levels (v0.6 bar) |
| `expedition` | Minecart trip through a biome (GDD 12) | surface blocks (logs, leaves, sand, snow), flowers, saplings, mushrooms, berries, string | Adventures |
| `expedition_rare` | Treasure above the track on a trip | biome treasures, spawn eggs of land animals | Adventures |
| `walk` | Movement bundles (every 500 steps, max 4 a day; ADR 0002: no goals) | seeds, sticks, apples, berries, carrots, potatoes, flowers, saplings | Movement |
| `farm` | Garden at home: plant seeds, harvest after a day (voluntary, no loss) | wheat, carrots, potatoes, beetroot, melon, pumpkin, sugar cane, cocoa | Home / Friends |
| `fishing` | Fishing spot (tap or tilt; GDD 16) | fish food, seagrass, kelp, raw cod/salmon, corals, sea gems | Fishing |
| `fishing_rare` | A rare catch | ocean treasures, eggs of water pets (tropical fish, pufferfish) | Fishing |
| `pets` | Animal products after feeding, once a day (GDD 10) | egg, milk, honey, wool, feather | Friends |
| `workshop` | Crafting, smelting, cooking | planks, ingots, tools, armour, glass, bricks, cooked food, bread | Workshop (v0.5+) |
| `shop` | Village, fixed emerald prices | decorations, building blocks, potions and maps, meat dishes (no animal is ever hurt), eggs | Village |
| `chest` | Traveller's chest, one a day (GDD 08) | 3 ordinary materials / 2 foods / 1 rare material / 1 egg | Village |
| `quest` | Mission rewards | trophies, emeralds, an egg | Quests |
| `hatch` | Hatching an egg | the pet | Friends |

## Rules

1. **Every item has at least one source**, and anything a recipe or quest needs has one that does
   not depend on luck (GDD 08: no essential progress behind random loot). The checker enforces
   the first part; recipe/quest reachability joins it when those modules land.
2. **Rarity = catalog tier**, inside each source: common 65 %, uncommon 22 %, rare 10 %,
   special 3 % (GDD 06), uniform inside a tier.
3. **Harder things are gated, not hidden**: ore tiers need the tool tier (wood < stone < iron <
   diamond < netherite, GDD 06); `mine_deep` treasures only from mine level 5; Nether blocks only in
   the Nether biome (unlocked by the parent or by progress, GDD 11); **ancient debris** (special) only
   in the Nether, from mine level 10, with a diamond pickaxe; netherite scrap and ingots are made
   from it in the workshop — the rarest chain in the game, as in the original.
4. **Fitting the activity**: fish and sea things only by fishing; vegetables, fruit and wheat by
   walking (a few seeds and vegetables to start) and then by farming; flowers and saplings on trips
   and walks; meat dishes only from the shop (no killing, GDD 01); animal products only from pets.
5. **No paid random draws, no streaks**: the chest is free once a day and never stacks; quests have
   fixed rewards; shop prices are fixed (GDD 07).
6. A module the parent turns off removes its source; the checker will get the module flags so that
   an enabled set never leaves a needed item without a source.

## Today (v0.6)

Only `mine`, `workshop` and the provisional emerald rewards exist. Walking, fishing, farming,
pets, trips, village, chest and quests come with their modules; this table says what each of them
must provide.
