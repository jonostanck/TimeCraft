# TimeCraft — items and game elements (list of record)

Status: **list of record, revision 2 (item audit, 2026-12-17).** It supersedes the handoff catalog
(`docs/TimeCraft_Claude_Handoff/content/catalog.json` / `catalog.csv`) as the list of items, recipes and
prices; the catalog stays a source of art briefs only. Anything not listed here is not in the game (see
"Dropped from the handoff catalog"). The owner's decisions of 2026-12-17 (the 23 points of the item
review) are applied throughout; where they live is in §1. `docs/GAME_RULES.md` agrees with this file and
points here for the full lists; the change is recorded in ADR 0009 ("Item audit decisions, 2026-12-17").

Rules every row follows (GAME_RULES §1): **every item has a use** (recipe, food, fuel, animal food, tool,
weapon, decoration, house part) **or a market price, and an encyclopedia card**. Names follow
`docs/content/ip-safe-renames.md` (revision 3 at its top): common words stay common words (iron, wheat,
sheep, torch); the block game's own coined names never appear, in English or in its Polish translation.

## 0. How to read the tables

- **id** — stable code id (IP-safe). **PL / EN** — player names (locale files hold the final text; a
  name is upper-cased by the bitmap font).
- **Tier** — market tier and price (GAME_RULES §13). Prices are in emeralds, in lots:

  | Tier | The child sells | The child buys (only rows marked Buy ✓) |
  |---|---|---|
  | **C** common | 5 items → 1 emerald | 5 items for 3 emeralds |
  | **U** uncommon | 2 items → 1 emerald | 2 items for 3 emeralds (a single item: 2) |
  | **R** rare | 1 item → 2 emeralds | 1 item for 5 emeralds |
  | **S** special | 1 item → 5 emeralds | 1 item for 12 emeralds |
  | **—** | never sold to the market (gear, eggs, trophies, bulk-made intermediates; §21) | |

