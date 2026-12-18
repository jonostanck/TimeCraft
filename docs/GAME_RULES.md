# TimeCraft — game rules and numbers (v1 plan)

Owner plan of 2026-12-17 (ADR 0009). This file is the single source of the game's rules and numbers. It
overrides the handoff GDD (`docs/TimeCraft_Claude_Handoff/docs/GAME_DESIGN.md`) wherever they differ; the
GDD still holds for what this file does not cover (parent panel, play-time gate, saves, Academy design).

**Numbers are fixed.** Every number below goes into one data module (`app/lua/app/content/rules.lua`) when
it is implemented. Tests check that the rules work as written, never whether the economy "feels right".
A number changes only on the owner's request, recorded as an addendum to ADR 0009. Do not tune balance
during testing. Where a number comes from is in §20. Every item, recipe, price and drop is listed in
`docs/content/items.md` (the list of record; it agrees with this file and holds the full tables).

## 1. Principles (short)

- Ages 4–8. Simple rules a child can say aloud: "learning gives a lot of XP", "a new level opens new
  worlds", "a full animal gives a present", "eat before you fight".
- Nothing is ever lost: no death, no wounds, no blood, no losing items, animals never die or leave.
- **XP is never spent.** Levels unlock worlds (the strongest motivator), their mobs and animals, outfits,
  house parts and farm plots.
- **Emeralds are the only currency.** They come from selling and from quests (and the minecart's gold
  coins: every **10 coins = 1 emerald**, the rest kept for the next ride; owner 2026-12-18); they buy things in the
  market.
- **One bag, no limit.** All items go to the bag (PLECAK). There are no storage chests to build or fill.
  The only chests are the Traveller Chests (§6).
- Real activity is never judged: steps only add small finds.
- Every important item type has its own place to get it (§4).
- **Every item has a use** (a recipe, food, fuel, animal food, a weapon, a decoration or a quest); where none
  fits, it at least **sells in the market**. **Every item has an encyclopedia card** that fills in when
  it is first found: picture, name, where it comes from, what it is for, and one short true fact about the
  real thing (knowledge, §3 ENCYKL.). A content check fails the build for an item without a use or
  a sale price, or without its card.

## 2. The watchface: three screens

The watchface is one wide scene in three parts. The hero and the dog live in the middle.

| Part | Shows | Tap |
|---|---|---|
| **Left** | The chosen mob waiting (from the unlocked ones) | The hero and the dog go and fight it (§8) |
| **Middle** | The chosen world, the hero and the dog; the night camp | PLAY / the game (unchanged) |
| **Right** | The hero's house, built from painted parts (§10) | The hero and the dog go inside to rest (§9) |

- **Moving left/right:** swipes belong to the band's system (ADR 0002), so the face pans by a tap on its
  left or right edge strip, **with no visible arrows** (owner 2026-12-14, confirmed 2026-12-18: the child
  finds it). If swipes on
  the face ever turn out to work on the band (unverified), they are added on top.
- What stands left, middle and right is chosen in **ŚWIATY** (§3).
- The companion on the face is chosen in **ZWIERZAKI**: the dog (always) or any hatched animal.

## 3. Main menu (hub)

18 tiles (icon above, name below), **6 a page (2 columns × 3 rows), 3 pages**, arrows with "1 / 3" between
pages; no world picture above them (owner 2026-12-17). Look and icons: `docs/design/main-menu-brief.md`.
The level that opens each in brackets; **testing builds open everything** until the whole game is done.

