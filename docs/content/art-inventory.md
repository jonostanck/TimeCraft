# Art inventory: what exists, what is missing (2026-12-18)

Checked against `docs/GAME_RULES.md`, `docs/content/items.md` and the owner's boards in `art/reference/boards/`.
"Have" means the art is in the repo or in an accepted package; "placeholder" means the screen exists with stand-in art.

## Done or delivered

| Area | Status |
|---|---|
| Worlds (11 scenes, day + night) | in the game |
| Mobs (11, walk frames; Creepy = mineral golem) | in the game; **designs fixed, never redrawn** |
| Biome badges (11), menu tiles and icons, parent panel, break screen | in the game |
| Academy screens and pictures | in the game; picture art: GPT v7 correction pending |
| Items: 386 base icons + 56 colour/picture variants (22x22) | GPT Items v6 accepted; Vercel quality pass running (96 of 442 redrawn) |
| Animals: 22 families / 86 variants (stand, sleep, icon, egg) | GPT Items v6; weak ones (sheep, llamas, rabbits, axolotl figures) in the Vercel pass |
| Blocks 3D 22/32 px, 2D tiles 16 px, glass, grass samples | GPT Environment v4 accepted |

## Missing (needed by a section)

| Section | Missing art (board) |
|---|---|
| BOHATER | outfits: Adventurer, Creative, Builder, Winter, Jungle, Farmer, Miner (+ Explorer base); armour worn in 7 tiers; Cap and Goggles; hair and skin variants (`hero-outfits-motion.png` §4–6) |
| Hero motion | mine hit, chop, hold fishing rod, feed pet, push cart, celebrate, sword swing for fights (§7) |
| FARMA | farmland plot (dry, watered), growth stages of every crop (wheat, carrot, potato, beetroot, melon, pumpkin, sugar cane, berries) |
| DRWAL | choppable trees per world, cactus, bamboo, cavern timber props, the Never's giant stems; stump and falling/chips |
| ŁOWISKO | fishing spot per world (water, shore), bobber, splash, catch pop |
| KOPALNIA | crack overlay stages, mine-level background, block-break particles (blocks themselves: Environment v4) |
| DOM | the house built from its 31 parts as layered scene pieces (starter cabin → star tower), interior with decor slots (`section-screens.png` BUILD) |
| TARG | the village shop scene with the shopkeeper (`section-screens-2.png` VILLAGE SHOP) |
| SKRZYNIA | chest closed / opening / open with glow, daily and level chest (TRAVELER CHEST) |
| TROFEA | trophies bronze/silver/gold/diamond with stars, trophy-room backdrop, badges (TROPHY ROOM) |
| Fights | poof smoke, loot pop, hit spark (§8) |
| ZADANIA, ENCYKL., PLECAK, WARSZTAT, ZWIERZAKI | UI frames per the boards; pictures come from the item and animal icons |

## Catalogue gaps reported by the item package

- Decorations: §27 counts 39, §18 names 37 unique IDs.
- Shelf: §27 counts 48, §18 lists 47.

Owner decision needed: add the missing IDs or correct the counts.

## Plan

1. Finish the item and animal quality pass in Vercel (everything else uses these pictures).
2. Make each section's missing art with that section's rebuild, from its board, in the same style
   (Vercel sheets with the accepted icons as the style anchor). Order: slim code, AKADEMIA, SPACER, DRWAL/ŁOWISKO/FARMA, then the rest.