- **Buy ✓** — TARG sells it (from the moment the item's world is open).
- **Card** — every row is one encyclopedia card (ENCYKL.): picture, name, where from, what for, one true
  fact. For invented things the fact is about the nearest real thing (named in the row where needed).
  Animals have **one card per family** (variants are a colour gallery on it; the card says where the
  family's egg comes from); mobs and worlds one card each.
- Rarity inside a source uses the GDD 06 weights **C 65 % / U 22 % / R 10 % / S 3 %** unless a row says
  otherwise.

---

## 1. The owner's 23 points (2026-12-17) — where each is resolved

| # | Decision | Here |
|---:|---|---|
| — | Walk finds far too few | §7: world tables, four rarity tiers, ~70 different finds |
| — | Every animal gives something; mobs give loot | §9 (22 families), §11 |
| — | Workshop and furnace far too few | §20: **130 STWÓRZ + 17 PIEC recipes** (was ~41 incl. armour) |
| 1 | Stale witch loot | sugar from sugar cane and honey; cake and honey real recipes/presents; glowrock dust from the Never (§3, §6, §14) |
| 2 | Only selected mobs drop raw meat / feathers | Zombie, Sandman: raw meat 10 %; Frostray 20 %, Zephyr 30 %: feather (§11) |
| 3 | Emeralds rare in the mine | emerald ore only in Stone Caverns and Snowy Taiga, ≈ 1 block in 250 (§3) |
| 4 | All smelting in PIEC | ingots, glass, brick, stone, charcoal, cooked food — PIEC only (§20) |
| 5 | No logs in the mine | logs only from DRWAL (§4); mine fallback = dirt, stone, gravel |
| 6 | `redstone` renamed | id `red_dust` (Red Dust / Czerwony pył) (§3; renames rev. 3) |
| 7 | New names into the renames doc | ip-safe-renames revision 3 |
| 8 | Gathering grid size | left open (reference boards decide); code today 4 × 3 for the mine (§25) |
| 9 | Glowrock dust | Never mine (glowrock, U) and Never walks; lamps and the glow lamps house part (§3, §18, §19) |
| 10 | Neverite simplified | Ancient Ore → PIEC → Neverite Ingot, no gold, no scrap (§3, §13) |
| 11–12 | Gold and copper full lines | 7 tiers × 5 tools + 7 armour sets; copper also lanterns, lightning rod, copper roof, spyglass (§15–§17) |
| 13 | Shears | a sheep's or llama's present is 2 wool instead of 1 with shears in the bag (§9) |
| 14 | Saplings and leaves | removed as items; leaves are DRWAL cells that drop finds (§4) |
| 15 | Animal food sources; LAS renamed | seagrass by fishing, cactus by DRWAL in the desert, mushrooms on walks and in the caverns, shine berries by FARMA and walks, pet treats in chests; tile **DRWAL / CHOPPING** (§4, §9) |
| 16 | Every family a present | §9 |
| 17 | Per-world flowers, IP-safe | 30 flowers + 3 cave fungi, real plant names (§8) |
| 18 | Every world its own materials | §2 (Endless included) |
| 19 | Three meats | beef, porkchop, chicken, raw and cooked (§14) |
| 20 | 16 wool colours by the sheep, no dyes | §10 |
| 21 | One card per animal | one card per family, egg on it (§0) |
| 22 | House costs and decorations | §18, §19; unique decorations repeat as duplicates that sell |
| 23 | Durability | simulated (`tools/durability_sim.py`); the block game's numbers, gold doubled (§23) |

## 2. Worlds and their materials (the world pool)

Chests and trip finds that give "a common / uncommon / rare material of the current world" draw from that
world's row (§22). Shared ores (all worlds): **U** coal, copper ore, iron ore, lapis lazuli; **R** gold
ore, red dust, diamond.

| World (lv) | Mine C | Mine U (+ shared) | Mine R (+ shared) | Mine S | DRWAL | Fishing extras | Walk extras | Flowers (common / rare) |
|---|---|---|---|---|---|---|---|---|
| Plains (1) | dirt, grass block, stone, cobblestone, gravel, clay, sand | — | fossil | old coin, silver button, small bell | oak; leaves → stick, apple | lily pad | apple | dandelion, poppy / sunflower |
| Forest (3) | dirt, stone, cobblestone, gravel, mossy cobblestone | — | amber | wooden talisman, ancient pine cone, green brooch | oak, birch; leaves → stick, apple | lily pad | apple, sweet berries | lily of the valley, cornflower / peony |
| Stone Caverns (5) | stone, cobblestone, deepstone, granite, diorite, andesite, tuff, calcite, gravel | amethyst | emerald ore | golden crown, crystal compass, old key, fossilized shell, fossilized leaf | dark oak (old mine props); fungus cells → porcini, chanterelle | (underground lake) | coal | porcini, chanterelle / glow mushroom |
| Lush Caves (7) | moss block, clay, dripstone, stone, cobblestone, mossy cobblestone | amethyst | malachite | glass butterfly, crystal flower | oak (azalea trees); vines → shine berries | tropical fish, lily pad | shine berries | azalea, hanging bloom / droopleaf |
| Snowy Taiga (9) | snow block, ice, packed ice, stone, cobblestone, gravel | blue ice | moonstone, emerald ore | snow globe, ice amulet, silver star | spruce; bushes → sweet berries | — | snowball, sweet berries | snowdrop, snowberry / edelweiss |
| Jungle (11) | mud, dirt, clay, stone, cobblestone, mossy cobblestone | — | jade | jade figurine, tropical amulet, golden mask | jungle, bamboo; leaves → stick, cocoa beans | tropical fish, lily pad | cocoa beans, bamboo, sugar cane | orchid, hibiscus / rafflesia |
| Desert (13) | sand, red sand, sandstone, terracotta, stone | — | tiger eye, pottery shard | clay jug, golden scarab, ancient tablet | acacia, cactus; dead bush → stick | — | cactus | cactus flower, aloe / queen of the night |
| Ocean (15) | sand, gravel, clay, stone | prismstone | black pearl | sunken crown, pearl brooch, sea compass, bottled map | mangrove | tropical fish, pufferfish, coral, pearl, nautilus shell | kelp (for the stick), sugar cane | sea pink, sea holly / sea daffodil |
| Cherry Grove (17) | dirt, grass block, stone, cobblestone, calcite, gravel | — | rose quartz | pink brooch, cherry medallion | cherry; leaves → stick, honeycomb | lily pad | honeycomb | pink petals, cherry blossom / wisteria |
| Volcano — the Never (20) | cinder stone, basalt, spirit sand, gravel | volcanic quartz, glowrock | fire opal | quartz watch, fire medallion, obsidian figurine; **ancient ore** | crimson stem, twisted stem; caps → twisted fungus | (underground lake) | glowrock dust, twisted fungus | fire lily, fireweed / bird of paradise |
| Starfall Isles — the Endless (24) | endless stone, stone, gravel | obsidian | meteorite | crystal star, star map | purpura; leaves → purpura fruit, stick | pearl | purpura fruit | star of Bethlehem, moonflower / purpura flower |

The underground worlds stay underground (no sky, no sun): Stone Caverns' DRWAL cells are old timber
props and giant fungi, the Never's are giant crimson and twisted stems (owner, point 15: the chopping
screen may show fungus stems; the Never watchface scene keeps its "no mushrooms" brief).

## 3. Mine (KOPALNIA)

- One table per world (§2). Tiers by GDD 06 weights; inside a tier the weights below (shared ores: coal
  3, copper 2, iron 2, lapis 1; gold 3, red dust 3, diamond 2; world gems 2; emerald ore 0.5).
- A block can **drop more than one** item (column Drops; the block game's numbers, smaller).
- **No logs** in the mine (point 5); fallback blocks (never trap the child): dirt, stone, gravel.
- **Emerald ore** (point 3): only Stone Caverns and Snowy Taiga (the mountains), weight 0.5 inside the
  rare tier = ≈ 0.4 % of blocks, about one every 6 mining sessions there. Breaking it puts **1 emerald**
  in the wallet (as the block game's ore drops an emerald). No `refine_emerald` recipe, no emerald per
  first find (the provisional FIND_REWARD ends). Market and quests stay the main sources.
- Tool column: kind, HP (hits with a power-1 tool), lowest tool tier.

### 3a. Blocks

| id | PL | EN | Worlds | Tier | Tool / HP / min | Drops | Use | Buy | Card |
|---|---|---|---|---|---|---|---|---|---|
| `dirt` | Ziemia | Dirt | plains, forest, jungle, cherry | C | shovel 1 hand | 1 | flower boxes, garden | | ✓ |
| `grass_block` | Trawa | Grass Block | plains, cherry | C | shovel 1 hand | 1 | garden | | ✓ |
| `gravel` | Żwir | Gravel | most worlds | C | shovel 1 hand | 1 + 10 % flint | sells | | ✓ |
| `sand` | Piasek | Sand | plains, desert, ocean | C | shovel 1 hand | 1 | PIEC → glass; pond | | ✓ |
| `red_sand` | Czerwony piasek | Red Sand | desert | C | shovel 1 hand | 1 | PIEC → glass | | ✓ |
| `clay` | Glina | Clay | plains, lush, jungle, ocean | C | shovel 1 hand | 4 | PIEC → brick | | ✓ |
| `mud` | Błoto | Mud | jungle | C | shovel 1 hand | 1 | sells | | ✓ |
| `moss_block` | Mech | Moss Block | lush | C | shovel 1 hand | 1 | sells | | ✓ |
| `snow_block` | Blok śniegu | Snow Block | snow | C | shovel 1 hand | 1 | 1 → 4 snowballs; snowy yard | | ✓ |
| `spirit_sand` | Piasek duchów | Spirit Sand | never | C | shovel 1 hand | 1 | sells | | ✓ (real: volcanic ash sand) |
| `stone` | Kamień | Stone | all | C | pickaxe 2 wood | 1 | stone bricks, house | ✓ | ✓ |
| `cobblestone` | Bruk | Cobblestone | most worlds | C | pickaxe 2 wood | 1 | stone tools/armour, furnace, PIEC → stone, house, repair | ✓ | ✓ |
| `mossy_cobblestone` | Omszały bruk | Mossy Cobblestone | forest, lush, jungle | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `granite` | Granit | Granite | caverns | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `diorite` | Dioryt | Diorite | caverns | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `andesite` | Andezyt | Andesite | caverns | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `deepstone` | Kamień głębinowy | Deepstone | caverns | C | pickaxe 2 wood | 1 | sells | | ✓ (real: slate) |
| `tuff` | Tuf | Tuff | caverns | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `calcite` | Kalcyt | Calcite | caverns, cherry | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `dripstone` | Naciek | Dripstone | lush | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `ice` | Lód | Ice | snow | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `packed_ice` | Ubity lód | Packed Ice | snow | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `sandstone` | Piaskowiec | Sandstone | desert | C | pickaxe 2 wood | 1 | sandstone walls | | ✓ |
| `terracotta` | Terakota | Terracotta | desert | C | pickaxe 2 wood | 1 | sells | | ✓ |
| `cinder_stone` | Kamień żużlowy | Cinder Stone | never | C | pickaxe 1 wood | 1 | sells | | ✓ (real: scoria) |
| `basalt` | Bazalt | Basalt | never | C | pickaxe 2 wood | 1 | quartz walls | | ✓ |
| `endless_stone` | Kamień Bezkresu | Endless Stone | endless | C | pickaxe 2 wood | 1 | endless walls, star tower | | ✓ (real: moon rock) |
| `coal` | Węgiel | Coal | all | U | pickaxe 3 wood | 1 | fuel (8), torches | | ✓ |
| `copper_ore` | Ruda miedzi | Copper Ore | all | U | pickaxe 3 stone | 2 | PIEC → copper ingot | | ✓ |
| `iron_ore` | Ruda żelaza | Iron Ore | all | U | pickaxe 3 stone | 1 | PIEC → iron ingot | | ✓ |
| `lapis_lazuli` | Lapis lazuli | Lapis Lazuli | all | U | pickaxe 3 stone | 2 | blue windows; sells | | ✓ |
| `amethyst` | Ametyst | Amethyst | caverns, lush | U | pickaxe 3 stone | 2 | spyglass; shelf | | ✓ |
| `blue_ice` | Niebieski lód | Blue Ice | snow | U | pickaxe 3 stone | 1 | sells | | ✓ |
| `prismstone` | Pryzmit | Prismstone | ocean | U | pickaxe 3 stone | 1 | sea lantern, prismstone walls | | ✓ (real: sea-glass and shells) |
| `volcanic_quartz` | Kwarc wulkaniczny | Volcanic Quartz | never | U | pickaxe 3 wood | 1 | quartz walls | | ✓ |
| `glowrock` | Jasnoskał | Glowrock | never | U | pickaxe 2 hand | 2–4 `glowrock_dust` | → lamps | | ✓ (real: glowing minerals) |
| `obsidian` | Obsydian | Obsidian | endless | U | pickaxe 3 diamond | 1 | star tower | | ✓ |
| `gold_ore` | Ruda złota | Gold Ore | all | R | pickaxe 3 iron | 1 | PIEC → gold ingot | | ✓ |
| `red_dust` (code `redstone`) | Czerwony pył | Red Dust | all | R | pickaxe 3 iron | 4 | clock, compass, glowrock lamp, glow lamps | | ✓ (real: cinnabar) |
| `diamond` | Diament | Diamond | all | R | pickaxe 3 iron | 1 | diamond gear, repair | | ✓ |
| `emerald_ore` | Ruda szmaragdu | Emerald Ore | caverns, snow (0.4 %) | R | pickaxe 3 iron | 1 emerald → wallet | — | | ✓ |
| `ancient_ore` | Pradawna ruda | Ancient Ore | never (S, weight 1 of 4) | S | pickaxe 3 diamond | 1 | PIEC → neverite ingot | | ✓ (real: meteoric iron) |

The block appears as its own picture in the grid; the bag holds the drop (`glowrock` → glowrock dust,
`emerald_ore` → the wallet, `clay` → 4 clay, `red_dust` → 4 red dust).

### 3b. World gems and finds (rare, R)

All sell (1 → 2 emeralds) and can stand on the WNĘTRZE shelf (their bag icon).

| id | PL | EN | World | Also |
|---|---|---|---|---|
| `fossil` | Skamieniałość | Fossil | plains | walk R |
| `amber` | Bursztyn | Amber | forest | walk R |
| `malachite` | Malachit | Malachite | lush | walk R |
| `moonstone` | Kamień księżycowy | Moonstone | snow | walk R |
| `jade` | Jadeit | Jade | jungle | walk R |
| `tiger_eye` | Tygrysie oko | Tiger's Eye | desert | walk R |
| `pottery_shard` | Odłamek ceramiki | Pottery Shard | desert | walk R; 4 → decorated pot |
| `black_pearl` | Czarna perła | Black Pearl | ocean | walk R |
| `rose_quartz` | Różowy kwarc | Rose Quartz | cherry | walk R |
| `fire_opal` | Opal ognisty | Fire Opal | never | walk R |
| `meteorite` | Meteoryt | Meteorite | endless | walk R |

### 3c. Treasures (special, S)

Shovel, HP 1, by hand. Sell 1 → 5 emeralds; every treasure can stand on the shelf. Also the fishing
treasure of non-ocean worlds (§5) and the walk S roll (§7).

| World | Treasures (id — PL / EN) |
|---|---|
| plains | `old_coin` Stara moneta / Old Coin; `silver_button` Srebrny guzik / Silver Button; `small_bell` Mały dzwonek / Small Bell |
| forest | `wooden_talisman` Drewniany talizman / Wooden Talisman; `ancient_pine_cone` Starożytna szyszka / Ancient Pine Cone; `green_brooch` Zielona broszka / Green Brooch |
| caverns | `golden_crown` Złota korona / Golden Crown; `crystal_compass` Kryształowy kompas / Crystal Compass; `old_key` Stary klucz / Old Key; `fossilized_shell` Skamieniała muszla / Fossilized Shell; `fossilized_leaf` Skamieniały liść / Fossilized Leaf |
| lush | `glass_butterfly` Szklany motyl / Glass Butterfly; `crystal_flower` Kryształowy kwiat / Crystal Flower |
| snow | `snow_globe` Śnieżna kula / Snow Globe; `ice_amulet` Lodowy amulet / Ice Amulet; `silver_star` Srebrna gwiazdka / Silver Star |
| jungle | `jade_figurine` Jadeitowa figurka / Jade Figurine; `tropical_amulet` Tropikalny amulet / Tropical Amulet; `golden_mask` Złota maska / Golden Mask |
| desert | `clay_jug` Gliniany dzban / Clay Jug; `golden_scarab` Złoty skarabeusz / Golden Scarab; `ancient_tablet` Starożytna tabliczka / Ancient Tablet |
| ocean | `sunken_crown` Zatopiona korona / Sunken Crown; `pearl_brooch` Perłowa broszka / Pearl Brooch; `sea_compass` Morski kompas / Sea Compass; `bottled_map` Butelka z mapą / Bottled Map |
| cherry | `pink_brooch` Różowa broszka / Pink Brooch; `cherry_medallion` Wiśniowy medalion / Cherry Medallion |
| never | `quartz_watch` Kwarcowy zegarek / Quartz Watch; `fire_medallion` Ognisty medalion / Fire Medallion; `obsidian_figurine` Obsydianowa figurka / Obsidian Figurine |
| endless | `crystal_star` Kryształowa gwiazda / Crystal Star; `star_map` Mapa gwiazd / Star Map |

## 4. DRWAL (chopping; was LAS)

**Tile name: DRWAL (PL) / CHOPPING (EN)**, code id `chop` (was `woods`). The axe screen is not only a
forest: desert cacti, jungle bamboo, cave props, Never stems. Same grid rules as the mine (tap a cell,
the right tool takes fewer hits, the tool wears 1 per hit, the find goes into the bag).

- **Log cells** (HP 2 and axe, as `oak_log` in today's mine: a wooden or stone axe 2 taps, iron and better 1,
  the hand 4): give 1 log of the world's wood.
- **Leaf / bush / cap / vine cells** (1 tap, by hand, no wear): drop the world's extras (§2), else
  nothing: stick 30 %, apple 10 % (oak only), cocoa beans 20 % (jungle), sweet berries 1–2 (snow
  bushes, every bush), shine berries 1–2 (lush vines 40 %), honeycomb 5 % (cherry: a wild bee nest),
  twisted fungus 25 % (twisted caps), purpura fruit 20 % (endless), porcini / chanterelle 1 (cavern
  fungus cells, every cell).
- **Bamboo** (jungle, 1 tap, hand or axe): bamboo 1–2. **Cactus** (desert, axe, HP 1): cactus 1.
  **Dead bush** (desert, hand): stick 1–2.
- Cells: 60 % logs, 40 % the others (sim §23).

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `oak_log` | Dębowa kłoda | Oak Log | plains, forest, lush | 1 → 4 oak planks; PIEC → charcoal; fuel 2; house | C | ✓ | ✓ |
| `birch_log` | Brzozowa kłoda | Birch Log | forest | as oak | C | ✓ | ✓ |
| `spruce_log` | Świerkowa kłoda | Spruce Log | snow | as oak | C | ✓ | ✓ |
| `jungle_log` | Tropikalna kłoda | Jungle Log | jungle | as oak | C | ✓ | ✓ |
| `acacia_log` | Akacjowa kłoda | Acacia Log | desert | as oak | C | ✓ | ✓ |
| `dark_oak_log` | Kłoda ciemnego dębu | Dark Oak Log | caverns | as oak | C | ✓ | ✓ |
| `mangrove_log` | Namorzynowa kłoda | Mangrove Log | ocean | as oak | C | ✓ | ✓ |
| `cherry_log` | Wiśniowa kłoda | Cherry Log | cherry | as oak | C | ✓ | ✓ |
| `crimson_stem` | Szkarłatny trzon | Crimson Stem | never | as oak | C | ✓ | ✓ (real: giant fungi) |
| `twisted_stem` | Wykrzywiony trzon | Twisted Stem | never | as oak | C | ✓ | ✓ (real: giant fungi) |
| `purpura_log` | Kłoda purpury | Purpura Log | endless | as oak | C | ✓ | ✓ (real: purple heartwood) |
| `<wood>_planks` (11: oak, birch, spruce, jungle, acacia, dark_oak, mangrove, cherry, crimson, twisted, purpura) | Dębowe / Brzozowe / Świerkowe / Tropikalne / Akacjowe deski, Deski z ciemnego dębu, Namorzynowe / Wiśniowe / Szkarłatne / Wykrzywione deski, Deski z purpury | Oak … Purpura Planks | STWÓRZ: 1 log → 4 | **any planks** = "planks" in every recipe (sticks, wooden gear, bowls, chest, boat…); a named wood only where a part says so (doors, roofs); fuel 1; repair of wooden gear | — | | ✓ |
| `stick` | Patyk | Stick | STWÓRZ 2 planks → 4, 2 bamboo → 1; leaves 30 %; dead bush; walk C; fishing junk | tools, weapons, torches, arrows, rod, fence, painting, banner | — | | ✓ |
| `apple` | Jabłko | Apple | oak leaves 10 %; walk C (plains, forest); horse present; chests | food +1; horse food; golden apple | C | ✓ | ✓ |
| `bamboo` | Bambus | Bamboo | jungle DRWAL; walk U (jungle); panda present | panda food; 2 → 1 stick; bamboo fence | C | | ✓ |
| `cactus` | Kaktus | Cactus | desert DRWAL; walk U (desert) | camel food; potted cactus | C | | ✓ |
| `cocoa_beans` | Ziarna kakao | Cocoa Beans | jungle leaves 20 %; walk U (jungle) | cookies | C | | ✓ |
| `sweet_berries` | Słodkie jagody | Sweet Berries | snow bushes; walk U (forest, snow); fox present | food +1; fox food | C | | ✓ |
| `shine_berries` | Lśniące jagody | Shine Berries | lush vines; FARMA (from lv 7); walk U (lush) | food +1; fox food | C | | ✓ (real: glow-worms in caves) |
| `twisted_fungus` | Wykrzywiony grzyb | Twisted Fungus | twisted caps 25 %; walk U (never) | fire salamander food | C | | ✓ |
| `purpura_fruit` | Owoc purpury | Purpura Fruit | purpura leaves 20 %; walk U (endless) | food +1; PIEC → purpura block | C | | ✓ (real: dragon fruit) |

Leaves and saplings are **not items** (point 14): there is no tree planting.

## 5. Fishing (ŁOWISKO)

The rod is needed (a free `fishing_rod` at level 2), it wears 1 per catch. Each catch: **fish
80 %, plants and junk 13 %, treasure 7 %** (the block game: 85 / 10 / 5).

- **Fish:** cod 50, salmon 35 everywhere (caves and the Never: an underground lake, cod and salmon only);
  tropical fish 15 in lush, jungle, ocean; pufferfish 10 in the ocean.
- **Plants and junk:** kelp 40, seagrass 30, lily pad 15 (fresh water: plains, forest, lush, jungle,
  cherry; elsewhere kelp), stick 5, string 5, old boot 5.
- **Treasure:** ocean — coral 40, pearl 30, nautilus shell 30 (pearl ≈ 2 % of catches); Endless — pearl;
  other worlds — one treasure of that world (§3c).

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `raw_cod` | Surowy dorsz | Raw Cod | fishing; polar bear, dolphin presents | food +1; PIEC → cooked cod; cat, polar bear, dolphin food | C | ✓ | ✓ |
| `raw_salmon` | Surowy łosoś | Raw Salmon | fishing; polar bear present | as cod | C | ✓ | ✓ |
| `tropical_fish` | Ryba tropikalna | Tropical Fish | fishing (lush, jungle, ocean) | axolotl food | C | | ✓ |
| `pufferfish` | Rozdymka | Pufferfish | fishing (ocean) | sells (not food: poisonous — the card's fact) | C | | ✓ |
| `kelp` | Wodorost | Kelp | fishing; walk C by water (ocean) | fish-family food; PIEC → dried kelp | C | | ✓ |
| `seagrass` | Trawa morska | Seagrass | fishing; fish-family present | turtle food | C | | ✓ |
| `lily_pad` | Lilia wodna | Lily Pad | fishing (fresh water); frog present | pond | C | | ✓ |
| `old_boot` | Stary but | Old Boot | fishing junk | sells | C | | ✓ |
| `coral` | Koral | Coral | fishing (ocean); fish-family present 20 % | coral vase | U | | ✓ |
| `pearl` | Perła | Pearl | fishing (ocean, endless); dolphin present 10 % | sea lantern; shelf | R | | ✓ |
| `nautilus_shell` | Muszla łodzika | Nautilus Shell | fishing (ocean); Sunken 3 %; dolphin present 25 % | shelf; sells | R | | ✓ |

## 6. Farm (FARMA)

4 plots at level 3 (5 wheat seeds given), 6 at level 12. Plant 1 seed (or 1 carrot, potato, sugar cane,
shine berry). Grows in real time in 3 stages, never withers. Bone meal: ready at once. **A hoe in the
bag: +1 crop per harvested plot** (the hoe wears 1 per harvest).

| Crop | Plant | Grows | Harvest | Opens |
|---|---|---:|---|---|
| wheat | wheat seeds | 4 h | wheat 1 + seeds 1–2 | lv 3 |
| carrot | carrot | 5 h | carrot 2–3 | lv 3 |
| potato | potato | 5 h | potato 2–3 | lv 3 |
| beetroot | beetroot seeds | 6 h | beetroot 1 + seeds 1–2 | lv 3 |
| sugar cane | sugar cane | 6 h | sugar cane 2–3 | lv 3 |
| melon | melon seeds | 8 h | melon slice 3–5 | lv 3 |
| pumpkin | pumpkin seeds | 8 h | pumpkin 1 | lv 3 |
| shine berries | shine berries | 8 h | shine berries 2–3 | Lush Caves open (lv 7) |

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `wheat_seeds` | Nasiona pszenicy | Wheat Seeds | wheat harvest; walk C; chests | plant; chicken, parrot food | — | ✓ | ✓ |
| `beetroot_seeds` | Nasiona buraka | Beetroot Seeds | beetroot harvest; walk U | plant; chicken, parrot food | — | ✓ | ✓ |
| `melon_seeds` | Pestki arbuza | Melon Seeds | STWÓRZ 1 melon slice → 1; walk U | plant; chicken, parrot food | — | ✓ | ✓ |
| `pumpkin_seeds` | Pestki dyni | Pumpkin Seeds | STWÓRZ 1 pumpkin → 4; walk U | plant; chicken, parrot food | — | ✓ | ✓ |
| `wheat` | Pszenica | Wheat | harvest | bread, cookies, cake, hay bale; cow, sheep, goat, horse, llama food | C | ✓ | ✓ |
| `carrot` | Marchewka | Carrot | harvest; walk U; Zombie, Sandman 5 %; chests | food +1; plant; golden carrot; pig, rabbit, horse food | C | ✓ | ✓ |
| `potato` | Ziemniak | Potato | harvest; walk U; Zombie, Sandman 5 % | food +1; plant; PIEC → baked potato; pig food | C | ✓ | ✓ |
| `beetroot` | Burak | Beetroot | harvest | food +1; beetroot soup; pig food | C | ✓ | ✓ |
| `melon_slice` | Kawałek arbuza | Melon Slice | harvest | food +1; → melon seeds | C | ✓ | ✓ |
| `pumpkin` | Dynia | Pumpkin | harvest | pumpkin pie; jack o'lantern; snowy yard; → seeds | C | ✓ | ✓ |
| `sugar_cane` | Trzcina cukrowa | Sugar Cane | harvest; walk U (by water: jungle, ocean) | plant; sugar; paper | C | ✓ | ✓ |
| `bone_meal` | Mączka kostna | Bone Meal | STWÓRZ 1 bone → 3 | a plot ready at once; garden | — | | ✓ |

## 7. Walk (SPACER) finds and trips

Every **1 000 steps** today = 1 walk find, at most **10 a day** (unchanged). **A find = 1 common flower of
the current world** (one of its two, evenly; in Stone Caverns a mushroom) **+ 1 roll on the world's walk
table** with the tiers C 65 / U 22 / R 10 / S 3 (inside a tier evenly). 2 XP each (unchanged).

| Tier | Every world | World extras (§2) |
|---|---|---|
| **C** | stick (by the ocean: kelp), wheat seeds, flint, feather, bone, string | plains, forest: apple; caverns: coal; snow: snowball |
| **U** | carrot, potato, beetroot seeds, melon seeds, pumpkin seeds, raw beef, raw porkchop, raw chicken, egg, porcini, chanterelle | forest, snow: sweet berries; lush: shine berries; jungle: cocoa beans, bamboo, sugar cane; desert: cactus; ocean: sugar cane; cherry: honeycomb; never: glowrock dust, twisted fungus; endless: purpura fruit |
| **R** | clover (a four-leaf one) | the world's gem (§3b) |
| **S** | 1 emerald (into the wallet) | the world's treasure (§3c), 50 / 50 with the emerald |

The never and endless worlds have no meat, eggs or mushrooms on walks (nothing lives there to give them);
their U rolls use the world extras only.

**Trip finds** (unchanged; once a day each, they add up):

| Steps today | Find | XP |
|---:|---|---:|
| 10 000 | **Wycieczka:** 1 uncommon material of the world (§2) + **1 rare flower** of the world (walk-only, §8) | 50 |
| 15 000 | **Wyprawa:** 1 rare material of the world + 25 %: a new colour egg of an owned family | 100 |
| 20 000 | **Wielka wyprawa:** 2 rare materials + **1 walk-only decoration** (§18, in fixed order; after the eighth they repeat — the extra copies sell) | 150 |

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `flint` | Krzemień | Flint | walk C; gravel 10 % | arrows | C | | ✓ |
| `feather` | Pióro | Feather | walk C; chicken 50 %, parrot, cat 25 % presents; Frostray 20 %, Zephyr 30 % | arrows | C | | ✓ |
| `bone` | Kość | Bone | walk C; dog present; Skeleton, Frostray | bone meal | C | | ✓ |
| `string` | Nić | String | walk C; Spider; cat, camel, fire salamander presents; fishing junk | rod, bow, crossbow, candle, white wool (4) | C | | ✓ |
| `egg` | Jajko | Egg | chicken present; walk U | cake, pumpkin pie | C | | ✓ |
| `clover` | Koniczyna | Clover | walk R; rabbit present | counts as a flower (bee food, potted flower, flower boxes, garden) | U | | ✓ |
| `porcini` | Borowik | Porcini | walk U; caverns flower slot and fungus cells; mashroom present | mushroom stew | C | | ✓ (fact: pick mushrooms only with an adult) |
| `chanterelle` | Kurka | Chanterelle | as porcini | mushroom stew | C | | ✓ |
| `glow_mushroom` | Świecący grzyb | Glow Mushroom | caverns rare walk-only flower | potted flower; shelf | R | | ✓ (real bioluminescent fungi) |
| raw meats | see §14 | | walk U; Zombie, Sandman 10 % | | | | |

## 8. Flowers (33: two common and one rare per world)

Common flowers: one comes with every walk find (§7); they also sell in TARG. Rare ones come only from a
Wycieczka (10 000 steps). **Any flower** (and clover) feeds a bee and fits every "flower" input (potted
flower, flower boxes, garden). Real plant names only (point 17); the block game's coined names are not
used (spore blossom → Hanging Bloom, dripleaf → Droopleaf, chorus flower → Purpura Flower).

| World | Common 1 | Common 2 | Rare (walk-only) |
|---|---|---|---|
| plains | `dandelion` Mniszek / Dandelion | `poppy` Mak / Poppy | `sunflower` Słonecznik / Sunflower |
| forest | `lily_of_the_valley` Konwalia / Lily of the Valley | `cornflower` Chaber / Cornflower | `peony` Piwonia / Peony |
| caverns | `porcini` Borowik / Porcini | `chanterelle` Kurka / Chanterelle | `glow_mushroom` Świecący grzyb / Glow Mushroom |
| lush | `azalea` Azalia / Azalea | `hanging_bloom` Zwisający kwiat / Hanging Bloom | `droopleaf` Opadlist / Droopleaf |
| snow | `snowdrop` Przebiśnieg / Snowdrop | `snowberry` Śnieguliczka / Snowberry | `edelweiss` Szarotka / Edelweiss |
| jungle | `orchid` Storczyk / Orchid | `hibiscus` Hibiskus / Hibiscus | `rafflesia` Bukietnica / Rafflesia |
| desert | `cactus_flower` Kwiat kaktusa / Cactus Flower | `aloe` Aloes / Aloe | `queen_of_the_night` Królowa nocy / Queen of the Night |
| ocean | `sea_pink` Zawciąg / Sea Pink | `sea_holly` Mikołajek nadmorski / Sea Holly | `sea_daffodil` Pankracjum / Sea Daffodil |
| cherry | `pink_petals` Różowe płatki / Pink Petals | `cherry_blossom` Kwiat wiśni / Cherry Blossom | `wisteria` Glicynia / Wisteria |
| never | `fire_lily` Lilia ognista / Fire Lily | `fireweed` Wierzbówka / Fireweed | `bird_of_paradise` Strelicja / Bird of Paradise |
| endless | `star_of_bethlehem` Śniedek / Star of Bethlehem | `moonflower` Kwiat księżycowy / Moonflower | `purpura_flower` Kwiat purpury / Purpura Flower |

Tiers: common flowers **U** (Buy ✓), rare flowers **R** (not bought). Cavern fungi: porcini and
chanterelle C (food inputs), glow mushroom R. Dandelion also feeds rabbits.

## 9. Animals (ZWIERZAKI): families, food, presents

22 families, 86 colour variants (the catalog's 86; its two mooshroom pets are the cow's mashroom colours), **one encyclopedia
card per family** (point 21): the card shows the colours found, its world, its food, its present and
**where its egg comes from** (level chest: the level below; other colours: daily chests, Wyprawa).
Eggs hatch at once and are never items in the bag.

Egg levels follow GAME_RULES §6 (newest open world first, then table order) — computed: chicken 2, wolf
3, cow 4, sheep 5, pig 6, axolotl 7, horse 8, goat 9, cat 10, parrot 11, fox 12, camel 13, rabbit 14,
fish 15, frog 16, bee 17, polar bear 18, panda 19, fire salamander 20, llama 21, turtle 22, dolphin 23.

**The dog** is the variant `wolf_gray`, owned from the start (the level-3 wolf egg gives the next colour).
**Mashroom** (`mashroom_red`, `mashroom_brown`) are colours of the cow family.

Feeding: 1 matching food = +1 icon; a **pet treat** (`pet_treat`, from chests) = +2 icons for any animal.
Full (5th icon) = a present. Present amounts below are the block game's, kept small.

| Family | World | Egg lv | Variants (n) | Food | Present (full animal) |
|---|---|---:|---|---|---|
| chicken / kura | plains | 2 | white, brown, gray (3) | any seeds | egg 1–2 + 50 % feather |
| cow / krowa | plains | 4 | brown, black, spotted, mashroom red, mashroom brown (5) | wheat | milk 1 (mashroom colours: porcini or chanterelle 1–2) |
| sheep / owca | plains | 5 | 16 colours (16) | wheat | 1 wool **of its colour**; **with shears in the bag: 2** (shears wear 1) |
| pig / świnia | plains | 6 | pink, spotted (2) | carrot, potato, beetroot | truffle 1 (pigs sniff out truffles) |
| horse / koń | plains | 8 | white, brown, black, spotted (4) | apple, wheat, carrot | apple 1–2 |
| cat / kot | plains | 10 | ginger, black, white, gray, tabby, siamese, calico (7) | raw cod, raw salmon | string 1–2 + 25 % feather (the morning gift) |
| wolf / wilk (dogs) | forest | 3 | gray (the dog), white, black, brown, spotted (5) | raw beef, porkchop, chicken, rotten flesh | bone 1–2 |
| fox / lis | forest | 12 | ginger, snowy (2) | sweet berries, shine berries | sweet berries 1–2 |
| rabbit / królik | forest | 14 | white, brown, black, gold, spotted (5) | carrot, dandelion | clover 1 |
| axolotl / aksolotl | lush | 7 | pink, brown, gold, cyan, blue (5) | tropical fish | clay 2 (from its muddy lake bed) |
| frog / żaba | lush | 16 | green, orange, white (3) | slime ball | lily pad 1 |
| goat / koza | snow | 9 | white (1) | wheat | milk 1 + 10 % goat horn |
| polar bear / niedźwiedź polarny | snow | 18 | white (1) | raw cod, raw salmon | raw salmon 1 |
| parrot / papuga | jungle | 11 | red, blue, green, yellow, gray (5) | any seeds | feather 1–2 |
| panda | jungle | 19 | normal, brown, playful (3) | bamboo | bamboo 1–2 + 10 % slime ball (the sneeze) |
| camel / wielbłąd | desert | 13 | sand (1) | cactus | string 1–2 (shed camel hair, spun) |
| llama / lama | desert | 21 | white, brown, gray (3) | wheat | 1 wool of its colour (white, brown, gray); with shears 2 |
| fish / ryby | ocean | 15 | tropical ×8, cod, salmon, pufferfish (11) | kelp | seagrass 1–2 + 20 % coral |
| turtle / żółw | ocean | 22 | green (1) | seagrass | turtle scute 1 |
| dolphin / delfin | ocean | 23 | gray (1) | raw cod, raw salmon | 25 % nautilus shell, 10 % pearl, else raw cod 1 |
| bee / pszczoła | cherry | 17 | gold (1) | any flower, clover | honey 1 + 50 % honeycomb |
| fire salamander / salamandra plamista | never | 20 | black-yellow (1) | twisted fungus | string 1–2 |

## 10. Animal presents (products)

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `milk` | Mleko | Milk | cow, goat | food +1; cake | C | | ✓ |
| `honey` | Miód | Honey | bee | food +2; 1 → 3 sugar | C | | ✓ |
| `honeycomb` | Plaster miodu | Honeycomb | bee 50 %; cherry leaves 5 %; walk U (cherry) | candle | C | | ✓ |
| `truffle` | Trufla | Truffle | pig | counts as a mushroom in mushroom stew; sells | U | | ✓ |
| `goat_horn` | Kozi róg | Goat Horn | goat 10 % | wall decoration | R | | ✓ |
| `turtle_scute` | Tarczka żółwia | Turtle Scute | turtle | 5 → turtle shell | U | | ✓ |
| `<colour>_wool` (16) | Biała, Pomarańczowa, Karmazynowa, Jasnoniebieska, Żółta, Limonkowa, Różowa, Szara, Jasnoszara, Turkusowa, Fioletowa, Niebieska, Brązowa, Zielona, Czerwona, Czarna wełna | White, Orange, Magenta, Light Blue, Yellow, Lime, Pink, Gray, Light Gray, Cyan, Purple, Blue, Brown, Green, Red, Black Wool | sheep of that colour (llama: white, brown, gray); white also STWÓRZ 4 string → 1 | bed, carpet, banner (all in the wool's colour); painting (any) | C | | ✓ (one card for wool; colours on it) |
| (egg, feather, bone, string, clover, apple, sweet berries, bamboo, slime ball, clay, lily pad, seagrass, coral, raw cod, raw salmon, nautilus shell, pearl, porcini, chanterelle) | | | see their sections | | | | |

**There are no dyes** (point 20): a colour comes only from a sheep (or llama) of that colour; that is why
the daily chests' colour eggs matter.

## 11. Mobs (left screen) and their loot

Health unchanged (GAME_RULES §5). Loot adds raw meat and feathers to **selected** mobs only (point 2).

| id | PL | EN | World lv | Mob lv | Health | Loot |
|---|---|---|---:|---:|---:|---|
| `zombie` | Zombie | Zombie | plains 1 | 2 | 6 | rotten flesh 1–2; **10 % raw meat** (beef, porkchop or chicken); 5 % carrot, potato or iron ingot |
| `spider` | Pająk | Spider | forest 3 | 4 | 8 | string 1–2; 33 % spider eye |
| `skeleton` | Szkielet | Skeleton | caverns 5 | 6 | 8 | bone 1–2, arrow 1–2 |
| `slimey` | Gluciak | Slimey | lush 7 | 8 | 10 | slime ball 1–2 |
| `frostray` | Szroniak | Frostray | snow 9 | 10 | 10 | bone 1–2, arrow 1–2, snowball 1–3; **20 % feather** |
| `creepy` | Creepy | Creepy | jungle 11 | 12 | 10 | gunpowder 1–2 |
| `sandman` | Piaskun | Sandman | desert 13 | 14 | 12 | rotten flesh 1–2; **10 % raw meat**; 5 % carrot, potato or iron ingot |
| `sunken` | Utopek | Sunken | ocean 15 | 16 | 12 | rotten flesh 1–2; 11 % copper ingot; 3 % nautilus shell |
| `zephyr` | Zefir | Zephyr | cherry 17 | 18 | 12 | gust rod 1–2; **30 % feather** |
| `ember` | Żarek | Ember | never 20 | 21 | 14 | ember rod 1 |
| `wanderman` | Wanderman | Wanderman | endless 24 | 25 | 16 | 50 % wander pearl |

| id | PL | EN | From | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `rotten_flesh` | Zgniłe mięso | Rotten Flesh | Zombie, Sandman, Sunken | food +1; dog/wolf food | C | | ✓ |
| `spider_eye` | Oko pająka | Spider Eye | Spider 33 % | sells | C | | ✓ |
| `arrow` | Strzała | Arrow | Skeleton, Frostray; STWÓRZ flint + stick + feather → 4 | bow/crossbow double shot (used up) | — | | ✓ |
| `slimeball` | Kulka gluta | Slime Ball | Slimey; panda 10 % | frog food; slime block (9) | C | | ✓ (real: slime moulds) |
| `snowball` | Śnieżka | Snowball | Frostray; walk C (snow); 1 snow block → 4 | thrown weapon (1, Ember 3); 4 → snow block | C | | ✓ |
| `gunpowder` | Proch | Gunpowder | Creepy | fireworks rocket | C | | ✓ |
| `gust_rod` | Pręt wichru | Gust Rod | Zephyr | 1 → 4 gust balls | C | | ✓ (real: wind) |
| `ember_rod` | Pręt żaru | Ember Rod | Ember | best fuel (12 items) | C | | ✓ (real: embers) |
| `wander_pearl` | Perła wędrowca | Wander Pearl | Wanderman 50 % | star tower; sells | R | | ✓ (real: pearls) |
| (string, bone, feather, raw meats, carrot, potato, iron ingot, copper ingot, nautilus shell) | | | see their sections | | | | |

## 12. Mob and world cards

One card per mob (the table in §11) and per world (the eleven rows of §2): picture, where it lives, its
loot or its materials, one true fact about the real animal or place it is drawn from.

## 13. Materials made in WARSZTAT

| id | PL | EN | Made | Use | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `copper_ingot` | Sztabka miedzi | Copper Ingot | PIEC copper ore; Sunken 11 % | copper gear, lanterns, lightning rod, copper roof, copper lamps, spyglass, repair | U | | ✓ |
| `iron_ingot` | Sztabka żelaza | Iron Ingot | PIEC iron ore; Zombie, Sandman 5 % | iron gear, crossbow, shears, bucket, lantern, compass, iron door, lamps, repair | U | | ✓ |
| `gold_ingot` | Sztabka złota | Gold Ingot | PIEC gold ore | golden gear, clock, golden apple, golden carrot, repair | R | | ✓ |
| `neverite_ingot` | Sztabka newerytu | Neverite Ingot | PIEC ancient ore (one step, point 10) | neverite gear, repair | S | | ✓ (real: meteoric iron) |
| `glass` | Szkło | Glass | PIEC sand or red sand | windows, upper floor, tower, coral vase, glow lamps, walls | C | ✓ | ✓ |
| `brick` | Cegła | Brick | PIEC clay | brick walls, chimney, tile roof, flower pots | C | | ✓ |
| `stone_bricks` | Kamienne cegły | Stone Bricks | STWÓRZ 4 stone → 4 | tower | C | | ✓ |
| `charcoal` | Węgiel drzewny | Charcoal | PIEC any log | fuel 8; torches | C | | ✓ |
| `torch` | Pochodnia | Torch | STWÓRZ coal or charcoal + stick → 4 | lanterns, jack o'lantern, lamps; wall decoration | — | | ✓ |
| `bowl` | Miska | Bowl | STWÓRZ 3 planks → 4 | soups, stews | — | | ✓ |
| `sugar` | Cukier | Sugar | STWÓRZ 1 sugar cane → 1; 1 honey → 3 | cake, pumpkin pie | C | | ✓ |
| `paper` | Papier | Paper | STWÓRZ 3 sugar cane → 3 | book, fireworks | — | | ✓ |
| `book` | Książka | Book | STWÓRZ 3 paper → 1 | bookshelf | C | | ✓ |
| `gust_ball` | Kula wichru | Gust Ball | STWÓRZ 1 gust rod → 4 | thrown weapon (2 + knock-back), used up | — | | ✓ |
| `glowrock_dust` | Pył jasnoskału | Glowrock Dust | mine `glowrock` 2–4; walk U (never) | glowrock lamp, glow lamps | U | | ✓ |
| `purpura_block` | Blok purpury | Purpura Block | PIEC purpura fruit | endless walls, star tower | C | | ✓ |
| `bucket` | Wiadro | Bucket | STWÓRZ 3 iron ingots | pond | U | | ✓ |
| `boat` | Łódka | Boat | STWÓRZ 5 planks | pond | C | | ✓ |
| `lightning_rod` | Piorunochron | Lightning Rod | STWÓRZ 3 copper ingots | copper roof | U | | ✓ |
| `fireworks_rocket` | Fajerwerk | Firework Rocket | STWÓRZ gunpowder + paper → 3 | tap it (DOM or PLECAK): a fireworks show over the house on the face; used up | — | | ✓ |
| `pet_treat` | Przysmak | Pet Treat | daily chest food roll; level chest bonus rotation | any animal +2 icons | C | | ✓ |
| `furnace` | Piec | Furnace | STWÓRZ 8 cobblestone, **once** | opens the PIEC tab (the first stone-age craft, as in the block game) | — | | ✓ |

## 14. Food (the hero's drumsticks)

Eating (GAME_RULES §7, extended — the old values stay): **+1** raw beef, raw porkchop, raw chicken, raw
cod, raw salmon, apple, carrot, potato, beetroot, melon slice, sweet berries, shine berries, purpura
fruit, cookie, dried kelp, milk, rotten flesh; **+2** bread, baked potato, cooked cod, cooked salmon,
honey, mushroom stew; **+3** steak, cooked porkchop, cooked chicken, pumpkin pie, beetroot soup, golden
carrot; **+5 (all)** cake, golden apple. Food's only use stays: 1 drumstick a fight.

| id | PL | EN | From | Food | Tier | Buy | Card |
|---|---|---|---|---:|---|---|---|
| `raw_beef` | Surowa wołowina | Raw Beef | walk U; Zombie, Sandman 10 % | +1; PIEC → steak; dog food | C | ✓ | ✓ |
| `raw_porkchop` | Surowy schab | Raw Porkchop | as beef | +1; PIEC → cooked porkchop | C | ✓ | ✓ |
| `raw_chicken` | Surowy kurczak | Raw Chicken | as beef | +1; PIEC → cooked chicken | C | ✓ | ✓ |
| `steak` | Stek | Steak | PIEC raw beef | +3 | C | | ✓ |
| `cooked_porkchop` | Pieczony schab | Cooked Porkchop | PIEC raw porkchop | +3 | C | | ✓ |
| `cooked_chicken` | Pieczony kurczak | Cooked Chicken | PIEC raw chicken | +3 | C | | ✓ |
| `cooked_cod` | Pieczony dorsz | Cooked Cod | PIEC raw cod | +2 | C | ✓ | ✓ |
| `cooked_salmon` | Pieczony łosoś | Cooked Salmon | PIEC raw salmon | +2 | C | ✓ | ✓ |
| `baked_potato` | Pieczony ziemniak | Baked Potato | PIEC potato | +2 | C | ✓ | ✓ |
| `dried_kelp` | Suszone wodorosty | Dried Kelp | PIEC kelp | +1 | C | | ✓ |
| `bread` | Chleb | Bread | STWÓRZ 3 wheat; level chest bonus | +2 | C | ✓ | ✓ |
| `cookie` | Ciastko | Cookie | STWÓRZ 2 wheat + cocoa beans → 8 | +1 | — | | ✓ |
| `cake` | Tort | Cake | STWÓRZ 3 milk + 2 sugar + egg + 3 wheat | +5 | U | | ✓ |
| `pumpkin_pie` | Ciasto dyniowe | Pumpkin Pie | STWÓRZ pumpkin + sugar + egg | +3 | U | | ✓ |
| `beetroot_soup` | Zupa buraczkowa | Beetroot Soup | STWÓRZ 3 beetroot + bowl | +3 | U | | ✓ |
| `mushroom_stew` | Zupa grzybowa | Mushroom Stew | STWÓRZ 2 mushrooms (porcini, chanterelle, truffle — any two) + bowl | +2 | U | | ✓ |
| `golden_carrot` | Złota marchewka | Golden Carrot | STWÓRZ carrot + gold ingot | +3; horse food | U | | ✓ |
| `golden_apple` | Złote jabłko | Golden Apple | STWÓRZ apple + 8 gold ingots | +5 | R | | ✓ |
| (milk, honey, apple, carrot, potato, beetroot, melon slice, berries, purpura fruit, raw fish, rotten flesh) | | | see their sections | +1 / +2 | | | |

Tropical fish and pufferfish are not food (animal food and a sale).

## 15. Tools (gathering)

**Seven tiers, five kinds** (points 11–12): pickaxe, axe, shovel, hoe — and the sword (§16). One
durability per tier for every kind; every successful hit, shot, catch or harvest wears 1; repair in
NAPRAW: **1 unit of the tier's material restores 40 %** (unchanged). Numbers: §23.

| Tier | Material (recipe and repair) | Mines like (min_tool rank) | Power | Durability | Sword damage |
|---|---|---|---:|---:|---:|
| wooden | any planks | wood (1) | 1 | **59** | 2 |
| golden | gold ingot | wood (1) — fast but soft | 3 | **64** | 4 |
| stone | cobblestone | stone (2) | 1 | **131** | 3 |
| copper | copper ingot | stone (2) | 1 | **190** | 3 |
| iron | iron ingot | iron (3) | 2 | **250** | 4 |
| diamond | diamond | diamond (4) | 3 | **1561** | 5 |
| neverite | neverite ingot | neverite (5) | 3 | **2031** | 6 |

(Power = mine damage in the code's sense: the right tool deals 2 × power half-hits. Gold mines every block
in one hit but only what a wooden pickaxe can — the card's fact: gold is a soft metal.)

| id pattern | PL | EN | Use | Tier | Card |
|---|---|---|---|---|---|
| `<tier>_pickaxe` (7) | Drewniany / Złoty / Kamienny / Miedziany / Żelazny / Diamentowy / Newerytowy kilof | Wooden … Neverite Pickaxe | mine: stone, ores | — | ✓ (one card per kind, tiers on it) |
| `<tier>_axe` (7) | … siekiera (Drewniana, Złota, Kamienna, Miedziana, Żelazna, Diamentowa, Newerytowa) | … Axe | DRWAL logs, cactus | — | ✓ |
| `<tier>_shovel` (7) | … łopata | … Shovel | mine: soft blocks, treasures | — | ✓ |
| `<tier>_hoe` (7) | … motyka | … Hoe | FARMA: +1 crop per harvest | — | ✓ |
| `shears` | Nożyce | Shears | sheep, llama presents: 2 wool instead of 1; durability **238**; repair iron ingot | — | ✓ |
| `fishing_rod` | Wędka | Fishing Rod | ŁOWISKO, needed; durability **64**; free at lv 2; STWÓRZ 3 sticks + 2 string; TARG (2 emeralds); repair string | — (Buy ✓) | ✓ |
| `hand` | Ręka | Hand | no tool; 1 damage | — | — |

Starter tools: wooden pickaxe, shovel, axe (unchanged); the wooden hoe is the first thing FARMA teaches.

## 16. Weapons (BOHATER → BROŃ)

| id | PL | EN | Damage | Durability | Recipe | Card |
|---|---|---|---:|---:|---|---|
| `<tier>_sword` (7) | Drewniany / Złoty / Kamienny / Miedziany / Żelazny / Diamentowy / Newerytowy miecz | … Sword | 2 / 4 / 3 / 3 / 4 / 5 / 6 | tier's (§15) | 2 material + 1 stick | ✓ (one card) |
| `bow` | Łuk | Bow | 3, ranged, needs no arrows | **384** | 3 sticks + 3 string | ✓ |
| `crossbow` | Kusza | Crossbow | 4, ranged, needs no arrows | **465** | 3 sticks + 2 string + 1 iron ingot | ✓ |
| (`arrow`, `snowball`, `gust_ball`) | | | double shot / 1 (Ember 3) / 2 + knock-back | used up | §11, §13 | |

Bow and crossbow repair with string.

## 17. Armour (BOHATER → ZBROJA; looks only, no wear)

| id pattern | PL | EN | Cost (block game) | Card |
|---|---|---|---|---|
| `<tier>_helmet` / `_chestplate` / `_leggings` / `_boots` for wooden, golden, stone, copper, iron, diamond, neverite (28) | … hełm / napierśnik / nogawice / buty | … Helmet / Chestplate / Leggings / Boots | 5 / 8 / 7 / 4 of the tier's material | ✓ (one card per tier) |
| `turtle_shell` | Skorupa żółwia | Turtle Shell (helmet) | 5 turtle scutes | ✓ |

Wooden and stone armour stay (they exist in the game and its art); the block game's leather and chain
armour are not added — no animal is ever hurt for leather.

## 18. Decorations (WNĘTRZE: 8 spots)

Decorations are **bag items**: placing one on a spot takes it from the bag, taking it off puts it back.
Extra copies sell (point 22). Spots: 2 wall, shelf, window sill, table, floor left, floor right, rug.
Coloured ones (bed, carpet, banner) take the colour of the wool used: one sprite, recoloured (the band's
image recolour is unverified; if it fails, 16 small sprites each — sized in the art pass).

| id | PL | EN | From | Spot | Tier | Buy | Card |
|---|---|---|---|---|---|---|---|
| `torch` | Pochodnia | Torch | STWÓRZ | wall | — | | ✓ |
| `lantern` | Latarnia | Lantern | STWÓRZ iron ingot + torch | table, sill | U | ✓ | ✓ |
| `copper_lantern` | Miedziana latarnia | Copper Lantern | STWÓRZ copper ingot + torch | table, sill | U | ✓ | ✓ |
| `candle` | Świeczka | Candle | STWÓRZ string + honeycomb | table, sill, shelf | U | ✓ | ✓ |
| `jack_o_lantern` | Lampion z dyni | Jack o'Lantern | STWÓRZ pumpkin + torch | sill, floor | U | ✓ | ✓ |
| `potted_flower` | Kwiat w doniczce | Potted Flower | STWÓRZ 3 bricks + any flower | sill, table, shelf | U | ✓ | ✓ |
| `potted_cactus` | Kaktus w doniczce | Potted Cactus | STWÓRZ 3 bricks + cactus | sill, table | U | ✓ | ✓ |
| `bed` (16 colours) | Łóżko | Bed | STWÓRZ 3 wool (one colour) + 3 planks | floor | U | ✓ (red) | ✓ |
| `carpet` (16) | Dywan | Carpet | STWÓRZ 2 wool → 3 | rug | — | ✓ (white) | ✓ |
| `banner` (16) | Sztandar | Banner | STWÓRZ 6 wool + 1 stick | wall | U | ✓ (white) | ✓ |
| `painting` (8 pictures) | Obraz | Painting | STWÓRZ 8 sticks + 1 wool: the next picture in order (Sunrise, Meadow, Mountains, Sea, Night Forest, Cat, Castle, Stars), then repeats | wall | U | ✓ | ✓ (one card, gallery) |
| `bookshelf` | Regał z książkami | Bookshelf | STWÓRZ 6 planks + 3 books | floor | U | ✓ | ✓ |
| `wooden_chest` | Kufer | Wooden Chest | STWÓRZ 8 planks (looks only; one bag) | floor | U | ✓ | ✓ |
| `clock` | Zegar | Clock | STWÓRZ 4 gold ingots + red dust | wall (shows the real time) | R | | ✓ |
| `compass` | Kompas | Compass | STWÓRZ 4 iron ingots + red dust | shelf, table | R | | ✓ |
| `spyglass` | Luneta | Spyglass | STWÓRZ 2 copper ingots + amethyst | sill, shelf | R | | ✓ |
| `glowrock_lamp` | Lampa z jasnoskału | Glowrock Lamp | STWÓRZ 4 red dust + 4 glowrock dust | table, floor | R | | ✓ |
| `sea_lantern` | Morska latarnia | Sea Lantern | STWÓRZ 4 prismstone + pearl | table | R | | ✓ |
| `coral_vase` | Koralowy wazon | Coral Vase | STWÓRZ 2 glass + 3 coral | table, shelf | U | | ✓ |
| `decorated_pot` | Zdobiony dzban | Decorated Pot | STWÓRZ 4 pottery shards | floor | R | | ✓ |
| `slime_block` | Blok gluta | Slime Block | STWÓRZ 9 slime balls | floor | U | | ✓ |
| `hay_bale` | Bela siana | Hay Bale | STWÓRZ 9 wheat | floor | U | | ✓ |
| `goat_horn` | Kozi róg | Goat Horn | goat present 10 % | wall | R | | ✓ |
| treasures (33), gems (11), pearl, nautilus shell, glow mushroom | | | §3, §5, §7 | shelf (their bag icon) | S / R | | ✓ |
| **Walk-only** (Wielka wyprawa, in this order, then repeating): `signpost` Drogowskaz / Signpost; `backpack_hook` Plecak na haczyku / Backpack on a Hook; `wall_map` Mapa na ścianie / Wall Map; `walking_stick` Kijek wędrowca / Walking Stick; `hiking_boots` Buty wędrowca / Hiking Boots; `pressed_flowers` Zielnik w ramce / Pressed Flowers; `trip_photo` Zdjęcie z wyprawy / Trip Photo; `pinecone_garland` Girlanda z szyszek / Pinecone Garland | | | 20 000-step day | walls, floor | S | | ✓ |
| **Golden chest** (lv 5, 10, 15, 20, 25, 30, in this order): `globe` Globus / Globe; `ship_in_bottle` Statek w butelce / Ship in a Bottle; `rocking_horse` Koń na biegunach / Rocking Horse; `music_box` Pozytywka / Music Box; `aquarium` Akwarium / Aquarium; `telescope` Teleskop / Telescope | | | golden level chest | shelf, floor, sill | S | | ✓ |

Unique lists that run out repeat (point 22): the next copy is the same item again; spares sell.

## 19. House parts (DOM → ZEWNĄTRZ)

Costs sized with the mine and DRWAL yields of the sim (§23: a 5-minute mining session ≈ 40 blocks — about
5 stone, 5 cobblestone, 2.6 clay blocks in the plains; a DRWAL session ≈ 28 logs). "Sessions" = rough
gathering sessions of the right kind. A built part can be swapped; its materials are not refunded,
building it again is free. Interior look follows the walls: wood (oak), stone (stone, sandstone,
prismstone, quartz, endless walls), brick.

| Part | Slot | Lv | Cost | Sessions |
|---|---|---:|---|---:|
| Starter cabin (oak walls, oak roof, oak door, small windows) | all | 1 | free | — |
| Wood porch | porch | 2 | 24 planks + 8 logs + 8 sticks | < 1 |
| Birch door | door | 3 | 6 birch planks | < 1 |
| Stone walls | walls | 4 | 16 stone + 16 cobblestone | 3 |
| Chimney | chimney | 4 | 12 cobblestone + 8 bricks | 2 |
| Fence | fence | 6 | 12 planks + 12 sticks | < 1 |
| Flower boxes | flower boxes | 6 | 6 planks + 6 dirt + 6 flowers | 1 + walks |
| Lanterns | lamps | 8 | 2 iron ingots + 4 torches | 1 |
| Copper lanterns | lamps | 8 | 2 copper ingots + 4 torches | 1 |
| Brick walls | walls | 8 | 32 bricks | 3 (plains) |
| Clay-tile roof | roof | 8 | 24 bricks | 2–3 |
| Iron door | door | 8 | 6 iron ingots | 3 |
| Spruce door | door | 9 | 6 spruce planks | < 1 |
| Upper floor | upper floor | 10 | 48 planks + 12 logs + 6 glass | 2 |
| Copper roof (turns green over the years — the card's fact) | roof | 10 | 12 copper ingots + 1 lightning rod | 4 |
| Jungle door | door | 11 | 6 jungle planks | < 1 |
| Bamboo fence | fence | 11 | 24 bamboo | 1 |
| Big windows | windows | 12 | 12 glass + 4 planks | 2 |
| Blue windows | windows | 12 | 12 glass + 4 lapis lazuli | 3 |
| Sandstone walls | walls | 13 | 24 sandstone + 8 stone | 2 |
| Tower | tower | 14 | 32 stone bricks + 8 planks + 4 glass | 4 |
| Prismstone walls | walls | 15 | 24 prismstone + 8 glass | 6 |
| Cherry roof | roof | 17 | 24 cherry planks | 1 |
| Cherry door | door | 17 | 6 cherry planks | < 1 |
| Garden | garden | 18 | 12 grass blocks + 8 flowers + 4 bone meal | 2 + walks |
| Pond | garden | 18 | 1 bucket + 12 sand + 4 lily pads + 1 boat | 2 |
| Snowy yard with a snowman | garden | 18 | 12 snow blocks + 1 pumpkin | 2 |
| Quartz walls | walls | 20 | 24 volcanic quartz + 8 basalt | 6 |
| Glow lamps | lamps | 20 | 4 glowrock dust + 4 red dust + 2 glass | 2 |
| Endless walls | walls | 24 | 24 endless stone + 8 purpura blocks | 2 |
| Star tower | tower | 24 | 24 endless stone + 8 obsidian + 4 wander pearls + 4 glass | 8 + fights |

"planks" = any planks; a named wood only where written.

## 20. Recipes

### 20a. STWÓRZ (crafting grid; 130 recipes)

Shapes follow the block game (the `grid` patterns in `mine_blocks.lua`; new ones in the same style).

**Basics (32)**

| Output | Inputs |
|---|---|
| 4 `<wood>_planks` (11 recipes) | 1 log of that wood |
| 4 stick | 2 planks |
| 1 stick | 2 bamboo |
| 4 torch | 1 coal or charcoal + 1 stick |
| 4 bowl | 3 planks |
| 3 paper | 3 sugar cane |
| 1 book | 3 paper |
| 1 sugar | 1 sugar cane |
| 3 sugar | 1 honey |
| 3 bone meal | 1 bone |
| 1 white wool | 4 string |
| 1 snow block | 4 snowballs |
| 4 snowballs | 1 snow block |
| 4 gust balls | 1 gust rod |
| 4 arrows | 1 flint + 1 stick + 1 feather |
| 4 stone bricks | 4 stone |
| 1 melon seeds | 1 melon slice |
| 4 pumpkin seeds | 1 pumpkin |
| bucket | 3 iron ingots |
| boat | 5 planks |
| lightning rod | 3 copper ingots |
| 3 firework rockets | 1 gunpowder + 1 paper |

**Once:** furnace = 8 cobblestone (opens PIEC; 1 recipe).

**Food (8):** bread = 3 wheat; 8 cookies = 2 wheat + 1 cocoa beans; cake = 3 milk + 2 sugar + 1 egg +
3 wheat; pumpkin pie = 1 pumpkin + 1 sugar + 1 egg; beetroot soup = 3 beetroot + 1 bowl; mushroom stew
= 2 mushrooms (porcini, chanterelle, truffle) + 1 bowl; golden carrot = 1 carrot + 1 gold ingot; golden
apple = 1 apple + 8 gold ingots.

**Tools and weapons (39):** for each of the 7 tiers (material M: planks, gold ingot, cobblestone, copper
ingot, iron ingot, diamond, neverite ingot): pickaxe = 3 M + 2 sticks; axe = 3 M + 2 sticks; shovel =
1 M + 2 sticks; hoe = 2 M + 2 sticks; sword = 2 M + 1 stick (35). Shears = 2 iron ingots; fishing rod =
3 sticks + 2 string; bow = 3 sticks + 3 string; crossbow = 3 sticks + 2 string + 1 iron ingot.

**Armour (29):** for each tier: helmet 5 M, chestplate 8 M, leggings 7 M, boots 4 M (28); turtle shell =
5 turtle scutes.

**Decorations (21):** lantern, copper lantern, candle, jack o'lantern, potted flower, potted cactus, bed,
carpet, banner, painting, bookshelf, wooden chest, clock, compass, spyglass, glowrock lamp, sea lantern,
coral vase, decorated pot, slime block, hay bale (inputs in §18; the torch is in the basics). Bed, carpet
and banner are one recipe each whose colour follows the wool; the painting is one recipe giving the next
of 8 pictures. House parts are DOM costs (§19), not recipes.

Total: 32 basics + 1 furnace + 8 food + 39 tools and weapons + 29 armour + 21 decorations = **130**.

### 20b. PIEC (furnace; 17 recipes)

Up to 8 of one input and fuel, **3 s an item**, also in the background (unchanged). **Fuel:** ember rod
12 items, coal or charcoal 8, log 2, planks 1 (unchanged). Point 4: everything smelted is here, never in
STWÓRZ.

| Input | Output |
|---|---|
| iron ore | iron ingot |
| copper ore | copper ingot |
| gold ore | gold ingot |
| ancient ore | neverite ingot |
| sand / red sand | glass (2 recipes) |
| cobblestone | stone |
| clay | brick |
| any log | charcoal |
| raw beef / raw porkchop / raw chicken | steak / cooked porkchop / cooked chicken (3) |
| raw cod / raw salmon | cooked cod / cooked salmon (2) |
| potato | baked potato |
| kelp | dried kelp |
| purpura fruit | purpura block |

## 21. Market (TARG)

- Prices: §0 (GAME_RULES §13 tiers). Mob loot, fish and presents sell as common **except** the rare
  ones named in the tables (pearl, nautilus shell, wander pearl, goat horn) and coral, truffle, turtle
  scute (U).
- **TARG sells (Buy ✓):** seeds (4), basic food (bread, apple, carrot, potato, wheat, beetroot, melon
  slice, pumpkin, sugar cane, the three raw meats, raw cod, raw salmon, cooked cod, cooked salmon, baked
  potato), logs of the open worlds, stone, cobblestone, glass, the common flowers of the open worlds,
  the crafted decorations marked ✓ in §18, a fishing rod (2 emeralds). Never: eggs, outfits, mobs, worlds,
  gear, ores, gems, treasures, walk-only and golden decorations.
- **Not sold to the market (—):** spawn eggs, trophies, all gear (tools, weapons, armour, shears, rod),
  and the items a recipe makes several of at once (planks, sticks, torches, bowls, paper, bone meal,
  arrows, gust balls, cookies, carpets, firework rockets, seeds). This rule and "ores, gems, mob drops
  and presents are never bought" keep every buy → craft → sell chain at a loss (checked by hand for every
  Buy ✓ input: log → planks, pumpkin → seeds, wheat → bread / cookies / hay bale, cobblestone → stone,
  glass → vase, flowers → pots; the content check repeats it).

## 22. Chests (SKRZYNIA) — what "material of the current world" means

Daily chest (unchanged odds): 50 % 3 common materials of the world (§2: its mine C and its log), 25 % 2
food or seed items (bread, apple, carrot, seeds of the open crops, **pet treat**), 15 % 1 uncommon
material (its mine U incl. shared ores, its DRWAL / walk U extras), 10 % a new-colour egg (none left: 5
emeralds). Level chest: rare material of the world (its mine R incl. gold, red dust, diamond, its gem) ×
(1 + level ÷ 10); a new family's egg (§9 order); bonus 3 of bread / apples / carrots / seeds / pet treats
in fixed rotation. Golden chest (5 … 30): slot 1 doubled + the next golden decoration (§18). The Endless
has its own row like every world (point 18).

## 23. Durability — simulation and recommendation

`python3 -I tools/durability_sim.py` (≈ 1 min; Monte Carlo, seed 7). Model: 5-minute sessions; a session
is 75 effective taps (calibrated to GAME_RULES §5's ~40 blocks a session with a stone pickaxe); mine
hits as in `domain/mine.lua` over the §2 world tables; DRWAL 60 % log cells; fishing ~20 catches a
session; fights against the open mobs' health. Three profiles of gathering a day (the rest of the 4
daily sessions is learning, ~120 XP/day): **light** 0.5 mine / 0.3 DRWAL / 0.2 fishing / 1 fight;
**typical** 0.8 / 0.5 / 0.4 / 2; **keen** 1.5 / 0.8 / 0.6 / 3.

Key results (days a full tool lasts, typical profile, median with p10–p90):

| Tool | Today (typical days) | Recommended | Mining sessions to wear out (rec. / today) | Typical days | Light | Keen |
|---|---:|---:|---:|---|---:|---:|
| wooden pickaxe | 30 (1) | **59** | 1.1 / 0.5 | 2 (1–5) | 3 | 1 |
| golden pickaxe | — | **64** | 1.4 / — | 3 (1–6) | 4 | 2 |
| stone pickaxe | 75 (3) | **131** | 2.2 / 1.3 | 3 (2–6) | 5 | 2 |
| copper pickaxe | — | **190** | 3.2 / — | 5 (2–8) | 7 | 3 |
| iron pickaxe | 150 (4) | **250** | 4.4 / 2.6 | 6 (4–10) | 9 | 4 |
| diamond pickaxe | 300 (8) | **1561** | 30 / 5.8 | 39 (30–48) | 61 | 21 |
| neverite pickaxe | — | **2031** | 39 / — | 50 (41–60) | 77 | 27 |
| iron axe / sword / hoe | — | 250 | — | 12 / 43 / 32 | 20 / 86 / 64 | 8 / 30 / 22 |
| bow | 60 (8) | **384** | — | 50 (44–57) | 98 | 34 |
| crossbow | 100 (18) | **465** | — | 81 (73–89) | 160 | 55 |
| fishing rod | 40 (6) | **64** | — | 9 (4–16) | 17 | 6 |
| shears | — | **238** | — | 81 (75–87) | 238 | 48 |

(Days are medians with p10–p90; many days have no mining at all, so the day counts move in steps — the
sessions column is the exact measure.)

- A mining session wears a pickaxe ~45–60 points whatever its tier (every tap wears 1); better tiers
  give more blocks for the same wear (stone 40, iron 57, diamond 75 blocks a session).
- **Recommendation: the block game's durabilities** (wooden 59, stone 131, copper 190, iron 250, diamond
  1561, neverite 2031; bow 384, crossbow 465, rod 64, shears 238) **with gold doubled to 64** (at the
  block game's 32 a golden pickaxe would break inside one session). They give the ladder a child can
  feel: the first tools last a day or two (a reason to upgrade), iron about a week, diamond about a
  month, neverite longer; swords and bows outlast pickaxes because fights are few.
- **Repairs stay affordable** (typical profile): stone pickaxe repairs eat 37 % of the cobblestone mined,
  copper 18 % of copper ore, iron 20 % of iron ore, diamond 5 % of diamonds, neverite 14 % of ancient ore;
  a golden pickaxe would need ~99 % of the gold mined — it is a treat, not a work tool (its card says so).
- Today's numbers (30 / 75 / 150 / 300) make a child repair after nearly every session at wood and stone
  and keep diamond only ~8 days; nothing breaks the economy either way, but the recommended ladder is
  calmer for a 4–8-year-old and matches the block game the child knows.

## 24. Encyclopedia (ENCYKL.)

Cards: every item row above (the 16 wools, 16 beds/carpets/banners and 8 paintings share one card each;
each gear kind one card with its tiers), 22 animal families, 11 mobs, 11 worlds. A card fills in on the
first find; the rest show as "?" only within the open worlds. Facts are short and true about the real
thing (the "real:" notes above for invented items).

## 25. Gaps — status after the audit

All 34 gaps of the first audit are resolved:

| Old gap | Resolution |
|---:|---|
| 1 | sugar (cane, honey), cake and honey real; glowrock dust from the Never (point 1, 9) |
| 2 | raw meat / feathers from selected mobs (§11) |
| 3, 9, 10 | glowrock in the Never mine and walks; seeds and flowers named per world (§3, §7, §8) |
| 4, 5, 6 | neverite chain one step; gold and copper full lines; every ingot used (§13, §15–§17) |
| 7, 8 | every family has a sourced food and a present (§9) |
| 11, 12, 13 | recipes and durabilities (§20, §23) |
| 14, 15, 16 | three meats; tropical fish / pufferfish not food; 16 wools (§10, §14) |
| 17, 18, 21 | mashroom = cow colours; dog = `wolf_gray`; one card per family (§9) |
| 19, 20 | ids renamed; renames revision 3 |
| 22 | house parts and decorations named and priced (§18, §19) |
| 23 | per-world materials (§2) |
| 24, 29 | woods settled; saplings, leaves dropped; shears, torch, chest, bucket, boat now have uses |
| 25 | tiers on every row (§0) |
| 26, 27, 28 | emerald ore rare and wallet-only; smelting in PIEC; no logs in the mine |
| 30 | quests and Academy volume: another task (not this file) |
| 31 | "real:" facts noted |
| 32 | grid size left open (below) |
| 33 | ADR 0009 addendum records this audit |
| 34 | owner point 15: the Never chopping screen shows fungus stems; the watchface scene keeps no mushrooms |

**Still open (future owner decisions or checks):**
1. **Gathering grid size** (point 8): the reference boards decide; the code mine is 4 × 3 today and the
   same rule will hold for DRWAL and ŁOWISKO.
2. **Trademark / name checks before release** (rev. 3 list in the renames doc), incl. the block game's
   Polish names marked * there (from memory, unverified).
3. **Bed / carpet / banner recolouring** on the band (one sprite recoloured vs 16 sprites): an art/size
   decision when WNĘTRZE is drawn.

### Stale lists (update when their module is built; not edited here)

`docs/design/resource-sources.md` and `resource-sources-table.md`, `tools/check_sources.py` (reads the
catalog, old source rules; must read this list), `tools/item_names.py` (Minecraft PL names from the
handoff locales), the handoff catalog and its 25 missions, `app/lua/app/content/mine_blocks.lua` (see the
code-change list in ADR 0009's addendum).

## 26. Dropped from the handoff catalog

Saplings and leaves (as items), the catalog's meat / fish / tropical-fish treats (→ one `pet_treat`),
cake slice (→ whole cake), emerald / diamond / gold / netherite blocks, the netherite scrap and the gold
in the neverite recipe, the emerald refine recipe, dyes and stained glass panes, the 98 decor building
blocks (stairs, slabs, variants; some became house parts or decorations above), potions, scrolls, keys,
the shop map / compass / chest (compass and the chest are crafted now; the map is walk-only), coloured
crystals, the gems and treasures not chosen in §3b–§3c, sponge, the villager / merchant, the catalog's
peaceful mob roles, the old biome ids `end` / `nether`, `white_feather` (→ `feather`), `bricks` (→ `brick`),
`mushroom` (→ porcini, chanterelle, truffle), `glow_berries` (→ `shine_berries`), `warped_*`
(→ `twisted_*`), `netherite_*` (→ `neverite_*`), `redstone` (→ `red_dust`).

## 27. Counts (before → after)

| Category | Before (first audit) | After |
|---|---:|---:|
| Currency | 1 | 1 |
| Mine blocks / ores | 20 | 42 (+ 11 gems, 33 treasures) |
| DRWAL (woods) | 36 (11 logs, 11 planks, 11 saplings, 3) | 31 (11 logs, 11 planks, stick, apple, bamboo, cactus, cocoa, sweet berries, shine berries, twisted fungus, purpura fruit) |
| Fishing | 5 | 11 |
| Farm | 11 | 12 (+ shine berries counted in DRWAL) |
| Walk finds (distinct) | 2 + 22 unnamed flowers | 76 different finds over the worlds (incl. gems and treasures) + 33 flowers / fungi |
| Flowers | 22 (unnamed) | 33 named |
| Animal presents | 8 + 16 wools, 10 families without one | 6 product rows + 16 wools (+ 19 items shared with other sources) — all 22 families give one |
| Animals | 22 families / 86 variants (mashroom unplaced) | 22 families / 86 variants, 22 cards |
| Mob loot | 10 | 9 own items + 9 shared; raw meat / feathers on 4 mobs |
| Materials made in WARSZTAT | 8 | 22 |
| Food | 7 (+ 3 with no source) | 18 rows (3 raw meats, 15 cooked or made) + 13 raw foods in other sections |
| Tools | 12 + rod + hand | 28 + shears + rod + hand |
| Weapons | 8 | 9 (7 swords, bow, crossbow) |
| Armour | 16 | 29 |
| Decorations | ~30 (10 named) | 21 crafted + torch + goat horn + 8 walk-only + 6 golden (39) + 48 shelf items (treasures, gems, pearls, glow mushroom) |
| House parts | 12 named, none costed | 31 parts in 12 slots, all costed |
| Recipes | ~41 (32 in code + 9 in GAME_RULES) | **147** (130 STWÓRZ + 17 PIEC) |
| Mobs / worlds | 11 / 11 | 11 / 11 |