**Locked things are always visible**, so the child knows what is worth working for: a locked tile is
dimmed, with a padlock, **keeps its own name** and shows **the level it opens at as a number in its top
right corner** (owner 2026-12-17); tapping it opens a small window with its picture, name and the
condition ("ODBLOKUJESZ NA POZIOMIE 5", the child's level under it); a tap anywhere closes the window.
The same everywhere: locked worlds and mobs in ŚWIATY, outfits in BOHATER, house parts in DOM. BOHATER
also shows **what the next level brings** (pictures of its world, mob, outfit or part, and the chest).

| Page | Tiles |
|---:|---|
| 1 — learn and gather | AKADEMIA (1), KOPALNIA (1), DRWAL (1), ŁOWISKO (2), FARMA (3), SPACER (1) |
| 2 — make and care | WARSZTAT (1), PLECAK (1), ZWIERZAKI (2), DOM (1), BOHATER (1), ŚWIATY (1) |
| 3 — rewards and knowledge | SKRZYNIA (1), ZADANIA (2), TROFEA (2), TARG (2), ENCYKL. (1), USTAW. (1) |

- **AKADEMIA** first: the main XP source sits in the first place on the first page.
- **DRWAL** (EN **CHOPPING**; code id `chop`, was LAS / WOODS): the axe screen — trees, but also desert
  cacti, jungle bamboo, the caverns' old timber props and the Never's giant stems (owner 2026-12-17).
- **ENCYKL.** (encyclopedia; all tile names share one font size, long words end in a dot): a card for every item, animal, mob and world found so far (§1), by category; the
  rest show as "?" only within the open worlds.
- **SKRZYNIA**: the waiting daily chest and any unopened level chests; opening them here.
- **SPACER**: today's steps as walk finds and trip finds (10 000 / 15 000 / 20 000) already reached; the
  finds are credited automatically, this tile only shows them (no goal bar, no prompt).
- **ŚWIATY** (the screen titled MÓJ ŚWIAT): three slots — left (mob), middle (world), right (house). Locked things show a padlock
  with their level.
- **WARSZTAT** tabs: STWÓRZ (crafting, incl. food recipes), PIEC (furnace), NAPRAW (repair).
- **BOHATER** tabs: WYGLĄD (hair, skin), STRÓJ (outfits), ZBROJA (armour, as now), BROŃ (weapon in hand).
- **USTAW.** (settings): the **parent panel** (GDD 05; board `art/reference/boards/parent-panel.png`) behind the
  parent's 4-digit PIN: CZAS GRY (limit and schedule), TREŚCI (game mode and access), POSTĘPY (activity
  and learning), KONTO (child profile and data; **the city** for the real sunrise and sunset — computed
  on the band from the date and the city, no internet; 222 places in `content/places.lua`: each capital, one
  city per time zone in multi-zone countries, Kosovo and Taiwan included, Poland = Warsaw only; the
  clock uses the band's own time zone, the city only gives the position). The GDD's other way in (hold the date 5 s) stays.
- **Pressed tile:** a tile turns **green for a moment when tapped** (the board's green MINE tile is that
  pressed state); no tile is green at rest.
- **A small static dot** on a tile when something good waits: a chest to open, a furnace batch done, a crop
  ready, a quest to claim. Never for anything missed or hungry (no pressure), never animated.
- Every module screen keeps the section frame (header with icon + title, WRÓĆ at the bottom; ADR 0005).

## 4. Where each kind of item comes from

The full list of items, recipes and prices is `docs/content/items.md` (the list of record); this table is
the short version.

| Item kind | Main place | Also |
|---|---|---|
| Stone, ores, minerals, sand, clay, gems, treasures (each world its own, items.md §2) | KOPALNIA (mine) | Chests, walks (gems, treasures) |
| Logs of every wood, sticks, apples, bamboo, cactus, cocoa, berries | DRWAL (chopping) | Walk |
| Fish, kelp, seagrass, lily pads, coral, pearls | ŁOWISKO (fishing) | Animal presents |
| Flowers (two common and one rare per world) | Walk (rare ones: trips only) | Market (common) |
| Raw meat (beef, porkchop, chicken), eggs, mushrooms | Walk | Zombie and Sandman (raw meat 10 %) |
| Crops and seeds (wheat, carrot, potato, beetroot, melon, pumpkin, sugar cane, shine berries) | FARMA | Walk, Market |
| Ingots, glass, bricks, stone, charcoal, cooked food | WARSZTAT → PIEC (never STWÓRZ) | — |
| Tools, weapons, armour, food dishes, decorations, materials | WARSZTAT → STWÓRZ | — |
| Animal presents (egg, milk, wool, honey, truffle, scute…; every family one) | ZWIERZAKI (a full animal) | — |
| Mob drops | Left screen fights | — |
| Spawn eggs, pet treats | Traveller Chests only | — |
| House decorations | WARSZTAT (crafted), TARG | Trips, golden chests (unique ones) |
| Emeralds | TARG (selling), ZADANIA | Chests, walks (rare), emerald ore (very rare) |

## 5. Experience (XP) and levels

**Learning and long walks are the big sources; everything else gives a little.** A short learning round
is worth much less than a long trip: an ordinary day of learning (~10 rounds) gives ~100 XP, a day with a
long trip (20 000 steps, hours of walking) ~320 XP — health counts like the mind, and hours of walking
count more than minutes of tapping. **Gathering, crafting and care give clearly less than learning:** a
whole five-minute session of mining (~40 blocks, a new mine level, a discovery) ≈ 10 XP ≈ one Academy
round.

| Action | XP |
|---|---:|
| Academy round finished (3–5 tasks; mistakes and hints allowed) | **10** |
| First time a difficulty level of an Academy game is finished | **+20** |
| Skill game round finished (WAGONIK, RÓWNOWAGA, KOMPAS: one ride or one game) | **5** |
| Quest completed | **10** (5 for a daily quest, §14) |
| **Trip find**: Wycieczka / Wyprawa / Wielka wyprawa (§11) | **50 / 100 / 150** |
| House part built | 5 |
| New mine level, new discovery (first of an item type), mob defeated | 3 |
| Walk find (every 1 000 steps) | 2 |
| Craft, harvest a plot, animal present, furnace batch, feeding an animal | 1 |
| Every 10th block mined, log chopped or fish caught | 1 |
| Repair | 0 |

- **Level curve:** level L → L+1 needs **35 × L** XP (total to reach level L = 17.5 × L × (L − 1)):
  level 2 = 35, 3 = 105, 5 = 350, 10 = 1 575, 15 = 3 675, 20 = 6 650, 25 = 10 500, 30 = 15 225. No top
  level.
- Expected pace with ~4 five-minute sessions a day (~10 learning rounds, some gathering, ~5 000 steps:
  ~120 XP/day): level 5 in ~3 days, 10 in ~2 weeks, 20 in ~8 weeks, 24 (the last world) in ~11 weeks.
  Trip days go faster. The play-time gate (GDD 05) is the only daily cap.
- **Every new level gives one level chest** (§6) and nothing else (the 2 emeralds of ADR 0005 end).

### Worlds and their mobs

**Worlds open by level** — only the plains at the start. Each world has its own mob, which does not come
with the world but one level later ("a level within the level"). An open mob can then be chosen for the
left screen in any world. **Every mob is the counterpart of a block-game mob, with its loot** (owner
rule): six from `docs/content/ip-safe-renames.md` revision 2; the five marked * (revision 3) are the
counterparts of the stray, husk, drowned, breeze and blaze, redrawn in our style, that need the same
trademark check before release. Raw meat and feathers come only from the mobs named so (owner
2026-12-17). English names stay close to the original and play on it, like Creepy and Slimey; Polish names
only where the block game translates the original (ip-safe-renames rule). Plain common words (Witch,
Ember, Sandman) are fine as names, but never the block game's own mob or item name (Breeze, breeze rod,
wind charge). (The block game has no cherry-grove mob; our counterpart of its breeze, a wind spirit,
whirls among the petals there.)

| World | Lv | Its mob | Lv | Mob health | Mob loot |
|---|---:|---|---:|---:|---|
| Plains | 1 | Zombie | 2 | 6 | rotten flesh 1–2; 10 %: raw meat; 5 %: carrot, potato or iron ingot |
| Forest | 3 | Spider | 4 | 8 | string 1–2; 33 %: spider eye |
| Stone Caverns | 5 | Skeleton | 6 | 8 | bone 1–2, arrow 1–2 |
| Lush Caves | 7 | Slimey | 8 | 10 | slimeball 1–2 |
| Snowy Taiga | 9 | Frostray* (Szroniak) — the stray | 10 | 10 | bone 1–2, arrow 1–2, snowball 1–3; 20 %: feather |
| Jungle | 11 | Creepy | 12 | 10 | gunpowder 1–2 |
| Desert | 13 | Sandman* (Piaskun) — the husk | 14 | 12 | rotten flesh 1–2; 10 %: raw meat; 5 %: carrot, potato or iron ingot |
| Ocean | 15 | Sunken* (Utopek) — the drowned | 16 | 12 | rotten flesh 1–2; 11 %: copper ingot; 3 %: nautilus shell |
| Cherry Grove | 17 | Zephyr* (Zefir) — the breeze | 18 | 12 | gust rod 1–2; 30 %: feather |
| Volcano (Never) | 20 | Ember* (Żarek) — the blaze | 21 | 14 | ember rod 1 |
| Starfall Isles (Endless) | 24 | Wanderman | 25 | 16 | 50 %: wander pearl |

### Other unlocks by level

| Lv | Outfit | House | Other |
|---:|---|---|---|
| 1 | Explorer (start) | Starter cabin (free) | Academy, Mine, Chopping, Workshop, Bag, House, Hero, My World, Walk, Chest |
| 2 | — | Wood porch | Fishing (free wooden rod), Animals, Market, Quests, Trophies; first egg |
| 3 | — | — | Farm (4 plots, 5 wheat seeds) |
| 3 | — | Birch door | — |
| 4 | Adventurer | Stone walls, chimney | — |
| 6 | Farmer | Fence, flower boxes | — |
| 8 | — | Lamps (lanterns, copper lanterns), brick walls, clay-tile roof, iron door | — |
| 9 | Builder | Spruce door | — |
| 10 | — | Upper floor, copper roof | — |
| 11 | Cap (accessory) | Jungle door, bamboo fence | — |
| 12 | Miner | Big windows, blue windows | Farm 6 plots |
| 13 | — | Sandstone walls | — |
| 14 | — | Tower | — |
| 15 | Jungle outfit | Prismstone walls | — |
| 17 | — | Cherry roof, cherry door | — |
| 18 | Winter outfit | Garden, pond, snowy yard | — |
| 20 | Goggles (accessory) | Quartz walls, glow lamps | — |
| 22 | Creative outfit | — | — |
| 24 | — | Endless walls, star tower | — |

## 6. Traveller Chests

Two kinds, both free, never bought, never expiring, saved before the opening animation.

**Daily chest** — one a day: a new one appears after the local date changes and waits until opened (never
more than one waiting). Weaker, random loot (one roll):

| Chance | Contents |
|---:|---|
| 50 % | 3 common materials of the current world |
| 25 % | 2 food or seed items (bread, apple, carrot, seeds of open crops, pet treat) |
| 15 % | 1 uncommon material of the current world |
| 10 % | 1 spawn egg of a new **colour** of an animal family the child already has (none left: 5 emeralds) |

**Level chest** — one for every new level, 3 slots decided when the level is reached:
1. **Treasure:** one rare material of the current world (`items.md` §2), quantity 1 + level ÷ 10 (rounded
   down).
2. **Gift:** on every level the spawn egg of a new animal family (§12): from the newest open world that has
   no family hatched yet, otherwise the first one left in §12's table order; when no family of an open
   world is left: **10 + level emeralds**.
3. **Bonus:** 3 food or seed items (bread, apples, carrots, seeds or pet treats, by fixed rotation).
- **Golden** level chest at levels 5, 10, 15, 20, 25, 30: slot 1 doubled plus one unique house decoration
  (globe, ship in a bottle, rocking horse, music box, aquarium, telescope, in this order).
- "Material of the current world" = that world's row in `items.md` §2 (every world has its own,
  the Endless too).

## 7. Hero's food (the drumsticks on the watchface)

- 5 drumsticks. Start full.
- Day (06:00–19:59) awake: −1 every 3 hours (about 4 a day). Never below 0. Nothing bad happens at 0.
- Night camp in the wild (middle screen): +1 every 2 hours asleep.
- Resting in the house (right screen, any time): **+1 every 20 minutes**.
- Eating (BOHATER or PLECAK, tap a food): +1 raw meat (beef, porkchop, chicken) or raw cod / salmon,
  apple, carrot, potato, beetroot, melon slice, sweet or shine berries, purpura fruit, cookie, dried kelp,
  milk, rotten flesh; +2 bread, baked potato, cooked fish, honey, mushroom stew; +3 cooked meat (steak,
  porkchop, chicken), pumpkin pie, beetroot soup, golden carrot; +5 (all) cake, golden apple.
- **The only use: each mob fight costs 1 drumstick.** At 0 the mob waits and the hero says he is hungry.
  Mining, chopping, fishing, learning and everything else never need food (deliberate: food never
  stands between the child and gathering or learning; fights are the one "brave" activity that does).

## 8. Fights (left screen)

- The mob chosen in ŚWIATY waits on the left screen (none before level 2: a signpost instead). Tap it:
  the hero and the dog go to it (~1 s).
- Each tap = one hit or shot (at most 2 a second). Damage by the weapon in the hero's hand:

  | Weapon | Damage | Note |
  |---|---:|---|
  | Hand | 1 | |
  | Wooden / stone / copper / iron / golden / diamond / neverite sword | 2 / 3 / 3 / 4 / 4 / 5 / 6 | the hero runs up to the mob |
  | Bow | 3 | shoots from a distance; **needs no arrows** |
  | Crossbow | 4 | shoots from a distance; **needs no arrows** |
  | Gust balls | 2, knocks the mob back | thrown, **used up**; 1 gust rod = 4 balls (WARSZTAT) |
  | Snowballs | 1 (Ember: 3) | thrown by hand, **used up** one a throw; as in the block game they hurt the blaze most |

  **Arrows are a bonus, not a need:** with arrows in the bag a bow or crossbow shot takes one arrow and
  fires twice (two hits for one tap) until the arrows run out; then it shoots as normal.

  Weapons wear 1 per hit or shot and have their tier's durability (wooden 59, golden 64, stone 131,
  copper 190, iron 250, diamond 1 561, neverite 2 031; bow 384, crossbow 465 — owner 2026-12-17, the
  block game's numbers with gold doubled; simulation in `items.md` §23). Recipes: sword = 2 of the
  tier's material + 1 stick; bow = 3 sticks + 3 string; crossbow = 3 sticks + 2 string + 1 iron ingot;
  arrows = flint + stick + feather → 4. The weapon is chosen in BOHATER → BROŃ.
- Mob health and loot: table in §5. The mob only bumps the hero back playfully. **The hero has no health
  and never loses anything.** No blood: a defeated mob goes "poof" in a puff of smoke and its loot pops
  out into the bag.
- Uses of mob loot: bone → bone meal (a farm plot ready at once); string → fishing rod, bow, crossbow,
  candle, white wool; rotten flesh → food (+1) or dog food; gunpowder + paper → firework rockets (a show
  over the house); ember rod → the best furnace fuel; arrows → double shots; snowballs, gust balls →
  thrown; slime balls → frog food, slime block; feathers → arrows; raw meat → food, PIEC; wander pearls →
  the star tower; spider eyes and the rest sell in the market (every use: `items.md` §11).
- After a defeat the next mob of the chosen kind comes after **20 minutes**. At night (20:00–05:59) the mob
  sleeps and cannot be fought. A fight is play: it uses play time and needs the play-time gate open.

## 9. The house (right screen)

- Tap the house: the hero and the dog walk in, the door closes, the windows light up. The middle screen
  shows the world without them.
- Inside: the hero's food fills at +1 every 20 minutes (§7). They come out when food is full or when the
  house is tapped again. At night they sleep in the house instead of the wild camp.
- Going in and out is care, not play: it does not use play time and works even during the break.

## 10. Building the house (DOM)

- The house is assembled from **painted prefab parts** drawn in the scene's style and perspective (ADR
  0002), never from plain cubes. Slots: walls, roof, door, windows, chimney, porch, fence, flower boxes,
  lamps, upper floor, tower, garden.
- Starter cabin free at level 1. Each other part costs materials (planks, logs, stone, bricks, glass,
  ingots…) — the list per part is in `items.md` §19 and goes into `rules.lua` when DOM is built. Parts
  unlock by level (§5). A built part can be swapped for
  another variant; its materials are not refunded, building it again is free.
- **Two views in DOM:**
  - **ZEWNĄTRZ** — building the house from parts (as above); this is what the watchface's right part shows.
  - **WNĘTRZE** — one picture of the finished house's inside (its look follows the walls: wood, stone,
    brick) with **8 fixed decoration spots** (2 on the walls, shelf, window sill, table, floor left, floor
    right, rug). Tap a spot, pick a decoration the child owns; tap again to change or take it off. No free
    placement, nothing to get wrong.
- Decorations (lanterns, candles, potted flowers, beds, carpets, banners, paintings, a clock, a
  bookshelf, treasures and gems on the shelf, the walk-only signpost, map and backpack…; full list
  `items.md` §18) are **crafted in STWÓRZ**, bought in TARG, or found in golden chests and on long walks.
  They are bag items: placing one takes it from the bag, taking it off puts it back; extra copies sell.
  When a unique list (walk-only, golden) runs out, the next one is a copy again.
- **Part costs** (all 31 parts in 12 slots, sized to one to a few gathering sessions): `items.md` §19.
- **Size budget** (ADR 0007, 3.5 MB): the inside is 3 small pictures (one per wall material, ~25 KB each
  at our 2-px grid, quantized) and each decoration a small sprite (~1–2 KB): about 30 decorations ≈ 50 KB,
  the whole interior ≈ 130 KB. The face is now ~1.7 MB, so it fits; the big costs ahead are the mobs and
  the animals for the face, and they are measured as they are made.

## 11. Gathering places

All three gathering places work the same way: a grid, tap a cell, the right tool takes fewer hits, the
tool wears 1 per success, the find goes into the bag. (The mine's grid is 4 × 3 today; the grid size of
all three is left to the reference boards — owner 2026-12-17.) Each world has its own finds everywhere:
`items.md` §2.

- **KOPALNIA (mine):** as now (ADR 0003/0005), with one table per world (`items.md` §3): the world's own
  blocks, the shared ores (coal, copper, iron, lapis; gold, red dust, diamond), a world gem and the world's
  treasures. **No logs in the mine.** Some blocks drop more than one (clay 4, red dust 4, copper ore 2,
  glowrock 2–4 dust, gravel + 10 % flint). **Emerald ore** only in Stone Caverns and Snowy Taiga, about
  1 block in 250: it puts 1 emerald in the wallet. **Ancient ore** only in the Never (special tier,
  diamond pickaxe).
- **DRWAL (chopping):** log cells of the world's wood (axe; HP 2 as the mine's logs) and leaf, bush,
  bamboo, cactus or cap cells (by hand) that drop the world's extras: stick 30 %, apple 10 % (oak),
  cocoa beans (jungle), sweet berries (snow), shine berries (lush), honeycomb (cherry), twisted fungus
  (Never), purpura fruit (Endless). Woods by world: plains oak; forest oak, birch; Stone Caverns dark
  oak (old timber props) and cave fungi (porcini, chanterelle); Lush Caves oak (azalea trees); snow
  spruce; jungle jungle and bamboo; desert acacia and cactus; ocean mangrove; cherry cherry; Never
  crimson and twisted stems; Endless purpura. Leaves and saplings are not items.
- **ŁOWISKO (fishing):** water cells with fish shadows and bubbles; tap a shadow with the fishing rod
  (small fish 1 tap, big fish 2–3 taps). The rod wears 1 per catch (durability 64; free at level 2; rod =
  3 sticks + 2 string). A catch: fish 80 % (cod and salmon everywhere; tropical fish in lush, jungle,
  ocean; pufferfish in the ocean), plants and junk 13 % (kelp, seagrass, lily pad, stick, string, old
  boot), treasure 7 % (ocean: coral, pearl, nautilus shell; Endless: pearl; elsewhere a treasure of the
  world). Caves and the volcano fish in an underground lake (cod, salmon).
- **FARMA:** 4 plots (level 3), 6 plots (level 12). Plant 1 seed (or 1 carrot, potato, sugar cane or shine
  berry). Grows in real time in 3 visible stages, never withers: wheat 4 h, carrot 5 h, potato 5 h,
  beetroot 6 h, sugar cane 6 h, melon 8 h, pumpkin 8 h, shine berries 8 h (once Lush Caves are open).
  Bone meal: ready at once. Harvest: wheat 1 + seeds 1–2; carrot 2–3; potato 2–3; beetroot 1 + seeds
  1–2; sugar cane 2–3; melon 3–5 slices; pumpkin 1; shine berries 2–3. **A hoe in the bag gives +1 crop
  per harvested plot** (the hoe wears 1). Melon slice → 1 melon seeds, pumpkin → 4 pumpkin seeds
  (STWÓRZ).
- **Walk (steps):** it rewards ordinary days a little and **long walks and trips a lot**, with finds that
  nothing else gives. Credited when the face or the game opens (a short "Spacer" note in the game). No
  progress bars on the face.
  - Every **1 000 steps** today = 1 walk find, at most **10 a day**. A find = 1 common flower of the
    current world + 1 roll on the world's walk table (common 65 %, uncommon 22 %, rare 10 %, special
    3 %; `items.md` §7): common — stick (by the ocean kelp), seeds, flint, feather, bone, string and the
    world's own (apple, coal, snowball); uncommon — carrot, potato, seeds, the three raw meats, egg,
    mushrooms and the world's own (berries, cocoa, bamboo, sugar cane, cactus, honeycomb, glowrock dust,
    twisted fungus, purpura fruit); rare — clover or the world's gem; special — 1 emerald or the world's
    treasure.
  - **Trip finds**, once a day each, only on a long-walk day. **They add up**: a walk that reaches 20 000
    steps gives all three (Wycieczka at 10 000, Wyprawa at 15 000, Wielka wyprawa at 20 000), each with
    its own XP (§5):

    | Steps today | Find |
    |---:|---|
    | 10 000 | **Wycieczka:** 1 uncommon material + 1 rare flower (only found on walks) |
    | 15 000 | **Wyprawa:** 1 rare material + 25 %: a new colour egg of an owned family |
    | 20 000 | **Wielka wyprawa:** 2 rare materials + 1 walk-only house decoration (a signpost, a backpack on a hook, a map on the wall… eight in order, then copies) |

  - Walk-only rewards (rare flowers, the trip decorations) and the special trophies "Wycieczka",
    "Wyprawa", "Wielka wyprawa" (§14) make a long walk worth it.
- **PIEC (furnace, in WARSZTAT):** opened by crafting a furnace once (8 cobblestone). Put in up to 8 of one
  input and fuel; it then cooks **3 seconds an item** (much faster than the block game's 10 s), also while
  the child is elsewhere or the game is closed (real time); the result waits in the furnace. Fuel lasts:
  ember rod 12 items, coal or charcoal 8, log 2, planks 1. **Everything smelted is made here, never in
  STWÓRZ:** ore → ingot (iron, copper, gold; ancient ore → neverite ingot in one step), sand or red sand
  → glass, cobblestone → stone, clay → brick, log → charcoal, raw meat (beef, porkchop, chicken) and raw
  fish → cooked, potato → baked potato, kelp → dried kelp, purpura fruit → purpura block.
- **STWÓRZ (crafting):** 130 recipes in the block game's shapes (`items.md` §20): planks, sticks, torches,
  bowls, paper, books, sugar, bone meal (1 bone → 3), white wool (4 string), arrows; tools and swords in
  seven tiers (wooden, golden, stone, copper, iron, diamond, neverite), shears, fishing rod, bow,
  crossbow, bucket, boat; armour in seven tiers and the turtle shell; decorations. **Food recipes:**
  bread = 3 wheat; cookies = 2 wheat + cocoa beans (8); cake = 3 milk + 2 sugar + egg + 3 wheat;
  pumpkin pie = pumpkin + sugar + egg; beetroot soup = 3 beetroot + bowl; mushroom stew = 2 mushrooms
  + bowl; golden carrot = carrot + gold ingot; golden apple = apple + 8 gold ingots.
- **Tools:** pickaxe, axe, shovel, hoe and sword in seven tiers; one durability per tier: wooden 59,
  golden 64, stone 131, copper 190, iron 250, diamond 1 561, neverite 2 031; shears 238, rod 64, bow 384,
  crossbow 465 (owner 2026-12-17: the block game's numbers with gold doubled; simulation `items.md` §23).
  Golden tools mine fast but only what wooden ones can. Repair as now: 1 of the tier's material = +40 %.
  **Shears** in the bag make a sheep's or llama's present 2 wool instead of 1.

## 12. Animals (ZWIERZAKI)

- 22 animal families, 86 colour variants (catalog `pets`; its two mooshroom pets are the cow's mashroom
  colours; boards `animal-families.png`,
  `pets-and-animals.png`). Each family belongs to a world and can hatch only once that world is open:

  | World | Families (in order) |
  |---|---|
  | Plains | chicken, cow, sheep, pig, horse, cat |
  | Forest | wolf (more dogs), fox, rabbit |
  | Lush Caves | axolotl, frog |
  | Snowy Taiga | goat, polar bear |
  | Jungle | parrot, panda |
  | Desert | camel, llama |
  | Ocean | fish, turtle, dolphin |
  | Cherry Grove | bee |
  | Volcano | fire salamander |

- The level chests give the first egg of a family (base colour) on every level (§6): a newly opened world
  brings its first animal at once or a level later. All 22 families by about level 23 (~2.5 months at the §5
  pace): chicken 2, wolf 3, cow 4, sheep 5, pig 6, axolotl 7, horse 8, goat 9, cat 10, parrot 11, fox 12,
  camel 13, … Daily chests give the other colours (10 %, ~3 a month; 64 colours) — the long collection.
  One animal of each variant.
- A spawn egg hatches at once. Food: 5 icons, **−1 every 4 hours** of real time, never below 0. At 0 the
  animal sits by an empty bowl; it never gets sick, sad-faced, or leaves.
- Feeding: 1 matching food = +1; a pet treat (chests only) = +2 for any animal. Every family has a food
  with its own source and a present (owner 2026-12-17; full table `items.md` §9):

  | Family | Food | Present |
  |---|---|---|
  | chicken | any seeds | egg 1–2 + 50 % feather |
  | cow (incl. the mashroom colours) | wheat | milk (mashroom: porcini or chanterelle) |
  | sheep | wheat | 1 wool of its colour (2 with shears) |
  | pig | carrot, potato, beetroot | truffle |
  | horse | apple, wheat, carrot | apple 1–2 |
  | cat | raw cod, raw salmon | string 1–2 + 25 % feather |
  | wolf (the dog is `wolf_gray`, owned from the start) | raw meat, rotten flesh | bone 1–2 |
  | fox | sweet berries, shine berries | sweet berries 1–2 |
  | rabbit | carrot, dandelion | clover |
  | axolotl | tropical fish | clay 2 |
  | frog | slime ball | lily pad |
  | goat | wheat | milk + 10 % goat horn |
  | polar bear | raw cod, raw salmon | raw salmon |
  | parrot | any seeds | feather 1–2 |
  | panda | bamboo | bamboo 1–2 + 10 % slime ball |
  | camel | cactus | string 1–2 |
  | llama | wheat | 1 wool of its colour (2 with shears) |
  | fish | kelp | seagrass 1–2 + 20 % coral |
  | turtle | seagrass | turtle scute (5 → turtle shell) |
  | dolphin | raw cod, raw salmon | 25 % nautilus shell, 10 % pearl, else raw cod |
  | bee | any flower | honey + 50 % honeycomb |
  | fire salamander | twisted fungus | string 1–2 |

- **Fed up to full (the 5th icon) = a present** (above). Food drops only every 4 hours, so presents come
  a few times a day at most — no rush, no penalty for waiting. **Wool comes in 16 colours, one per sheep
  colour; there are no dyes** — a colour comes from owning that sheep.
- **Encyclopedia:** one card per animal family; it shows the colours found and where its egg comes from.
- The companion on the watchface: the dog or any hatched animal (its face art comes first).

## 13. Market (TARG) and emeralds

- Fixed prices, catalog tiers (GDD 07): **sell** common 1 emerald for 5, uncommon 1 for 2, rare 2 each,
  special 5 each; **buy** common 3 for 5, uncommon 3 for 2, rare 5 each, special 12 each. Mob loot, fish
  and animal presents sell as common except the few named rare or uncommon in `items.md` (pearl,
  nautilus shell, wander pearl, goat horn; coral, truffle, turtle scute). Every item's tier: `items.md`.
- Buyable: seeds, basic food (crops, raw meat and fish, bread, cooked fish, baked potato), logs, stone,
  cobblestone, glass, common flowers, the crafted house decorations, a fishing rod. Not buyable: spawn
  eggs, pet treats, outfits, mobs, worlds, gear, ores, gems, treasures, walk-only and golden decorations.
- Not sellable: spawn eggs, trophies, all gear (tools, weapons, armour), and items a recipe makes
  several of at once (planks, sticks, torches, bowls, paper, bone meal, arrows, gust balls, cookies,
  carpets, firework rockets, seeds).
- No profitable buy–craft–sell loop (validated by a content check).

## 14. Quests (ZADANIA) and trophies (TROFEA)

- Board with up to 3 active quests, no deadlines, swap any time without cost; a new one appears when one
  is claimed. A finite list, growing with level. **At least half are learning quests** ("finish 5 counting
  rounds", "learn the half hours"…).
- Reward of each quest: **a trophy + 10 XP + emeralds** (small 5, medium 10, big 20); a daily quest (one
  gentle "DZIŚ" row: no penalty, no streak, no trophy of its own) **5 XP + 5 emeralds** (owner 2026-12-17:
  quest XP lowered so quests add ~15 % to the §5 pace; list and pace: `docs/content/quests.md`).
- **Trophy colour = the quest's kind:**

  | Kind | Colour |
  |---|---|
  | Learning (Academy, skill games) | blue |
  | Gathering (mine, chopping, fishing, farm, walk) | copper |
  | Animals (feeding, presents, hatching) | green |
  | Adventure (mobs) | silver |
  | Building (house, crafting) | gold |

- **Special trophies** (diamond, with stars) for the hardest quests: e.g. 100 learning rounds, every mob
  defeated, every animal family hatched, a full house with a tower, all worlds open; the first day of
  each trip find (10 000, 15 000, 20 000 steps).

## 15. Hero looks (BOHATER)

- **Free, any time:** hair colour (brown, blonde, black, red, pink), skin tone (light, medium, dark),
  freckles on/off.
- **Outfits by level** (§5; reference `art/reference/boards/hero-outfits-motion.png`): Explorer (start),
  Adventurer, Farmer, Builder, Miner, Jungle, Winter, Creative; accessories Cap, Goggles.
- The outfit is the base; armour (ZBROJA) is drawn over it, as now.

## 16. Play time

Unchanged (GDD 05): everything in the game and the fights on the left screen use play time. Going in and
out of the house, the watchface itself, the furnace cooking and crops growing in the background never do.

## 17. Save additions (state v4)

`food {n, at}`, `home {parts, decor, inside, since}`, `face {left_mob, world, companion}`,
`mobs {next_at, defeated{id:n}}`, `animals [{variant, food, at}]`, `farm [{crop, planted_at}]`,
`furnace {input, n, fuel, started_at, done}`, `walk {day, credited}`, `daily_chest {day, waiting}`,
`level_chests [{level, contents}]`, `quests {active, progress, claimed}`, `trophies {ids}`,
`looks {hair, skin, freckles, outfit, accessory}`, `weapon`, `academy {rounds{game:n}, levels}`.
v3 saves migrate with full food, the starter cabin and no animals.

## 18. Build order (each screen done on its own, with the owner)

1. ✅ `rules.lua` + the new XP curve + worlds by level + level chests recorded for each new level (done
   2026-12-17; testing builds still open every world). Opening chests and the daily chest come with SKRZYNIA.
2. AKADEMIA: the first four games (counting, clock, patterns, reading) — the main XP source.
3. Right screen: the house on the face, resting, the food drumsticks working.
4. DOM: building from prefab parts.
5. Left screen: mobs, weapons in the hand, fights, loot; ŚWIATY.
6. DRWAL (chopping), ŁOWISKO (fishing), then PIEC and food recipes.
7. FARMA.
8. ZWIERZAKI (eggs from chests, feeding, presents, companion choice).
9. Walk finds.
10. TARG and emeralds.
11. ZADANIA and TROFEA.
12. BOHATER: looks and outfits.

The order can change on the owner's word; the rules above do not depend on it.

## 19. Screen references

Owner boards in `art/reference/boards/` (style and layout reference; every screen is designed one by one
with the owner): `screen-library-v1.5.png`, `screen-library-core.png`, `screen-library-extended.png`,
`screen-library-early.png`, `ui-kit-fx.png`, `hero-outfits-motion.png`, `animal-families.png`,
`pets-and-animals.png`.

## 20. Where the numbers come from

They are design choices, derived from three anchors rather than measured — that is why they are fixed and
only the owner changes them:
- **The play-time gate** (GDD 05: 5 minutes of play, then a 55-minute break): one fight every 20 minutes
  means two or three in a play window, never a fight-only session.
- **The day:** about 14 waking hours, so −1 food every 3 hours empties about four drumsticks a day; a
  10-hour night at +1 every 2 hours refills five; the house at +1 every 20 minutes refills one session's
  worth during one break. Animals at −1 every 4 hours give about one present each a day if fed.
- **The child's pace:** ~120 XP a day (four sessions, mostly learning) and the 35 × L curve put a new
  world about every one to two weeks — the main reason to come back and learn. A child's step is about
  45 cm: 1 000 steps ≈ 450 m; 10 000 ≈ 4.5 km, 15 000 ≈ 7 km, 20 000 ≈ 9 km — a walk, a trip, a long trip.
  The owner's aim: walks motivate longer outings, whose rewards are out of reach on an ordinary day. How
  the band counts a child's steps is unverified on the band. Block-game references: furnace 10 s an item
  (ours 3 s), coal smelts 8; tool, weapon and rod durabilities are the block game's (gold doubled), checked
  against this pace by `tools/durability_sim.py` (`items.md` §23).
