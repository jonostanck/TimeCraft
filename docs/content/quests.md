# ZADANIA — the quest list

Status: proposal, 2026-12-17 (closes items.md gap 30). Rules used: `docs/GAME_RULES.md` §14 (board of up to 3,
no deadlines, finite list growing with level, **≥ half learning**, reward = trophy + **10 XP** + emeralds
small 5 / medium 10 / big 20, trophy colour = kind, diamond specials), §5 (XP, level curve 35 × L, unlocks),
§6 (one new animal family a level), §11–§13 (gathering, walk, market), GDD 14 (progress from acceptance, swap
free, no infinite random quests, no streaks). Academy games and age bands: `docs/content/academy-volume.md`.
Item ids follow `docs/content/items.md`. Everything marked **(proposal)** is not in GAME_RULES yet. The list is
generated and checked (titles ≤ 18 characters, ids unique, learning share per band, pace simulation) by
`tmp/quests_academy/quests_gen.py` (scratch, not shipped); the full tables are in the appendix.

## 1. Totals

| Kind of quest | Count | Learning among them | Where |
|---|---:|---:|---|
| Main (story / progression, levels 1–25) | 78 | 25 | board slot 1 |
| World (11 a world: 5 gathering / fights / eggs, 6 lessons themed on the world) | 130 | 66 | board slot 3 |
| Learning (per game and level, per game, Academy milestones, skill games, encyclopedia) | 196 | 196 | board slot 2 |
| Collection (lifetime totals and possessions; passive, no board slot) | 80 | 2 | ZADANIA → KOLEKCJE |
| Seasonal (12, one window a month, every year) | 12 | 7 | takes slot 3 in its window |
| **Finite list** | **496** | **296 (60 %)** | one trophy each |
| Daily (pool, a new one each day, repeats only after the pool runs out) | 221 | 122 | 4th row "DZIŚ" |

Per age band (games outside the band are never offered, §3):

| Band | Finite quests offered | Learning | Share |
|---|---:|---:|---:|
| A 4–5 | 404 | 204 | **50.5 %** |
| B 6 | 438 | 238 | **54 %** |
| C 7–8 | 450 | 250 | **56 %** |

Key figures (typical child, band B, rules as written; §10):

| Figure | Value |
|---|---|
| Main quests all done | **day ~104** (~3.5 months; level ~33) |
| World quests all done | day ~87 |
| All board quests done (main + world + learning) | **day ~463 (~15 months)** |
| Collection quests | the last (all 86 animals) ~21 months; most within 2–7 months |
| Daily quests before one repeats | **~186 days (band A), ~244 days (bands B, C)**; ~93 / 122 days if the parent leaves only the Academy on |
| Emeralds from the finite list | 4 135 in total (≈ 9 a day over 15 months) + 5 a day from dailies |

## 2. How the board works (proposal where GAME_RULES is silent)

- **Three slots** (§14), each with a role so the board always has learning on it:
  1. **Main** — the next main quest in order whose level is reached.
  2. **Learning** — the next learning quest for the child's band (lowest level first, games in turn).
  3. **World** — the next world quest of the lowest open world, else another learning quest; in a seasonal
     window the seasonal quest takes this slot (the displaced quest keeps its progress).
- **Swap:** any slot can be swapped for the next quest of the same role, free, progress kept (GDD 14).
- **Progress counts from acceptance** (GDD 14), except "possession" goals (cards filled, families, parts
  built, worlds open, armour sets), which check what the child has. Mistakes never lower a counter.
- **A claimed quest** gives its reward once; a new one fills the slot at once.
- **Collection quests are passive (proposal):** they never take a slot; they show on a second tab
  ZADANIA → **KOLEKCJE / COLLECTION** with their bar and are claimed there when full. Reason: they follow slow
  totals (86 animals ≈ 21 months) and would block a slot.
- **Daily quest (proposal):** a 4th row **DZIŚ / TODAY** under the three slots. One a local day; it waits until
  done or the day changes, then simply gives way to the next one — nothing is lost, no streaks, no counters of
  missed days. Days alternate learning / other; never the same game or section two days running.
- **Parent switches (TREŚCI):** every quest lists the sections it **needs**. A quest is offered only if all of
  them are on and open by level; otherwise the board skips it silently (the main chain does not stop at it) and
  offers it again if the section is switched back on. Active quests whose section is switched off leave the
  board, progress kept. Daily decks skip them the same way. If the parent switches the **Academy** off, only
  ~6 % of what remains is learning: the ≥ half rule cannot hold then and the board shows what is left.
- **Band:** learning quests about a game-level outside the child's band (WIEK, academy-volume §4) are not
  offered; when the parent moves the band up, the new ones join the list.
- **Small dot** on the ZADANIA tile when a quest can be claimed (§3).

## 3. Rewards and trophies

- Every quest: **10 XP** (§5/§14) + emeralds by size: **S 5** (about a day), **M 10** (2–6 days or a house
  part), **B 20** (a week or more; all diamond specials). 285 S, 151 M, 60 B.
- **Trophy colour = kind** (§14): learning **blue** (Academy, skill games, encyclopedia — **proposal**: the
  encyclopedia counts as learning), gathering **copper** (mine, woods, fishing, farm, walk, and — **proposal** —
  market and the daily chest), animals **green**, adventure **silver** (mobs), building **gold** (house,
  crafting, furnace, armour), special **diamond**.
- **Trophies in the finite list: 496** — blue 293, copper 93, gold 39, green 31, silver 28, diamond 12.
  A trophy is a cup in its colour with the quest's section icon (the menu icons) — no art per trophy.
- **Diamond specials:** the eight of §14 — 100 lessons (`l_rounds_100`), every mob (`c_all_mobs`), every family
  (`c_all_families`), house with a tower (`c_full_house`), all worlds open (`main_75`), the first
  Wycieczka, Wyprawa, Wielka wyprawa (`c_trip_*`) — plus four **proposed**: 500 and 1 000 lessons, 100 and 365
  daily quests (totals, never streaks).
- **Dailies (owner: yes, 2026-12-17):** 5 XP + 5 emeralds, **no trophy of their own** (one a day would flood TROFEA); their
  totals earn the trophies `c_daily_10/30/100/365`.
- **Seasonal (proposal):** the trophy the first year; in later years the same quest returns with 10 XP + its
  emeralds and a small star on the trophy.

## 4. Main quests (78; full table A1)

One story line through the worlds, two to seven a level, each tied to what that level opens (§5 unlocks).

| Lv | Main quests (EN) |
|---:|---|
| 1 | First lesson · First blocks · Wood to start · Planks and sticks · A good rest · Daily chest · Count with me |
| 2 | First fish · First egg · Full bowl · Zombie in sight · At the market · Wood porch · Tower clock |
| 3 | Birch woods · First sowing · Harvest time · First bread · Smith's patterns |
| 4 | Stone sword · Spider · Stone walls · Letter hunt |
| 5 | Light the furnace · Deep mine · Iron pickaxe · Chest memory |
| 6 | Skeleton · Fence · What day is it? |
| 7 | Lush caves · Who lives where · New friend |
| 8 | Lamps · Brick house · Slimey |
| 9 | Snowy taiga · Guess who |
| 10 | Upper floor · Frostray · Little shop |
| 11 | Jungle fish · Robot logic |
| 12 | Creepy · Big windows · Six plots · Counting master |
| 13 | Acacia trees · First sentences |
| 14 | Tower · Sandman · Pattern master |
| 15 | Pufferfish · Rainbow |
| 16 | Sunken · Travel words |
| 17 | Cherry grove · Honey · Memory master |
| 18 | Zephyr · Garden and pond · Riddle master |
| 19 | Diamond sword · Big sums |
| 20 | Into the Never · Ancient ore · Nature master |
| 21 | Ember · Neverite · Colour master |
| 22 | Neverite sword · Big learning |
| 23 | Clock master |
| 24 | Purpura trees · Logic master · **All worlds** (diamond) |
| 25 | Wanderman · Letter master |

"… master" quests ask for 5 rounds of that game at the highest level open in the child's band.

## 5. World quests (130; full table A2)

Every world, when it opens (its mob quest one level later, §5):

| Quest | Goal | Needs | Kind | Size |
|---|---|---|---|---|
| `w_<world>_wood` "<WORLD>: DREWNO" | 15 logs of the world's wood (§11) | LAS | gathering | S |
| `w_<world>_mine` "<WORLD>: KOPANIE" | 30 blocks mined in the world | KOPALNIA | gathering | S |
| `w_<world>_fish` "<WORLD>: RYBY" | 5 fish caught in the world | ŁOWISKO | gathering | S |
| `w_<world>_walk` "<WORLD>: SPACER" | 3 walk finds while the world is chosen | SPACER | gathering | S |
| `w_<world>_mob` "<MOB> ×5" | 5 of the world's mob defeated | left screen | adventure | M |
| `w_<world>_animals` "<WORLD>: JAJKA" | every family of the world hatched (not Stone Caverns, Endless: none) | ZWIERZAKI | animals | M/B |
| `w_<world>_nature`, `_riddles`, `_count`, `_memory`, `_colours`, `_logic` | 3 rounds of the game **themed on the world** (its things, animals, mob, wood as the pictures) | AKADEMIA | learning | S |

World labels in titles are shortened to fit 18 characters: JASKINIE / CAVES (Lush Caves), GAJ / GROVE
(Cherry Grove), TAJGA / TAIGA.

## 6. Learning quests (196; full table A3)

| Family | Count | Title (PL / EN) | Goal | Size |
|---|---:|---|---|---|
| New game | 14 | NOWA GRA: <GRA> / NEW GAME: <GAME> | 1 round | S |
| Level practice | 70 | the level's skill: PEŁNE GODZINY / FULL HOURS, WPÓŁ DO / HALF PAST … | 5 rounds at that level | S |
| Level master | 70 | MISTRZ: <GRA> <L> / MASTER: <GAME> <L> | 15 rounds at that level | M |
| Game total | 14 | <GRA> ×30 / <GAME> ×30 | 30 rounds of the game | B |
| Lessons in total | 9 | 10, 25, 50, **100**, 200, 300, **500**, 750, **1 000** LEKCJI / LESSONS | Academy rounds in total | S–B, bold = diamond |
| Different games | 4 | 3, 5, 8, 12 RÓŻNE GRY / DIFFERENT GAMES | distinct games played | S/M |
| Learning levels | 4 | 5, 10, 20, 35 POZIOMÓW NAUKI / LEARNING LEVELS | game-levels finished the first time | M/B |
| Skill games | 4 | ZRĘCZNOŚĆ / SKILL GAMES ×3, 10, 25, 50 | skill-game rounds | S–B |
| Encyclopedia | 7 | 10 … 250 KART ENCYKL. / ENCYC. CARDS | cards filled (possession) | S–B |

Only the game-levels of the child's band are offered (band A gets 27 game-levels = 54 practice/master
quests, band B 41, band C 47).

## 7. Collection quests (80, passive; full table A4)

Animal families 3/6/11/16 + **all 22** · animals (variants) 10/25/50/86 · sheep colours 4/8/16 · presents
10/50/150/300 · feedings 25/100/300 · kinds of wood 3/6/11 · kinds of fish 2/4 · flowers 5/11/22 · rare
(walk-only) flowers 1/5/11 · blocks 100/500/1 000/2 500 · logs 100/300/1 000 · fish 50/200 · harvests
25/100/250 · walk finds 25/100/300 · mob kinds 3/6 + **all 11** · mobs 10/50/100/250 · house parts 3/6/11 +
**house with a tower** · decorations 5/10/20/30 · crafts 25/100/300 · furnace 50/200 · armour sets ×6
(wooden, stone, iron, golden, diamond, neverite — golden and neverite as items.md defines those tiers) · bow ·
crossbow · **Wycieczka, Wyprawa, Wielka wyprawa** (first day of each) · daily quests 10/30/**100**/**365**.

Rough completion (typical child): every family ~day 50 (level 23), every mob ~day 55 (level 25), house with
tower ~day 30–35, 2 500 blocks ~4 months, 300 presents ~7 months, all 86 animals ~21 months (64 colours at
~3 a month, §12).

## 8. Seasonal quests (12; table A5)

Northern-hemisphere seasons, local date, one window a month, return every year (proposal): New calendar
(1–14 Jan, calendar), Winter riddles (15 Jan–28 Feb, riddles themed on the taiga), Spring! (21 Mar–10 Apr,
plant 6), Earth Day (22 Apr–6 May, nature), May flowers (7–31 May, 5 flowers), Children's Day (1–14 Jun,
5 different games), Summer fishing (21 Jun–31 Jul, 15 fish), Night sky (August, clock or calendar), Back
to school (1–21 Sep, 15 Academy rounds), Autumn harvest (22 Sep–31 Oct, 3 pumpkins), Long evenings
(November, reading or letters), Winter cottage (December, 2 decorations). 7 of 12 are learning. A seasonal
quest whose section is off is skipped; the windows are long (2–6 weeks) so no child is rushed.

## 9. Daily quests (221 in the pool; table A6)

| Part of the pool | Count | Unlocks |
|---|---:|---|
| Learning: one game 2 or 3 rounds | 28 | level 1 (games of the band only) |
| Learning: two games, 1 round each | 91 | level 1 (both in the band) |
| Learning: encyclopedia (open 3 cards), skill games 2 rounds, "try something new" (a game not played for 7 days) | 3 | level 1 |
| Mine (blocks ×15/25/40; coal, copper, iron, lapis, gold, red dust, diamond) | 10 | 1–8 by tool tier |
| Woods (logs ×10/20, 10 woods ×8, apples ×3) | 13 | the wood's world |
| Fishing (fish ×5/10; cod, salmon, tropical, pufferfish, kelp) | 7 | 2–15 |
| Farm (plant 4, harvest 4, each of 6 crops, bone meal) | 9 | 3–6 |
| Animals (feed 3, feed 5, a present, feed each family ×2) | 25 | when the family is hatched |
| Fights (each of 11 mobs, two mobs) | 12 | the mob's level |
| Workshop (8 crafts, repair) and furnace (9 outputs) | 18 | 1–18 |
| Market (sell 5, buy seeds), house (rest, a new decoration), hero (eat something) | 5 | 1–3 |

**Rotation (proposal):** two decks per child, learning and other, each shuffled once by the child's seed
(the same Feistel permutation as the Academy, no list stored). Odd days take the next eligible learning daily,
even days the next eligible other daily (learning again if none is eligible); skip anything whose game or
section was used yesterday or is switched off. Newly unlocked dailies are inserted ahead of the deck position,
so they come up before anything repeats. A deck starts over only when it is used up.

**How long before a daily repeats** (all sections on; the other deck grows with level: 21 at level 1, 35 at 2,
58 at 5, 71 at 10, 98 at 24 — the child passes level 10 in about a week, so it never runs dry early):

| Band | Learning deck | Learning repeats after | Other deck (lv 24) | Other repeats after | Only the Academy on |
|---|---:|---:|---:|---:|---:|
| A 4–5 | 93 | **186 days** | 98 | 196 days | 93 days |
| B 6 / C 7–8 | 122 | **244 days** | 98 | 196 days | 122 days |

Walk dailies are left out on purpose: §1 "real activity is never judged" and GDD 15 "no step goals"; trips
stay a once-ever special. (The owner can add "1 walk find" dailies if wanted.)

## 10. Pace: what quests do to the level curve

Simulation (`quests_gen.py`): ~120 XP a day from §5's activities, board quests completed at the typical rates
of §5/§11 (10 Academy rounds, ~40 blocks, ~20 logs, ~10 fish, 2 fights, 4 feedings a day), 10 XP each.

| Variant | Level 10 | Level 20 | **Level 24 (last world)** | Level 30 |
|---|---:|---:|---:|---:|
| §5 pace without quest XP (reference; §5 says ~2 weeks / ~11 weeks) | day 14 | day 56 | **day 81** | day 127 |
| Earlier proposal: board 10 XP + daily 10 XP | day 8 | day 35 | day 51 | day 81 |
| **Owner decision 2026-12-17: board 10 XP + daily 5 XP** | day 11 | — | **day 68** | — |

The owner asked for lower quest XP "in a sensible way": with 10 XP a board quest and 5 XP a daily the
quests speed the curve by ~15 % (the last world after ~10 weeks instead of ~11.5), so they reward without
outrunning the §5 pace; learning keeps giving most of the XP.

## 11. Size on the band

| Part | Estimate |
|---|---:|
| Main and seasonal quests (two titles + goal code each, ~75 B) | ~7 KB |
| Patterned quests (world, learning, collection, dailies) built in code from small tables (world list, game list with level names — shared with the Academy — collection thresholds) | ~4 KB data + ~3 KB code |
| Quest engine (board, counters, decks, claim) | ~5 KB code |
| **Total** | **~19 KB** (of it ~8 KB code) |
| Save | claimed bitset 496 bits (62 B), 3 active {id, start value, accepted day}, daily {seed, position ×2, day, done}, seasonal years claimed, collection claimed — < 0.3 KB |

## 12. Owner decisions

1. **Daily quests** at all (§14 has a finite list only; GDD 14 forbids forced daily repeats): proposed as a
   gentle 4th row with no penalty, no streak, no trophy of its own. Reward 10 XP (the quest rule) or a smaller
   10 XP (§10).
2. **Pace:** with 10 XP quests the last world opens at ~7 weeks instead of ~11 (§10). Keep, or lower quest XP,
   or note the new pace in §5.
3. **Emeralds:** the finite list pays 4 135 emeralds (≈ 9 a day over 15 months) plus 5 a day from dailies —
   check against the TARG prices when TARG is built.
4. **Collection quests as a passive tab** (KOLEKCJE) instead of board slots.
5. **Board slot roles** (main / learning / world) and the **4th DZIŚ row**.
6. **Kinds for market, chest and encyclopedia** (copper, copper, blue) and the **4 extra diamond specials**.
7. **Seasonal quests** (12, northern-hemisphere dates, yearly return with a star).
8. **Walk dailies** left out (§9).

## Appendix — full quest tables

Columns: **Lv** = level from which it can be offered (house parts and eggs by their §5/§6 level); **Needs** =
sections that must be on (GAME_RULES §3 names; "left screen" = fights); **Bands** = age bands that get it
(academy-volume §4; "all" = not band-bound); **Reward** = XP, emeralds, trophy colour. Goals name counters;
item ids as in `docs/content/items.md`.

### A1. Main quests (78)

| id | Lv | PL | EN | Goal | Needs | Bands | Reward |
|---|---|---|---|---|---|---|---|
| `main_01` | 1 | PIERWSZA LEKCJA | FIRST LESSON | Academy rounds (any game) = 1 | AKADEMIA | all | 10 XP, 5 em, blue |
| `main_02` | 1 | PIERWSZE BLOKI | FIRST BLOCKS | blocks mined = 10 | KOPALNIA | all | 10 XP, 5 em, copper |
| `main_03` | 1 | DREWNO NA START | WOOD TO START | logs chopped = 5 | LAS | all | 10 XP, 5 em, copper |
| `main_04` | 1 | DESKI I PATYKI | PLANKS AND STICKS | `*_planks` + `stick` crafted | WARSZTAT | all | 10 XP, 5 em, gold |
| `main_05` | 1 | ODPOCZYNEK | A GOOD REST | rest in the house = 1 | DOM | all | 10 XP, 5 em, gold |
| `main_06` | 1 | SKRZYNIA DNIA | DAILY CHEST | daily chest opened = 1 | SKRZYNIA | all | 10 XP, 5 em, copper |
| `main_07` | 1 | LICZĘ Z BOHATEREM | COUNT WITH ME | 2 rounds of COUNTING | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_08` | 2 | PIERWSZA RYBA | FIRST FISH | fish caught = 3 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `main_09` | 2 | PIERWSZE JAJKO | FIRST EGG | animal hatched = 1 | ZWIERZAKI | all | 10 XP, 5 em, green |
| `main_10` | 2 | PEŁNA MISKA | FULL BOWL | present from a full animal = 1 | ZWIERZAKI | all | 10 XP, 5 em, green |
| `main_11` | 2 | ZOMBIE NA ŁĄCE | ZOMBIE IN SIGHT | 1 `zombie` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_12` | 2 | NA TARGU | AT THE MARKET | items sold = 5 | TARG | all | 10 XP, 5 em, copper |
| `main_13` | 2 | GANEK | WOOD PORCH | house part `porch` built | DOM | all | 10 XP, 10 em, gold |
| `main_14` | 2 | ZEGAR NA WIEŻY | TOWER CLOCK | 2 rounds of CLOCK | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_15` | 3 | BRZOZOWY LAS | BIRCH WOODS | 10 `birch_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_16` | 3 | PIERWSZE ZASIEWY | FIRST SOWING | seeds planted = 4 | FARMA | all | 10 XP, 5 em, copper |
| `main_17` | 3 | ŻNIWA | HARVEST TIME | plots harvested = 4 | FARMA | all | 10 XP, 5 em, copper |
| `main_18` | 3 | PIERWSZY CHLEB | FIRST BREAD | `bread` crafted | WARSZTAT + FARMA | all | 10 XP, 5 em, gold |
| `main_19` | 3 | WZORY KOWALA | SMITH'S PATTERNS | 2 rounds of PATTERNS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_20` | 4 | KAMIENNY MIECZ | STONE SWORD | `stone_sword` crafted | WARSZTAT | all | 10 XP, 5 em, gold |
| `main_21` | 4 | PAJĄK | SPIDER | 1 `spider` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_22` | 4 | KAMIENNE ŚCIANY | STONE WALLS | house part `stone_walls` built | DOM | all | 10 XP, 10 em, gold |
| `main_23` | 4 | LITERKI | LETTER HUNT | 2 rounds of LETTERS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_24` | 5 | ROZPAL PIEC | LIGHT THE FURNACE | furnace items = 8 | WARSZTAT | all | 10 XP, 5 em, gold |
| `main_25` | 5 | W GŁĄB KOPALNI | DEEP MINE | blocks mined in mine = 20 | KOPALNIA | all | 10 XP, 5 em, copper |
| `main_26` | 5 | ŻELAZNY KILOF | IRON PICKAXE | `iron_pickaxe` crafted | WARSZTAT | all | 10 XP, 5 em, gold |
| `main_27` | 5 | PAMIĘĆ SKRZYNI | CHEST MEMORY | 2 rounds of MEMORY | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_28` | 6 | SZKIELET | SKELETON | 2 `skeleton` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_29` | 6 | PŁOT | FENCE | house part `fence` built | DOM | all | 10 XP, 10 em, gold |
| `main_30` | 6 | JAKI DZIŚ DZIEŃ? | WHAT DAY IS IT? | 2 rounds of CALENDAR | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_31` | 7 | BUJNE JASKINIE | LUSH CAVES | 10 `dark_oak_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_32` | 7 | GDZIE KTO MIESZKA | WHO LIVES WHERE | 2 rounds of NATURE | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_33` | 7 | NOWY PRZYJACIEL | NEW FRIEND | feedings = 5 | ZWIERZAKI | all | 10 XP, 5 em, green |
| `main_34` | 8 | LAMPY | LAMPS | house part `lamps` built | DOM | all | 10 XP, 10 em, gold |
| `main_35` | 8 | CEGLANY DOM | BRICK HOUSE | house part `brick_walls` built | DOM | all | 10 XP, 10 em, gold |
| `main_36` | 8 | GLUCIAK | SLIMEY | 2 `slimey` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_37` | 9 | ŚNIEŻNA TAJGA | SNOWY TAIGA | 10 `spruce_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_38` | 9 | ZGADNIJ, KTO TO | GUESS WHO | 2 rounds of RIDDLES | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_39` | 10 | PIĘTRO | UPPER FLOOR | house part `upper_floor` built | DOM | all | 10 XP, 10 em, gold |
| `main_40` | 10 | SZRONIAK | FROSTRAY | 2 `frostray` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_41` | 10 | MAŁY SKLEPIK | LITTLE SHOP | 2 rounds of SHOP | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_42` | 11 | RYBY Z DŻUNGLI | JUNGLE FISH | 3 `tropical_fish` caught | ŁOWISKO | all | 10 XP, 5 em, copper |
| `main_43` | 11 | ROBOT LOGIK | ROBOT LOGIC | 2 rounds of LOGIC | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_44` | 12 | CREEPY | CREEPY | 2 `creepy` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_45` | 12 | DUŻE OKNA | BIG WINDOWS | house part `big_windows` built | DOM | all | 10 XP, 10 em, gold |
| `main_46` | 12 | SZEŚĆ GRZĄDEK | SIX PLOTS | plots harvested = 6 | FARMA | all | 10 XP, 5 em, copper |
| `main_47` | 12 | MISTRZ LICZENIA | COUNTING MASTER | 5 rounds of COUNTING at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_48` | 13 | AKACJE | ACACIA TREES | 10 `acacia_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_49` | 13 | PIERWSZE ZDANIA | FIRST SENTENCES | 2 rounds of READING | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `main_50` | 14 | WIEŻA | TOWER | house part `tower` built | DOM | all | 10 XP, 10 em, gold |
| `main_51` | 14 | PIASKUN | SANDMAN | 2 `sandman` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_52` | 14 | MISTRZ WZORÓW | PATTERN MASTER | 5 rounds of PATTERNS at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_53` | 15 | ROZDYMKA | PUFFERFISH | 1 `pufferfish` caught | ŁOWISKO | all | 10 XP, 5 em, copper |
| `main_54` | 15 | TĘCZA | RAINBOW | 2 rounds of COLOURS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_55` | 16 | UTOPEK | SUNKEN | 2 `sunken` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_56` | 16 | SŁÓWKA Z PODRÓŻY | TRAVEL WORDS | 2 rounds of WORDS | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `main_57` | 17 | WIŚNIOWY GAJ | CHERRY GROVE | 10 `cherry_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_58` | 17 | MIÓD | HONEY | 1 present from `bee` | ZWIERZAKI | all | 10 XP, 5 em, green |
| `main_59` | 17 | MISTRZ PAMIĘCI | MEMORY MASTER | 5 rounds of MEMORY at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_60` | 18 | ZEFIR | ZEPHYR | 2 `zephyr` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_61` | 18 | OGRÓD I STAW | GARDEN AND POND | house part `garden` built | DOM | all | 10 XP, 10 em, gold |
| `main_62` | 18 | MISTRZ ZAGADEK | RIDDLE MASTER | 5 rounds of RIDDLES at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_63` | 19 | DIAMENTOWY MIECZ | DIAMOND SWORD | `diamond_sword` crafted | WARSZTAT | all | 10 XP, 10 em, gold |
| `main_64` | 19 | WIELKIE RACHUNKI | BIG SUMS | 5 rounds of SUMS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_65` | 20 | W KRAINIE NEVER | INTO THE NEVER | blocks mined in never = 20 | KOPALNIA | all | 10 XP, 5 em, copper |
| `main_66` | 20 | PRADAWNA RUDA | ANCIENT ORE | 1 `ancient_ore` mined | KOPALNIA | all | 10 XP, 10 em, copper |
| `main_67` | 20 | MISTRZ PRZYRODY | NATURE MASTER | 5 rounds of NATURE at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_68` | 21 | ŻAREK | EMBER | 2 `ember` defeated | left screen | all | 10 XP, 5 em, silver |
| `main_69` | 21 | NEWERYT | NEVERITE | `neverite_ingot` crafted | WARSZTAT | all | 10 XP, 10 em, gold |
| `main_70` | 21 | MISTRZ KOLORÓW | COLOUR MASTER | 5 rounds of COLOURS at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_71` | 22 | MIECZ Z NEWERYTU | NEVERITE SWORD | `neverite_sword` crafted | WARSZTAT | all | 10 XP, 10 em, gold |
| `main_72` | 22 | WIELKA NAUKA | BIG LEARNING | Academy rounds (any game) = 10 | AKADEMIA | all | 10 XP, 10 em, blue |
| `main_73` | 23 | MISTRZ ZEGARA | CLOCK MASTER | 5 rounds of CLOCK at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_74` | 24 | PURPUROWE DRZEWA | PURPURA TREES | 10 `purpura_log` chopped | LAS | all | 10 XP, 5 em, copper |
| `main_75` | 24 | WSZYSTKIE ŚWIATY | ALL WORLDS | worlds open = 11 | — | all | 10 XP, 20 em, diamond |
| `main_76` | 24 | MISTRZ LOGIKI | LOGIC MASTER | 5 rounds of LOGIC at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `main_77` | 25 | WANDERMAN | WANDERMAN | 3 `wanderman` defeated | left screen | all | 10 XP, 10 em, silver |
| `main_78` | 25 | MISTRZ LITER | LETTER MASTER | 5 rounds of LETTERS at its top level in the band | AKADEMIA | A,B,C | 10 XP, 5 em, blue |

### A2. World quests (130)

| id | Lv | PL | EN | Goal | Needs | Bands | Reward |
|---|---|---|---|---|---|---|---|
| `w_plains_wood` | 1 | RÓWNINY: DREWNO | PLAINS: WOOD | 15 `oak_log` chopped in plains | LAS | all | 10 XP, 5 em, copper |
| `w_plains_mine` | 1 | RÓWNINY: KOPANIE | PLAINS: DIGGING | blocks mined in plains = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_plains_fish` | 1 | RÓWNINY: RYBY | PLAINS: FISH | fish caught in plains = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_plains_mob` | 2 | ZOMBIE ×5 | ZOMBIE ×5 | 5 `zombie` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_plains_animals` | 10 | RÓWNINY: JAJKA | PLAINS: EGGS | families hatched: chicken, cow, sheep, pig, horse, cat | ZWIERZAKI | all | 10 XP, 20 em, green |
| `w_plains_walk` | 1 | RÓWNINY: SPACER | PLAINS: WALK | walk finds in plains = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_plains_nature` | 1 | RÓWNINY: PRZYRODA | PLAINS: NATURE | 3 rounds of NATURE (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_plains_riddles` | 1 | RÓWNINY: ZAGADKI | PLAINS: RIDDLES | 3 rounds of RIDDLES (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_plains_count` | 1 | RÓWNINY: LICZENIE | PLAINS: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_plains_memory` | 1 | RÓWNINY: PAMIĘĆ | PLAINS: MEMORY | 3 rounds of MEMORY (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_plains_colours` | 1 | RÓWNINY: KOLORY | PLAINS: COLOURS | 3 rounds of COLOURS (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_plains_logic` | 1 | RÓWNINY: LOGIKA | PLAINS: LOGIC | 3 rounds of LOGIC (themed: plains) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_wood` | 3 | LAS: DREWNO | FOREST: WOOD | 15 `birch_log` chopped in forest | LAS | all | 10 XP, 5 em, copper |
| `w_forest_mine` | 3 | LAS: KOPANIE | FOREST: DIGGING | blocks mined in forest = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_forest_fish` | 3 | LAS: RYBY | FOREST: FISH | fish caught in forest = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_forest_mob` | 4 | PAJĄK ×5 | SPIDER ×5 | 5 `spider` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_forest_animals` | 14 | LAS: JAJKA | FOREST: EGGS | families hatched: wolf, fox, rabbit | ZWIERZAKI | all | 10 XP, 20 em, green |
| `w_forest_walk` | 3 | LAS: SPACER | FOREST: WALK | walk finds in forest = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_forest_nature` | 3 | LAS: PRZYRODA | FOREST: NATURE | 3 rounds of NATURE (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_riddles` | 3 | LAS: ZAGADKI | FOREST: RIDDLES | 3 rounds of RIDDLES (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_count` | 3 | LAS: LICZENIE | FOREST: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_memory` | 3 | LAS: PAMIĘĆ | FOREST: MEMORY | 3 rounds of MEMORY (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_colours` | 3 | LAS: KOLORY | FOREST: COLOURS | 3 rounds of COLOURS (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_forest_logic` | 3 | LAS: LOGIKA | FOREST: LOGIC | 3 rounds of LOGIC (themed: forest) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_wood` | 5 | KOPALNIA: DREWNO | MINE: WOOD | 15 `dark_oak_log` chopped in mine | LAS | all | 10 XP, 5 em, copper |
| `w_mine_mine` | 5 | KOPALNIA: KOPANIE | MINE: DIGGING | blocks mined in mine = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_mine_fish` | 5 | KOPALNIA: RYBY | MINE: FISH | fish caught in mine = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_mine_mob` | 6 | SZKIELET ×5 | SKELETON ×5 | 5 `skeleton` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_mine_walk` | 5 | KOPALNIA: SPACER | MINE: WALK | walk finds in mine = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_mine_nature` | 5 | KOPALNIA: PRZYRODA | MINE: NATURE | 3 rounds of NATURE (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_riddles` | 5 | KOPALNIA: ZAGADKI | MINE: RIDDLES | 3 rounds of RIDDLES (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_count` | 5 | KOPALNIA: LICZENIE | MINE: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_memory` | 5 | KOPALNIA: PAMIĘĆ | MINE: MEMORY | 3 rounds of MEMORY (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_colours` | 5 | KOPALNIA: KOLORY | MINE: COLOURS | 3 rounds of COLOURS (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_mine_logic` | 5 | KOPALNIA: LOGIKA | MINE: LOGIC | 3 rounds of LOGIC (themed: mine) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_wood` | 7 | JASKINIE: DREWNO | CAVES: WOOD | 15 `dark_oak_log` chopped in lush | LAS | all | 10 XP, 5 em, copper |
| `w_lush_mine` | 7 | JASKINIE: KOPANIE | CAVES: DIGGING | blocks mined in lush = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_lush_fish` | 7 | JASKINIE: RYBY | CAVES: FISH | fish caught in lush = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_lush_mob` | 8 | GLUCIAK ×5 | SLIMEY ×5 | 5 `slimey` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_lush_animals` | 16 | JASKINIE: JAJKA | CAVES: EGGS | families hatched: axolotl, frog | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_lush_walk` | 7 | JASKINIE: SPACER | CAVES: WALK | walk finds in lush = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_lush_nature` | 7 | JASKINIE: PRZYRODA | CAVES: NATURE | 3 rounds of NATURE (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_riddles` | 7 | JASKINIE: ZAGADKI | CAVES: RIDDLES | 3 rounds of RIDDLES (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_count` | 7 | JASKINIE: LICZENIE | CAVES: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_memory` | 7 | JASKINIE: PAMIĘĆ | CAVES: MEMORY | 3 rounds of MEMORY (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_colours` | 7 | JASKINIE: KOLORY | CAVES: COLOURS | 3 rounds of COLOURS (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_lush_logic` | 7 | JASKINIE: LOGIKA | CAVES: LOGIC | 3 rounds of LOGIC (themed: lush) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_wood` | 9 | TAJGA: DREWNO | TAIGA: WOOD | 15 `spruce_log` chopped in snow | LAS | all | 10 XP, 5 em, copper |
| `w_snow_mine` | 9 | TAJGA: KOPANIE | TAIGA: DIGGING | blocks mined in snow = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_snow_fish` | 9 | TAJGA: RYBY | TAIGA: FISH | fish caught in snow = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_snow_mob` | 10 | SZRONIAK ×5 | FROSTRAY ×5 | 5 `frostray` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_snow_animals` | 18 | TAJGA: JAJKA | TAIGA: EGGS | families hatched: goat, polar_bear | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_snow_walk` | 9 | TAJGA: SPACER | TAIGA: WALK | walk finds in snow = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_snow_nature` | 9 | TAJGA: PRZYRODA | TAIGA: NATURE | 3 rounds of NATURE (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_riddles` | 9 | TAJGA: ZAGADKI | TAIGA: RIDDLES | 3 rounds of RIDDLES (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_count` | 9 | TAJGA: LICZENIE | TAIGA: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_memory` | 9 | TAJGA: PAMIĘĆ | TAIGA: MEMORY | 3 rounds of MEMORY (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_colours` | 9 | TAJGA: KOLORY | TAIGA: COLOURS | 3 rounds of COLOURS (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_snow_logic` | 9 | TAJGA: LOGIKA | TAIGA: LOGIC | 3 rounds of LOGIC (themed: snow) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_wood` | 11 | DŻUNGLA: DREWNO | JUNGLE: WOOD | 15 `jungle_log` chopped in jungle | LAS | all | 10 XP, 5 em, copper |
| `w_jungle_mine` | 11 | DŻUNGLA: KOPANIE | JUNGLE: DIGGING | blocks mined in jungle = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_jungle_fish` | 11 | DŻUNGLA: RYBY | JUNGLE: FISH | fish caught in jungle = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_jungle_mob` | 12 | CREEPY ×5 | CREEPY ×5 | 5 `creepy` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_jungle_animals` | 19 | DŻUNGLA: JAJKA | JUNGLE: EGGS | families hatched: parrot, panda | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_jungle_walk` | 11 | DŻUNGLA: SPACER | JUNGLE: WALK | walk finds in jungle = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_jungle_nature` | 11 | DŻUNGLA: PRZYRODA | JUNGLE: NATURE | 3 rounds of NATURE (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_riddles` | 11 | DŻUNGLA: ZAGADKI | JUNGLE: RIDDLES | 3 rounds of RIDDLES (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_count` | 11 | DŻUNGLA: LICZENIE | JUNGLE: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_memory` | 11 | DŻUNGLA: PAMIĘĆ | JUNGLE: MEMORY | 3 rounds of MEMORY (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_colours` | 11 | DŻUNGLA: KOLORY | JUNGLE: COLOURS | 3 rounds of COLOURS (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_jungle_logic` | 11 | DŻUNGLA: LOGIKA | JUNGLE: LOGIC | 3 rounds of LOGIC (themed: jungle) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_wood` | 13 | PUSTYNIA: DREWNO | DESERT: WOOD | 15 `acacia_log` chopped in desert | LAS | all | 10 XP, 5 em, copper |
| `w_desert_mine` | 13 | PUSTYNIA: KOPANIE | DESERT: DIGGING | blocks mined in desert = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_desert_fish` | 13 | PUSTYNIA: RYBY | DESERT: FISH | fish caught in desert = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_desert_mob` | 14 | PIASKUN ×5 | SANDMAN ×5 | 5 `sandman` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_desert_animals` | 21 | PUSTYNIA: JAJKA | DESERT: EGGS | families hatched: camel, llama | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_desert_walk` | 13 | PUSTYNIA: SPACER | DESERT: WALK | walk finds in desert = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_desert_nature` | 13 | PUSTYNIA: PRZYRODA | DESERT: NATURE | 3 rounds of NATURE (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_riddles` | 13 | PUSTYNIA: ZAGADKI | DESERT: RIDDLES | 3 rounds of RIDDLES (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_count` | 13 | PUSTYNIA: LICZENIE | DESERT: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_memory` | 13 | PUSTYNIA: PAMIĘĆ | DESERT: MEMORY | 3 rounds of MEMORY (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_colours` | 13 | PUSTYNIA: KOLORY | DESERT: COLOURS | 3 rounds of COLOURS (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_desert_logic` | 13 | PUSTYNIA: LOGIKA | DESERT: LOGIC | 3 rounds of LOGIC (themed: desert) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_wood` | 15 | OCEAN: DREWNO | OCEAN: WOOD | 15 `mangrove_log` chopped in ocean | LAS | all | 10 XP, 5 em, copper |
| `w_ocean_mine` | 15 | OCEAN: KOPANIE | OCEAN: DIGGING | blocks mined in ocean = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_ocean_fish` | 15 | OCEAN: RYBY | OCEAN: FISH | fish caught in ocean = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_ocean_mob` | 16 | UTOPEK ×5 | SUNKEN ×5 | 5 `sunken` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_ocean_animals` | 23 | OCEAN: JAJKA | OCEAN: EGGS | families hatched: fish, turtle, dolphin | ZWIERZAKI | all | 10 XP, 20 em, green |
| `w_ocean_walk` | 15 | OCEAN: SPACER | OCEAN: WALK | walk finds in ocean = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_ocean_nature` | 15 | OCEAN: PRZYRODA | OCEAN: NATURE | 3 rounds of NATURE (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_riddles` | 15 | OCEAN: ZAGADKI | OCEAN: RIDDLES | 3 rounds of RIDDLES (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_count` | 15 | OCEAN: LICZENIE | OCEAN: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_memory` | 15 | OCEAN: PAMIĘĆ | OCEAN: MEMORY | 3 rounds of MEMORY (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_colours` | 15 | OCEAN: KOLORY | OCEAN: COLOURS | 3 rounds of COLOURS (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_ocean_logic` | 15 | OCEAN: LOGIKA | OCEAN: LOGIC | 3 rounds of LOGIC (themed: ocean) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_wood` | 17 | GAJ: DREWNO | GROVE: WOOD | 15 `cherry_log` chopped in cherry | LAS | all | 10 XP, 5 em, copper |
| `w_cherry_mine` | 17 | GAJ: KOPANIE | GROVE: DIGGING | blocks mined in cherry = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_cherry_fish` | 17 | GAJ: RYBY | GROVE: FISH | fish caught in cherry = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_cherry_mob` | 18 | ZEFIR ×5 | ZEPHYR ×5 | 5 `zephyr` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_cherry_animals` | 17 | GAJ: JAJKA | GROVE: EGGS | families hatched: bee | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_cherry_walk` | 17 | GAJ: SPACER | GROVE: WALK | walk finds in cherry = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_cherry_nature` | 17 | GAJ: PRZYRODA | GROVE: NATURE | 3 rounds of NATURE (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_riddles` | 17 | GAJ: ZAGADKI | GROVE: RIDDLES | 3 rounds of RIDDLES (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_count` | 17 | GAJ: LICZENIE | GROVE: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_memory` | 17 | GAJ: PAMIĘĆ | GROVE: MEMORY | 3 rounds of MEMORY (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_colours` | 17 | GAJ: KOLORY | GROVE: COLOURS | 3 rounds of COLOURS (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_cherry_logic` | 17 | GAJ: LOGIKA | GROVE: LOGIC | 3 rounds of LOGIC (themed: cherry) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_wood` | 20 | NEVER: DREWNO | NEVER: WOOD | 15 `crimson_log` chopped in never | LAS | all | 10 XP, 5 em, copper |
| `w_never_mine` | 20 | NEVER: KOPANIE | NEVER: DIGGING | blocks mined in never = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_never_fish` | 20 | NEVER: RYBY | NEVER: FISH | fish caught in never = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_never_mob` | 21 | ŻAREK ×5 | EMBER ×5 | 5 `ember` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_never_animals` | 20 | NEVER: JAJKA | NEVER: EGGS | families hatched: fire_salamander | ZWIERZAKI | all | 10 XP, 10 em, green |
| `w_never_walk` | 20 | NEVER: SPACER | NEVER: WALK | walk finds in never = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_never_nature` | 20 | NEVER: PRZYRODA | NEVER: NATURE | 3 rounds of NATURE (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_riddles` | 20 | NEVER: ZAGADKI | NEVER: RIDDLES | 3 rounds of RIDDLES (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_count` | 20 | NEVER: LICZENIE | NEVER: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_memory` | 20 | NEVER: PAMIĘĆ | NEVER: MEMORY | 3 rounds of MEMORY (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_colours` | 20 | NEVER: KOLORY | NEVER: COLOURS | 3 rounds of COLOURS (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_never_logic` | 20 | NEVER: LOGIKA | NEVER: LOGIC | 3 rounds of LOGIC (themed: never) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_wood` | 24 | ENDLESS: DREWNO | ENDLESS: WOOD | 15 `purpura_log` chopped in endless | LAS | all | 10 XP, 5 em, copper |
| `w_endless_mine` | 24 | ENDLESS: KOPANIE | ENDLESS: DIGGING | blocks mined in endless = 30 | KOPALNIA | all | 10 XP, 5 em, copper |
| `w_endless_fish` | 24 | ENDLESS: RYBY | ENDLESS: FISH | fish caught in endless = 5 | ŁOWISKO | all | 10 XP, 5 em, copper |
| `w_endless_mob` | 25 | WANDERMAN ×5 | WANDERMAN ×5 | 5 `wanderman` defeated | left screen | all | 10 XP, 10 em, silver |
| `w_endless_walk` | 24 | ENDLESS: SPACER | ENDLESS: WALK | walk finds in endless = 3 | SPACER | all | 10 XP, 5 em, copper |
| `w_endless_nature` | 24 | ENDLESS: PRZYRODA | ENDLESS: NATURE | 3 rounds of NATURE (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_riddles` | 24 | ENDLESS: ZAGADKI | ENDLESS: RIDDLES | 3 rounds of RIDDLES (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_count` | 24 | ENDLESS: LICZENIE | ENDLESS: COUNTING | 3 rounds of COUNTING/SUMS/SHOP (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_memory` | 24 | ENDLESS: PAMIĘĆ | ENDLESS: MEMORY | 3 rounds of MEMORY (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_colours` | 24 | ENDLESS: KOLORY | ENDLESS: COLOURS | 3 rounds of COLOURS (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `w_endless_logic` | 24 | ENDLESS: LOGIKA | ENDLESS: LOGIC | 3 rounds of LOGIC (themed: endless) | AKADEMIA | A,B,C | 10 XP, 5 em, blue |

### A3. Learning quests (196)

| id | Lv | PL | EN | Goal | Needs | Bands | Reward |
|---|---|---|---|---|---|---|---|
| `l_count_1` | 1 | LICZĘ DO 5 | COUNT TO 5 | 5 rounds of COUNTING level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_count_1_m` | 1 | MISTRZ: LICZENIE 1 | MASTER: COUNTING 1 | 15 rounds of COUNTING level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_count_2` | 1 | LICZĘ DO 10 | COUNT TO 10 | 5 rounds of COUNTING level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_count_2_m` | 1 | MISTRZ: LICZENIE 2 | MASTER: COUNTING 2 | 15 rounds of COUNTING level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_count_3` | 1 | WIĘCEJ CZY MNIEJ | MORE OR FEWER | 5 rounds of COUNTING level 3 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_count_3_m` | 1 | MISTRZ: LICZENIE 3 | MASTER: COUNTING 3 | 15 rounds of COUNTING level 3 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_count_4` | 1 | LICZĘ DO 20 | COUNT TO 20 | 5 rounds of COUNTING level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_count_4_m` | 1 | MISTRZ: LICZENIE 4 | MASTER: COUNTING 4 | 15 rounds of COUNTING level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_count_5` | 1 | LICZBY DO 100 | NUMBERS TO 100 | 5 rounds of COUNTING level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_count_5_m` | 1 | MISTRZ: LICZENIE 5 | MASTER: COUNTING 5 | 15 rounds of COUNTING level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_count_first` | 1 | NOWA GRA: LICZENIE | NEW GAME: COUNTING | 1 round of COUNTING | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_count_30` | 1 | LICZENIE ×30 | COUNTING ×30 | 30 rounds of COUNTING | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_math_1` | 1 | DODAJĘ DO 5 | ADD TO 5 | 5 rounds of SUMS level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_math_1_m` | 1 | MISTRZ: RACHUNKI 1 | MASTER: SUMS 1 | 15 rounds of SUMS level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_math_2` | 1 | RACHUNKI DO 10 | SUMS TO 10 | 5 rounds of SUMS level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_math_2_m` | 1 | MISTRZ: RACHUNKI 2 | MASTER: SUMS 2 | 15 rounds of SUMS level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_math_3` | 1 | RACHUNKI DO 20 | SUMS TO 20 | 5 rounds of SUMS level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_math_3_m` | 1 | MISTRZ: RACHUNKI 3 | MASTER: SUMS 3 | 15 rounds of SUMS level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_math_4` | 1 | DZIESIĄTKI | TENS AND ONES | 5 rounds of SUMS level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_math_4_m` | 1 | MISTRZ: RACHUNKI 4 | MASTER: SUMS 4 | 15 rounds of SUMS level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_math_5` | 1 | RACHUNKI DO 100 | SUMS TO 100 | 5 rounds of SUMS level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_math_5_m` | 1 | MISTRZ: RACHUNKI 5 | MASTER: SUMS 5 | 15 rounds of SUMS level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_math_first` | 1 | NOWA GRA: RACHUNKI | NEW GAME: SUMS | 1 round of SUMS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_math_30` | 1 | RACHUNKI ×30 | SUMS ×30 | 30 rounds of SUMS | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_shop_1` | 1 | PŁACĘ DO 5 | PAY UP TO 5 | 5 rounds of SHOP level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_shop_1_m` | 1 | MISTRZ: SKLEPIK 1 | MASTER: SHOP 1 | 15 rounds of SHOP level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_shop_2` | 1 | CZY MNIE STAĆ? | CAN I BUY IT? | 5 rounds of SHOP level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_shop_2_m` | 1 | MISTRZ: SKLEPIK 2 | MASTER: SHOP 2 | 15 rounds of SHOP level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_shop_3` | 1 | DWIE RZECZY | TWO THINGS | 5 rounds of SHOP level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_shop_3_m` | 1 | MISTRZ: SKLEPIK 3 | MASTER: SHOP 3 | 15 rounds of SHOP level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_shop_4` | 1 | RESZTA | CHANGE | 5 rounds of SHOP level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_shop_4_m` | 1 | MISTRZ: SKLEPIK 4 | MASTER: SHOP 4 | 15 rounds of SHOP level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_shop_5` | 1 | DUŻE ZAKUPY | BIG SHOPPING | 5 rounds of SHOP level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_shop_5_m` | 1 | MISTRZ: SKLEPIK 5 | MASTER: SHOP 5 | 15 rounds of SHOP level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_shop_first` | 1 | NOWA GRA: SKLEPIK | NEW GAME: SHOP | 1 round of SHOP | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_shop_30` | 1 | SKLEPIK ×30 | SHOP ×30 | 30 rounds of SHOP | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_clock_1` | 1 | PEŁNE GODZINY | FULL HOURS | 5 rounds of CLOCK level 1 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_clock_1_m` | 1 | MISTRZ: ZEGAR 1 | MASTER: CLOCK 1 | 15 rounds of CLOCK level 1 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_clock_2` | 1 | WPÓŁ DO | HALF PAST | 5 rounds of CLOCK level 2 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_clock_2_m` | 1 | MISTRZ: ZEGAR 2 | MASTER: CLOCK 2 | 15 rounds of CLOCK level 2 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_clock_3` | 1 | KWADRANSE | QUARTERS | 5 rounds of CLOCK level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_clock_3_m` | 1 | MISTRZ: ZEGAR 3 | MASTER: CLOCK 3 | 15 rounds of CLOCK level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_clock_4` | 1 | CO 5 MINUT | FIVE MINUTES | 5 rounds of CLOCK level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_clock_4_m` | 1 | MISTRZ: ZEGAR 4 | MASTER: CLOCK 4 | 15 rounds of CLOCK level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_clock_5` | 1 | ILE CZASU MINĘŁO? | HOW LONG? | 5 rounds of CLOCK level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_clock_5_m` | 1 | MISTRZ: ZEGAR 5 | MASTER: CLOCK 5 | 15 rounds of CLOCK level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_clock_first` | 1 | NOWA GRA: ZEGAR | NEW GAME: CLOCK | 1 round of CLOCK | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_clock_30` | 1 | ZEGAR ×30 | CLOCK ×30 | 30 rounds of CLOCK | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_calendar_1` | 1 | PORY DNIA | TIMES OF DAY | 5 rounds of CALENDAR level 1 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_calendar_1_m` | 1 | MISTRZ: KALEND. 1 | MASTER: CALENDAR 1 | 15 rounds of CALENDAR level 1 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_calendar_2` | 1 | DNI TYGODNIA | DAYS OF THE WEEK | 5 rounds of CALENDAR level 2 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_calendar_2_m` | 1 | MISTRZ: KALEND. 2 | MASTER: CALENDAR 2 | 15 rounds of CALENDAR level 2 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_calendar_3` | 1 | MIESIĄCE | MONTHS | 5 rounds of CALENDAR level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_calendar_3_m` | 1 | MISTRZ: KALEND. 3 | MASTER: CALENDAR 3 | 15 rounds of CALENDAR level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_calendar_4` | 1 | KARTKA KALENDARZA | CALENDAR PAGE | 5 rounds of CALENDAR level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_calendar_4_m` | 1 | MISTRZ: KALEND. 4 | MASTER: CALENDAR 4 | 15 rounds of CALENDAR level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_calendar_5` | 1 | ILE DNI? | HOW MANY DAYS? | 5 rounds of CALENDAR level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_calendar_5_m` | 1 | MISTRZ: KALEND. 5 | MASTER: CALENDAR 5 | 15 rounds of CALENDAR level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_calendar_first` | 1 | NOWA GRA: KALEND. | NEW GAME: CALENDAR | 1 round of CALENDAR | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_calendar_30` | 1 | KALEND. ×30 | CALENDAR ×30 | 30 rounds of CALENDAR | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_patterns_1` | 1 | KSZTAŁTY | SHAPES | 5 rounds of PATTERNS level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_patterns_1_m` | 1 | MISTRZ: WZORY 1 | MASTER: PATTERNS 1 | 15 rounds of PATTERNS level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_patterns_2` | 1 | WZÓR AB | AB PATTERN | 5 rounds of PATTERNS level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_patterns_2_m` | 1 | MISTRZ: WZORY 2 | MASTER: PATTERNS 2 | 15 rounds of PATTERNS level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_patterns_3` | 1 | WZORY ABC | ABC PATTERNS | 5 rounds of PATTERNS level 3 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_patterns_3_m` | 1 | MISTRZ: WZORY 3 | MASTER: PATTERNS 3 | 15 rounds of PATTERNS level 3 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_patterns_4` | 1 | KOLOR I KSZTAŁT | COLOUR AND SHAPE | 5 rounds of PATTERNS level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_patterns_4_m` | 1 | MISTRZ: WZORY 4 | MASTER: PATTERNS 4 | 15 rounds of PATTERNS level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_patterns_5` | 1 | MAGICZNY KWADRAT | MAGIC SQUARE | 5 rounds of PATTERNS level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_patterns_5_m` | 1 | MISTRZ: WZORY 5 | MASTER: PATTERNS 5 | 15 rounds of PATTERNS level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_patterns_first` | 1 | NOWA GRA: WZORY | NEW GAME: PATTERNS | 1 round of PATTERNS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_patterns_30` | 1 | WZORY ×30 | PATTERNS ×30 | 30 rounds of PATTERNS | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_letters_1` | 1 | TAKIE SAME LITERY | SAME LETTERS | 5 rounds of LETTERS level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_letters_1_m` | 1 | MISTRZ: LITERY 1 | MASTER: LETTERS 1 | 15 rounds of LETTERS level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_letters_2` | 1 | PIERWSZA LITERA | FIRST LETTER | 5 rounds of LETTERS level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_letters_2_m` | 1 | MISTRZ: LITERY 2 | MASTER: LETTERS 2 | 15 rounds of LETTERS level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_letters_3` | 1 | BRAKUJĄCA LITERA | MISSING LETTER | 5 rounds of LETTERS level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_letters_3_m` | 1 | MISTRZ: LITERY 3 | MASTER: LETTERS 3 | 15 rounds of LETTERS level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_letters_4` | 1 | UKŁADAM SŁOWA | BUILD WORDS | 5 rounds of LETTERS level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_letters_4_m` | 1 | MISTRZ: LITERY 4 | MASTER: LETTERS 4 | 15 rounds of LETTERS level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_letters_5` | 1 | PISOWNIA | SPELLING | 5 rounds of LETTERS level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_letters_5_m` | 1 | MISTRZ: LITERY 5 | MASTER: LETTERS 5 | 15 rounds of LETTERS level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_letters_first` | 1 | NOWA GRA: LITERY | NEW GAME: LETTERS | 1 round of LETTERS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_letters_30` | 1 | LITERY ×30 | LETTERS ×30 | 30 rounds of LETTERS | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_reading_1` | 1 | PIERWSZE SŁOWA | FIRST WORDS | 5 rounds of READING level 1 | AKADEMIA | B | 10 XP, 5 em, blue |
| `l_reading_1_m` | 1 | MISTRZ: CZYTANIE 1 | MASTER: READING 1 | 15 rounds of READING level 1 | AKADEMIA | B | 10 XP, 10 em, blue |
| `l_reading_2` | 1 | SYLABY | SYLLABLES | 5 rounds of READING level 2 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_reading_2_m` | 1 | MISTRZ: CZYTANIE 2 | MASTER: READING 2 | 15 rounds of READING level 2 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_reading_3` | 1 | DWA SŁOWA | TWO WORDS | 5 rounds of READING level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_reading_3_m` | 1 | MISTRZ: CZYTANIE 3 | MASTER: READING 3 | 15 rounds of READING level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_reading_4` | 1 | ZDANIA | SENTENCES | 5 rounds of READING level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_reading_4_m` | 1 | MISTRZ: CZYTANIE 4 | MASTER: READING 4 | 15 rounds of READING level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_reading_5` | 1 | PRAWDA CZY NIE? | TRUE OR NOT? | 5 rounds of READING level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_reading_5_m` | 1 | MISTRZ: CZYTANIE 5 | MASTER: READING 5 | 15 rounds of READING level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_reading_first` | 1 | NOWA GRA: CZYTANIE | NEW GAME: READING | 1 round of READING | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_reading_30` | 1 | CZYTANIE ×30 | READING ×30 | 30 rounds of READING | AKADEMIA | B,C | 10 XP, 20 em, blue |
| `l_colours_1` | 1 | TEN SAM KOLOR | SAME COLOUR | 5 rounds of COLOURS level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_colours_1_m` | 1 | MISTRZ: KOLORY 1 | MASTER: COLOURS 1 | 15 rounds of COLOURS level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_colours_2` | 1 | INNY KOLOR | ODD COLOUR | 5 rounds of COLOURS level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_colours_2_m` | 1 | MISTRZ: KOLORY 2 | MASTER: COLOURS 2 | 15 rounds of COLOURS level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_colours_3` | 1 | NAZWY KOLORÓW | COLOUR NAMES | 5 rounds of COLOURS level 3 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_colours_3_m` | 1 | MISTRZ: KOLORY 3 | MASTER: COLOURS 3 | 15 rounds of COLOURS level 3 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_colours_4` | 1 | JAŚNIEJ, CIEMNIEJ | LIGHT AND DARK | 5 rounds of COLOURS level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_colours_4_m` | 1 | MISTRZ: KOLORY 4 | MASTER: COLOURS 4 | 15 rounds of COLOURS level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_colours_5` | 1 | KOLOROWE KRATKI | COLOUR GRID | 5 rounds of COLOURS level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_colours_5_m` | 1 | MISTRZ: KOLORY 5 | MASTER: COLOURS 5 | 15 rounds of COLOURS level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_colours_first` | 1 | NOWA GRA: KOLORY | NEW GAME: COLOURS | 1 round of COLOURS | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_colours_30` | 1 | KOLORY ×30 | COLOURS ×30 | 30 rounds of COLOURS | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_memory_1` | 1 | DWIE PARY | TWO PAIRS | 5 rounds of MEMORY level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_memory_1_m` | 1 | MISTRZ: PAMIĘĆ 1 | MASTER: MEMORY 1 | 15 rounds of MEMORY level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_memory_2` | 1 | TRZY PARY | THREE PAIRS | 5 rounds of MEMORY level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_memory_2_m` | 1 | MISTRZ: PAMIĘĆ 2 | MASTER: MEMORY 2 | 15 rounds of MEMORY level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_memory_3` | 1 | SZEŚĆ PAR | SIX PAIRS | 5 rounds of MEMORY level 3 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_memory_3_m` | 1 | MISTRZ: PAMIĘĆ 3 | MASTER: MEMORY 3 | 15 rounds of MEMORY level 3 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_memory_4` | 1 | CZEGO BRAKUJE? | WHAT'S MISSING? | 5 rounds of MEMORY level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_memory_4_m` | 1 | MISTRZ: PAMIĘĆ 4 | MASTER: MEMORY 4 | 15 rounds of MEMORY level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_memory_5` | 1 | PO KOLEI | IN ORDER | 5 rounds of MEMORY level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_memory_5_m` | 1 | MISTRZ: PAMIĘĆ 5 | MASTER: MEMORY 5 | 15 rounds of MEMORY level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_memory_first` | 1 | NOWA GRA: PAMIĘĆ | NEW GAME: MEMORY | 1 round of MEMORY | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_memory_30` | 1 | PAMIĘĆ ×30 | MEMORY ×30 | 30 rounds of MEMORY | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_logic_1` | 1 | CO NIE PASUJE? | ODD ONE OUT | 5 rounds of LOGIC level 1 | AKADEMIA | A | 10 XP, 5 em, blue |
| `l_logic_1_m` | 1 | MISTRZ: LOGIKA 1 | MASTER: LOGIC 1 | 15 rounds of LOGIC level 1 | AKADEMIA | A | 10 XP, 10 em, blue |
| `l_logic_2` | 1 | SEGREGUJĘ | SORTING | 5 rounds of LOGIC level 2 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_logic_2_m` | 1 | MISTRZ: LOGIKA 2 | MASTER: LOGIC 2 | 15 rounds of LOGIC level 2 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_logic_3` | 1 | ROBOT IDZIE | ROBOT PATH | 5 rounds of LOGIC level 3 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_logic_3_m` | 1 | MISTRZ: LOGIKA 3 | MASTER: LOGIC 3 | 15 rounds of LOGIC level 3 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_logic_4` | 1 | ROBOT I PRZESZKODY | ROBOT OBSTACLES | 5 rounds of LOGIC level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_logic_4_m` | 1 | MISTRZ: LOGIKA 4 | MASTER: LOGIC 4 | 15 rounds of LOGIC level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_logic_5` | 1 | CO DALEJ? | WHAT COMES NEXT? | 5 rounds of LOGIC level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_logic_5_m` | 1 | MISTRZ: LOGIKA 5 | MASTER: LOGIC 5 | 15 rounds of LOGIC level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_logic_first` | 1 | NOWA GRA: LOGIKA | NEW GAME: LOGIC | 1 round of LOGIC | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_logic_30` | 1 | LOGIKA ×30 | LOGIC ×30 | 30 rounds of LOGIC | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_nature_1` | 1 | KTO CO JE? | WHO EATS WHAT? | 5 rounds of NATURE level 1 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_nature_1_m` | 1 | MISTRZ: PRZYRODA 1 | MASTER: NATURE 1 | 15 rounds of NATURE level 1 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_nature_2` | 1 | SKĄD TO MAM? | WHERE FROM? | 5 rounds of NATURE level 2 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_nature_2_m` | 1 | MISTRZ: PRZYRODA 2 | MASTER: NATURE 2 | 15 rounds of NATURE level 2 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_nature_3` | 1 | DO CZEGO TO? | WHAT IS IT FOR? | 5 rounds of NATURE level 3 | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_nature_3_m` | 1 | MISTRZ: PRZYRODA 3 | MASTER: NATURE 3 | 15 rounds of NATURE level 3 | AKADEMIA | A,B,C | 10 XP, 10 em, blue |
| `l_nature_4` | 1 | PRAWDA CZY FAŁSZ | TRUE OR FALSE | 5 rounds of NATURE level 4 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_nature_4_m` | 1 | MISTRZ: PRZYRODA 4 | MASTER: NATURE 4 | 15 rounds of NATURE level 4 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_nature_5` | 1 | CIEKAWOSTKI | FUN FACTS | 5 rounds of NATURE level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_nature_5_m` | 1 | MISTRZ: PRZYRODA 5 | MASTER: NATURE 5 | 15 rounds of NATURE level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_nature_first` | 1 | NOWA GRA: PRZYRODA | NEW GAME: NATURE | 1 round of NATURE | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_nature_30` | 1 | PRZYRODA ×30 | NATURE ×30 | 30 rounds of NATURE | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_riddles_1` | 1 | OBRAZKOWE ZAGADKI | PICTURE RIDDLES | 5 rounds of RIDDLES level 1 | AKADEMIA | A,B | 10 XP, 5 em, blue |
| `l_riddles_1_m` | 1 | MISTRZ: ZAGADKI 1 | MASTER: RIDDLES 1 | 15 rounds of RIDDLES level 1 | AKADEMIA | A,B | 10 XP, 10 em, blue |
| `l_riddles_2` | 1 | DWIE PODPOWIEDZI | TWO CLUES | 5 rounds of RIDDLES level 2 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_riddles_2_m` | 1 | MISTRZ: ZAGADKI 2 | MASTER: RIDDLES 2 | 15 rounds of RIDDLES level 2 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_riddles_3` | 1 | TRZY PODPOWIEDZI | THREE CLUES | 5 rounds of RIDDLES level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_riddles_3_m` | 1 | MISTRZ: ZAGADKI 3 | MASTER: RIDDLES 3 | 15 rounds of RIDDLES level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_riddles_4` | 1 | KIM JESTEM? | WHO AM I? | 5 rounds of RIDDLES level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_riddles_4_m` | 1 | MISTRZ: ZAGADKI 4 | MASTER: RIDDLES 4 | 15 rounds of RIDDLES level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_riddles_5` | 1 | TRUDNE ZAGADKI | HARD RIDDLES | 5 rounds of RIDDLES level 5 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_riddles_5_m` | 1 | MISTRZ: ZAGADKI 5 | MASTER: RIDDLES 5 | 15 rounds of RIDDLES level 5 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_riddles_first` | 1 | NOWA GRA: ZAGADKI | NEW GAME: RIDDLES | 1 round of RIDDLES | AKADEMIA | A,B,C | 10 XP, 5 em, blue |
| `l_riddles_30` | 1 | ZAGADKI ×30 | RIDDLES ×30 | 30 rounds of RIDDLES | AKADEMIA | A,B,C | 10 XP, 20 em, blue |
| `l_words_1` | 1 | PIERWSZE SŁÓWKA | NEW WORDS | 5 rounds of WORDS level 1 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_words_1_m` | 1 | MISTRZ: SŁÓWKA 1 | MASTER: WORDS 1 | 15 rounds of WORDS level 1 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_words_2` | 1 | SŁÓWKA Z GRY | GAME WORDS | 5 rounds of WORDS level 2 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_words_2_m` | 1 | MISTRZ: SŁÓWKA 2 | MASTER: WORDS 2 | 15 rounds of WORDS level 2 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_words_3` | 1 | LICZBY I KOLORY | NUMBERS, COLOURS | 5 rounds of WORDS level 3 | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_words_3_m` | 1 | MISTRZ: SŁÓWKA 3 | MASTER: WORDS 3 | 15 rounds of WORDS level 3 | AKADEMIA | B,C | 10 XP, 10 em, blue |
| `l_words_4` | 1 | KRÓTKIE ZWROTY | SHORT PHRASES | 5 rounds of WORDS level 4 | AKADEMIA | C | 10 XP, 5 em, blue |
| `l_words_4_m` | 1 | MISTRZ: SŁÓWKA 4 | MASTER: WORDS 4 | 15 rounds of WORDS level 4 | AKADEMIA | C | 10 XP, 10 em, blue |
| `l_words_5` | 1 | CAŁE ZDANIA | WHOLE SENTENCES | 5 rounds of WORDS level 5 | AKADEMIA | — | 10 XP, 5 em, blue |
| `l_words_5_m` | 1 | MISTRZ: SŁÓWKA 5 | MASTER: WORDS 5 | 15 rounds of WORDS level 5 | AKADEMIA | — | 10 XP, 10 em, blue |
| `l_words_first` | 1 | NOWA GRA: SŁÓWKA | NEW GAME: WORDS | 1 round of WORDS | AKADEMIA | B,C | 10 XP, 5 em, blue |
| `l_words_30` | 1 | SŁÓWKA ×30 | WORDS ×30 | 30 rounds of WORDS | AKADEMIA | B,C | 10 XP, 20 em, blue |
| `l_rounds_10` | 1 | 10 LEKCJI | 10 LESSONS | Academy rounds in total = 10 | AKADEMIA | all | 10 XP, 5 em, blue |
| `l_rounds_25` | 1 | 25 LEKCJI | 25 LESSONS | Academy rounds in total = 25 | AKADEMIA | all | 10 XP, 5 em, blue |
| `l_rounds_50` | 1 | 50 LEKCJI | 50 LESSONS | Academy rounds in total = 50 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_rounds_100` | 1 | 100 LEKCJI | 100 LESSONS | Academy rounds in total = 100 | AKADEMIA | all | 10 XP, 10 em, diamond |
| `l_rounds_200` | 1 | 200 LEKCJI | 200 LESSONS | Academy rounds in total = 200 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_rounds_300` | 1 | 300 LEKCJI | 300 LESSONS | Academy rounds in total = 300 | AKADEMIA | all | 10 XP, 20 em, blue |
| `l_rounds_500` | 1 | 500 LEKCJI | 500 LESSONS | Academy rounds in total = 500 | AKADEMIA | all | 10 XP, 20 em, diamond |
| `l_rounds_750` | 1 | 750 LEKCJI | 750 LESSONS | Academy rounds in total = 750 | AKADEMIA | all | 10 XP, 20 em, blue |
| `l_rounds_1000` | 1 | 1000 LEKCJI | 1000 LESSONS | Academy rounds in total = 1000 | AKADEMIA | all | 10 XP, 20 em, diamond |
| `l_variety_3` | 1 | 3 RÓŻNE GRY | 3 DIFFERENT GAMES | different Academy games played = 3 | AKADEMIA | all | 10 XP, 5 em, blue |
| `l_variety_5` | 1 | 5 RÓŻNE GRY | 5 DIFFERENT GAMES | different Academy games played = 5 | AKADEMIA | all | 10 XP, 5 em, blue |
| `l_variety_8` | 1 | 8 RÓŻNE GRY | 8 DIFFERENT GAMES | different Academy games played = 8 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_variety_12` | 1 | 12 RÓŻNE GRY | 12 DIFFERENT GAMES | different Academy games played = 12 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_levels_5` | 1 | 5 POZIOMÓW NAUKI | 5 LEARNING LEVELS | Academy levels finished for the first time = 5 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_levels_10` | 1 | 10 POZIOMÓW NAUKI | 10 LEARNING LEVELS | Academy levels finished for the first time = 10 | AKADEMIA | all | 10 XP, 10 em, blue |
| `l_levels_20` | 1 | 20 POZIOMÓW NAUKI | 20 LEARNING LEVELS | Academy levels finished for the first time = 20 | AKADEMIA | all | 10 XP, 20 em, blue |
| `l_levels_35` | 1 | 35 POZIOMÓW NAUKI | 35 LEARNING LEVELS | Academy levels finished for the first time = 35 | AKADEMIA | all | 10 XP, 20 em, blue |
| `l_skill_3` | 1 | ZRĘCZNOŚĆ ×3 | SKILL GAMES ×3 | skill-game rounds = 3 | skill games | all | 10 XP, 5 em, blue |
| `l_skill_10` | 1 | ZRĘCZNOŚĆ ×10 | SKILL GAMES ×10 | skill-game rounds = 10 | skill games | all | 10 XP, 10 em, blue |
| `l_skill_25` | 1 | ZRĘCZNOŚĆ ×25 | SKILL GAMES ×25 | skill-game rounds = 25 | skill games | all | 10 XP, 10 em, blue |
| `l_skill_50` | 1 | ZRĘCZNOŚĆ ×50 | SKILL GAMES ×50 | skill-game rounds = 50 | skill games | all | 10 XP, 20 em, blue |
| `l_cards_10` | 1 | 10 KART ENCYKL. | 10 ENCYC. CARDS | encyclopedia cards filled = 10 | ENCYKL. | all | 10 XP, 5 em, blue |
| `l_cards_25` | 1 | 25 KART ENCYKL. | 25 ENCYC. CARDS | encyclopedia cards filled = 25 | ENCYKL. | all | 10 XP, 5 em, blue |
| `l_cards_50` | 1 | 50 KART ENCYKL. | 50 ENCYC. CARDS | encyclopedia cards filled = 50 | ENCYKL. | all | 10 XP, 10 em, blue |
| `l_cards_100` | 1 | 100 KART ENCYKL. | 100 ENCYC. CARDS | encyclopedia cards filled = 100 | ENCYKL. | all | 10 XP, 10 em, blue |
| `l_cards_150` | 1 | 150 KART ENCYKL. | 150 ENCYC. CARDS | encyclopedia cards filled = 150 | ENCYKL. | all | 10 XP, 20 em, blue |
| `l_cards_200` | 1 | 200 KART ENCYKL. | 200 ENCYC. CARDS | encyclopedia cards filled = 200 | ENCYKL. | all | 10 XP, 20 em, blue |
| `l_cards_250` | 1 | 250 KART ENCYKL. | 250 ENCYC. CARDS | encyclopedia cards filled = 250 | ENCYKL. | all | 10 XP, 20 em, blue |

### A4. Collection quests (80)

| id | Lv | PL | EN | Goal | Needs | Bands | Reward | Note |
|---|---|---|---|---|---|---|---|---|
| `c_families_3` | 1 | RODZINY ×3 | FAMILIES ×3 | animal families hatched = 3 | ZWIERZAKI | all | 10 XP, 5 em, green |  |
| `c_families_6` | 1 | RODZINY ×6 | FAMILIES ×6 | animal families hatched = 6 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_families_11` | 1 | RODZINY ×11 | FAMILIES ×11 | animal families hatched = 11 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_families_16` | 1 | RODZINY ×16 | FAMILIES ×16 | animal families hatched = 16 | ZWIERZAKI | all | 10 XP, 20 em, green |  |
| `c_variants_10` | 1 | ZWIERZAKI ×10 | ANIMALS ×10 | animals (colour variants) owned = 10 | ZWIERZAKI | all | 10 XP, 5 em, green |  |
| `c_variants_25` | 1 | ZWIERZAKI ×25 | ANIMALS ×25 | animals (colour variants) owned = 25 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_variants_50` | 1 | ZWIERZAKI ×50 | ANIMALS ×50 | animals (colour variants) owned = 50 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_variants_86` | 1 | ZWIERZAKI ×86 | ANIMALS ×86 | animals (colour variants) owned = 86 | ZWIERZAKI | all | 10 XP, 20 em, green |  |
| `c_sheep_colours_4` | 1 | KOLOROWE OWCE ×4 | COLOURED SHEEP ×4 | sheep colours owned = 4 | ZWIERZAKI | all | 10 XP, 5 em, green |  |
| `c_sheep_colours_8` | 1 | KOLOROWE OWCE ×8 | COLOURED SHEEP ×8 | sheep colours owned = 8 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_sheep_colours_16` | 1 | KOLOROWE OWCE ×16 | COLOURED SHEEP ×16 | sheep colours owned = 16 | ZWIERZAKI | all | 10 XP, 20 em, green |  |
| `c_presents_total_10` | 1 | PREZENTY ×10 | PRESENTS ×10 | presents in total = 10 | ZWIERZAKI | all | 10 XP, 5 em, green |  |
| `c_presents_total_50` | 1 | PREZENTY ×50 | PRESENTS ×50 | presents in total = 50 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_presents_total_150` | 1 | PREZENTY ×150 | PRESENTS ×150 | presents in total = 150 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_presents_total_300` | 1 | PREZENTY ×300 | PRESENTS ×300 | presents in total = 300 | ZWIERZAKI | all | 10 XP, 20 em, green |  |
| `c_feeds_total_25` | 1 | KARMIENIE ×25 | FEEDING ×25 | feedings in total = 25 | ZWIERZAKI | all | 10 XP, 5 em, green |  |
| `c_feeds_total_100` | 1 | KARMIENIE ×100 | FEEDING ×100 | feedings in total = 100 | ZWIERZAKI | all | 10 XP, 10 em, green |  |
| `c_feeds_total_300` | 1 | KARMIENIE ×300 | FEEDING ×300 | feedings in total = 300 | ZWIERZAKI | all | 10 XP, 20 em, green |  |
| `c_wood_kinds_3` | 1 | RODZAJE DREWNA ×3 | KINDS OF WOOD ×3 | kinds of log chopped = 3 | LAS | all | 10 XP, 5 em, copper |  |
| `c_wood_kinds_6` | 1 | RODZAJE DREWNA ×6 | KINDS OF WOOD ×6 | kinds of log chopped = 6 | LAS | all | 10 XP, 10 em, copper |  |
| `c_wood_kinds_11` | 1 | RODZAJE DREWNA ×11 | KINDS OF WOOD ×11 | kinds of log chopped = 11 | LAS | all | 10 XP, 20 em, copper |  |
| `c_fish_kinds_2` | 1 | RODZAJE RYB ×2 | KINDS OF FISH ×2 | kinds of fish caught (cod, salmon, tropical, pufferfish) = 2 | ŁOWISKO | all | 10 XP, 5 em, copper |  |
| `c_fish_kinds_4` | 1 | RODZAJE RYB ×4 | KINDS OF FISH ×4 | kinds of fish caught (cod, salmon, tropical, pufferfish) = 4 | ŁOWISKO | all | 10 XP, 20 em, copper |  |
| `c_flower_kinds_5` | 1 | KWIATY ×5 | FLOWERS ×5 | kinds of flower got = 5 | SPACER | all | 10 XP, 5 em, copper |  |
| `c_flower_kinds_11` | 1 | KWIATY ×11 | FLOWERS ×11 | kinds of flower got = 11 | SPACER | all | 10 XP, 10 em, copper |  |
| `c_flower_kinds_22` | 1 | KWIATY ×22 | FLOWERS ×22 | kinds of flower got = 22 | SPACER | all | 10 XP, 20 em, copper |  |
| `c_rare_flowers_1` | 1 | RZADKIE KWIATY ×1 | RARE FLOWERS ×1 | kinds of rare (walk-only) flower got = 1 | SPACER | all | 10 XP, 5 em, copper |  |
| `c_rare_flowers_5` | 1 | RZADKIE KWIATY ×5 | RARE FLOWERS ×5 | kinds of rare (walk-only) flower got = 5 | SPACER | all | 10 XP, 10 em, copper |  |
| `c_rare_flowers_11` | 1 | RZADKIE KWIATY ×11 | RARE FLOWERS ×11 | kinds of rare (walk-only) flower got = 11 | SPACER | all | 10 XP, 20 em, copper |  |
| `c_blocks_total_100` | 1 | BLOKI ×100 | BLOCKS ×100 | blocks mined in total = 100 | KOPALNIA | all | 10 XP, 5 em, copper |  |
| `c_blocks_total_500` | 1 | BLOKI ×500 | BLOCKS ×500 | blocks mined in total = 500 | KOPALNIA | all | 10 XP, 10 em, copper |  |
| `c_blocks_total_1000` | 1 | BLOKI ×1000 | BLOCKS ×1000 | blocks mined in total = 1000 | KOPALNIA | all | 10 XP, 10 em, copper |  |
| `c_blocks_total_2500` | 1 | BLOKI ×2500 | BLOCKS ×2500 | blocks mined in total = 2500 | KOPALNIA | all | 10 XP, 20 em, copper |  |
| `c_logs_total_100` | 1 | DREWNO ×100 | LOGS ×100 | logs in total = 100 | LAS | all | 10 XP, 5 em, copper |  |
| `c_logs_total_300` | 1 | DREWNO ×300 | LOGS ×300 | logs in total = 300 | LAS | all | 10 XP, 10 em, copper |  |
| `c_logs_total_1000` | 1 | DREWNO ×1000 | LOGS ×1000 | logs in total = 1000 | LAS | all | 10 XP, 20 em, copper |  |
| `c_fish_total_50` | 1 | RYBY ×50 | FISH ×50 | fish in total = 50 | ŁOWISKO | all | 10 XP, 5 em, copper |  |
| `c_fish_total_200` | 1 | RYBY ×200 | FISH ×200 | fish in total = 200 | ŁOWISKO | all | 10 XP, 20 em, copper |  |
| `c_harvests_total_25` | 1 | PLONY ×25 | HARVESTS ×25 | harvests in total = 25 | FARMA | all | 10 XP, 5 em, copper |  |
| `c_harvests_total_100` | 1 | PLONY ×100 | HARVESTS ×100 | harvests in total = 100 | FARMA | all | 10 XP, 10 em, copper |  |
| `c_harvests_total_250` | 1 | PLONY ×250 | HARVESTS ×250 | harvests in total = 250 | FARMA | all | 10 XP, 20 em, copper |  |
| `c_walk_finds_total_25` | 1 | ZNALEZISKA ×25 | WALK FINDS ×25 | walk finds in total = 25 | SPACER | all | 10 XP, 5 em, copper |  |
| `c_walk_finds_total_100` | 1 | ZNALEZISKA ×100 | WALK FINDS ×100 | walk finds in total = 100 | SPACER | all | 10 XP, 10 em, copper |  |
| `c_walk_finds_total_300` | 1 | ZNALEZISKA ×300 | WALK FINDS ×300 | walk finds in total = 300 | SPACER | all | 10 XP, 20 em, copper |  |
| `c_mob_kinds_3` | 1 | RODZAJE MOBÓW ×3 | KINDS OF MOBS ×3 | kinds of mob defeated = 3 | left screen | all | 10 XP, 5 em, silver |  |
| `c_mob_kinds_6` | 1 | RODZAJE MOBÓW ×6 | KINDS OF MOBS ×6 | kinds of mob defeated = 6 | left screen | all | 10 XP, 20 em, silver |  |
| `c_mobs_total_10` | 1 | POTWORKI ×10 | MOBS ×10 | mobs defeated in total = 10 | left screen | all | 10 XP, 5 em, silver |  |
| `c_mobs_total_50` | 1 | POTWORKI ×50 | MOBS ×50 | mobs defeated in total = 50 | left screen | all | 10 XP, 10 em, silver |  |
| `c_mobs_total_100` | 1 | POTWORKI ×100 | MOBS ×100 | mobs defeated in total = 100 | left screen | all | 10 XP, 10 em, silver |  |
| `c_mobs_total_250` | 1 | POTWORKI ×250 | MOBS ×250 | mobs defeated in total = 250 | left screen | all | 10 XP, 20 em, silver |  |
| `c_house_parts_3` | 1 | CZĘŚCI DOMU ×3 | HOUSE PARTS ×3 | house parts built = 3 | DOM | all | 10 XP, 5 em, gold |  |
| `c_house_parts_6` | 1 | CZĘŚCI DOMU ×6 | HOUSE PARTS ×6 | house parts built = 6 | DOM | all | 10 XP, 10 em, gold |  |
| `c_house_parts_11` | 1 | CZĘŚCI DOMU ×11 | HOUSE PARTS ×11 | house parts built = 11 | DOM | all | 10 XP, 20 em, gold |  |
| `c_decorations_5` | 1 | OZDOBY ×5 | DECORATIONS ×5 | decorations owned = 5 | DOM | all | 10 XP, 5 em, gold |  |
| `c_decorations_10` | 1 | OZDOBY ×10 | DECORATIONS ×10 | decorations owned = 10 | DOM | all | 10 XP, 10 em, gold |  |
| `c_decorations_20` | 1 | OZDOBY ×20 | DECORATIONS ×20 | decorations owned = 20 | DOM | all | 10 XP, 10 em, gold |  |
| `c_decorations_30` | 1 | OZDOBY ×30 | DECORATIONS ×30 | decorations owned = 30 | DOM | all | 10 XP, 20 em, gold |  |
| `c_crafts_total_25` | 1 | WYROBY ×25 | CRAFTS ×25 | crafts in total = 25 | WARSZTAT | all | 10 XP, 5 em, gold |  |
| `c_crafts_total_100` | 1 | WYROBY ×100 | CRAFTS ×100 | crafts in total = 100 | WARSZTAT | all | 10 XP, 10 em, gold |  |
| `c_crafts_total_300` | 1 | WYROBY ×300 | CRAFTS ×300 | crafts in total = 300 | WARSZTAT | all | 10 XP, 20 em, gold |  |
| `c_smelts_total_50` | 1 | Z PIECA ×50 | FURNACE ×50 | furnace items in total = 50 | WARSZTAT | all | 10 XP, 5 em, gold |  |
| `c_smelts_total_200` | 1 | Z PIECA ×200 | FURNACE ×200 | furnace items in total = 200 | WARSZTAT | all | 10 XP, 20 em, gold |  |
| `c_all_families` | 1 | WSZYSTKIE RODZINY | EVERY FAMILY | animal families hatched = 22 | ZWIERZAKI | all | 10 XP, 20 em, diamond | §14 |
| `c_all_mobs` | 1 | KAŻDY MOB POKONANY | EVERY MOB BEATEN | kinds of mob defeated = 11 | left screen | all | 10 XP, 20 em, diamond | §14 |
| `c_full_house` | 1 | DOM Z WIEŻĄ | HOUSE WITH A TOWER | every house slot built, tower included = 1 | DOM | all | 10 XP, 20 em, diamond | §14 |
| `c_trip_10k` | 1 | WYCIECZKA | DAY TRIP | first day with 10000 steps (trip find) | SPACER | all | 10 XP, 20 em, diamond | §14 |
| `c_trip_15k` | 1 | WYPRAWA | EXPEDITION | first day with 15000 steps (trip find) | SPACER | all | 10 XP, 20 em, diamond | §14 |
| `c_trip_20k` | 1 | WIELKA WYPRAWA | GREAT EXPEDITION | first day with 20000 steps (trip find) | SPACER | all | 10 XP, 20 em, diamond | §14 |
| `c_armour_wooden` | 1 | DREWNIANA ZBROJA | WOODEN ARMOUR | all 4 wooden armour pieces owned | WARSZTAT | all | 10 XP, 10 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_armour_stone` | 1 | KAMIENNA ZBROJA | STONE ARMOUR | all 4 stone armour pieces owned | WARSZTAT | all | 10 XP, 10 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_armour_iron` | 1 | ŻELAZNA ZBROJA | IRON ARMOUR | all 4 iron armour pieces owned | WARSZTAT | all | 10 XP, 20 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_armour_golden` | 1 | ZŁOTA ZBROJA | GOLDEN ARMOUR | all 4 golden armour pieces owned | WARSZTAT | all | 10 XP, 20 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_armour_diamond` | 1 | DIAMENTOWA ZBROJA | DIAMOND ARMOUR | all 4 diamond armour pieces owned | WARSZTAT | all | 10 XP, 20 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_armour_neverite` | 1 | NEWERYTOWA ZBROJA | NEVERITE ARMOUR | all 4 neverite armour pieces owned | WARSZTAT | all | 10 XP, 20 em, gold | 4 pieces owned; golden/neverite need items.md armour tiers |
| `c_bow` | 1 | ŁUK | BOW | `bow` crafted | WARSZTAT | all | 10 XP, 5 em, gold |  |
| `c_crossbow` | 1 | KUSZA | CROSSBOW | `crossbow` crafted | WARSZTAT | all | 10 XP, 10 em, gold |  |
| `c_daily_10` | 1 | DZIENNE ×10 | DAILIES ×10 | daily quests done (total, not a streak) = 10 | — | all | 10 XP, 5 em, blue | total, never a streak |
| `c_daily_30` | 1 | DZIENNE ×30 | DAILIES ×30 | daily quests done (total, not a streak) = 30 | — | all | 10 XP, 10 em, blue | total, never a streak |
| `c_daily_100` | 1 | DZIENNE ×100 | DAILIES ×100 | daily quests done (total, not a streak) = 100 | — | all | 10 XP, 20 em, diamond | total, never a streak |
| `c_daily_365` | 1 | DZIENNE ×365 | DAILIES ×365 | daily quests done (total, not a streak) = 365 | — | all | 10 XP, 20 em, diamond | total, never a streak |

### A5. Seasonal quests (12)

| id | Window | PL | EN | Goal | Needs | Bands | Reward |
|---|---|---|---|---|---|---|---|
| `s_newyear` | 01-01..01-14 | NOWY KALENDARZ | NEW CALENDAR | 3 rounds of CALENDAR | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_winter` | 01-15..02-28 | ZIMOWE ZAGADKI | WINTER RIDDLES | 3 rounds of RIDDLES (themed: snow) | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_spring` | 03-21..04-10 | WIOSNA! | SPRING! | seeds planted = 6 | FARMA | all | 10 XP, 10 em, copper |
| `s_earth` | 04-22..05-06 | DZIEŃ ZIEMI | EARTH DAY | 3 rounds of NATURE | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_may` | 05-07..05-31 | MAJOWE KWIATY | MAY FLOWERS | flowers got = 5 | SPACER or TARG | all | 10 XP, 10 em, copper |
| `s_children` | 06-01..06-14 | DZIEŃ DZIECKA | CHILDREN'S DAY | different Academy games played = 5 | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_summer` | 06-21..07-31 | WAKACJE NAD WODĄ | SUMMER FISHING | fish caught = 15 | ŁOWISKO | all | 10 XP, 10 em, copper |
| `s_stars` | 08-01..08-31 | NOCNE NIEBO | NIGHT SKY | 3 rounds of CLOCK/CALENDAR | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_school` | 09-01..09-21 | DO SZKOŁY! | BACK TO SCHOOL | Academy rounds (any game) = 15 | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_harvest` | 09-22..10-31 | JESIENNE ZBIORY | AUTUMN HARVEST | 3 `pumpkin` harvested | FARMA | all | 10 XP, 10 em, copper |
| `s_evenings` | 11-01..11-30 | DŁUGIE WIECZORY | LONG EVENINGS | 5 rounds of READING/LETTERS | AKADEMIA | all | 10 XP, 10 em, blue |
| `s_cottage` | 12-01..12-31 | ZIMOWY DOMEK | WINTER COTTAGE | decorations placed in WNĘTRZE = 2 | DOM | all | 10 XP, 10 em, gold |

### A6. Daily quests (221)

| id | Lv | PL | EN | Goal | Needs | Kind |
|---|---|---|---|---|---|---|
| `d_count_2` | 1 | LICZENIE: 2 RUNDY | COUNTING: 2 ROUNDS | 2 rounds of COUNTING | AKADEMIA | learn |
| `d_count_3` | 1 | LICZENIE: 3 RUNDY | COUNTING: 3 ROUNDS | 3 rounds of COUNTING | AKADEMIA | learn |
| `d_math_2` | 1 | RACHUNKI: 2 RUNDY | SUMS: 2 ROUNDS | 2 rounds of SUMS | AKADEMIA | learn |
| `d_math_3` | 1 | RACHUNKI: 3 RUNDY | SUMS: 3 ROUNDS | 3 rounds of SUMS | AKADEMIA | learn |
| `d_shop_2` | 1 | SKLEPIK: 2 RUNDY | SHOP: 2 ROUNDS | 2 rounds of SHOP | AKADEMIA | learn |
| `d_shop_3` | 1 | SKLEPIK: 3 RUNDY | SHOP: 3 ROUNDS | 3 rounds of SHOP | AKADEMIA | learn |
| `d_clock_2` | 1 | ZEGAR: 2 RUNDY | CLOCK: 2 ROUNDS | 2 rounds of CLOCK | AKADEMIA | learn |
| `d_clock_3` | 1 | ZEGAR: 3 RUNDY | CLOCK: 3 ROUNDS | 3 rounds of CLOCK | AKADEMIA | learn |
| `d_calendar_2` | 1 | KALEND.: 2 RUNDY | CALENDAR: 2 ROUNDS | 2 rounds of CALENDAR | AKADEMIA | learn |
| `d_calendar_3` | 1 | KALEND.: 3 RUNDY | CALENDAR: 3 ROUNDS | 3 rounds of CALENDAR | AKADEMIA | learn |
| `d_patterns_2` | 1 | WZORY: 2 RUNDY | PATTERNS: 2 ROUNDS | 2 rounds of PATTERNS | AKADEMIA | learn |
| `d_patterns_3` | 1 | WZORY: 3 RUNDY | PATTERNS: 3 ROUNDS | 3 rounds of PATTERNS | AKADEMIA | learn |
| `d_letters_2` | 1 | LITERY: 2 RUNDY | LETTERS: 2 ROUNDS | 2 rounds of LETTERS | AKADEMIA | learn |
| `d_letters_3` | 1 | LITERY: 3 RUNDY | LETTERS: 3 ROUNDS | 3 rounds of LETTERS | AKADEMIA | learn |
| `d_reading_2` | 1 | CZYTANIE: 2 RUNDY | READING: 2 ROUNDS | 2 rounds of READING | AKADEMIA | learn |
| `d_reading_3` | 1 | CZYTANIE: 3 RUNDY | READING: 3 ROUNDS | 3 rounds of READING | AKADEMIA | learn |
| `d_colours_2` | 1 | KOLORY: 2 RUNDY | COLOURS: 2 ROUNDS | 2 rounds of COLOURS | AKADEMIA | learn |
| `d_colours_3` | 1 | KOLORY: 3 RUNDY | COLOURS: 3 ROUNDS | 3 rounds of COLOURS | AKADEMIA | learn |
| `d_memory_2` | 1 | PAMIĘĆ: 2 RUNDY | MEMORY: 2 ROUNDS | 2 rounds of MEMORY | AKADEMIA | learn |
| `d_memory_3` | 1 | PAMIĘĆ: 3 RUNDY | MEMORY: 3 ROUNDS | 3 rounds of MEMORY | AKADEMIA | learn |
| `d_logic_2` | 1 | LOGIKA: 2 RUNDY | LOGIC: 2 ROUNDS | 2 rounds of LOGIC | AKADEMIA | learn |
| `d_logic_3` | 1 | LOGIKA: 3 RUNDY | LOGIC: 3 ROUNDS | 3 rounds of LOGIC | AKADEMIA | learn |
| `d_nature_2` | 1 | PRZYRODA: 2 RUNDY | NATURE: 2 ROUNDS | 2 rounds of NATURE | AKADEMIA | learn |
| `d_nature_3` | 1 | PRZYRODA: 3 RUNDY | NATURE: 3 ROUNDS | 3 rounds of NATURE | AKADEMIA | learn |
| `d_riddles_2` | 1 | ZAGADKI: 2 RUNDY | RIDDLES: 2 ROUNDS | 2 rounds of RIDDLES | AKADEMIA | learn |
| `d_riddles_3` | 1 | ZAGADKI: 3 RUNDY | RIDDLES: 3 ROUNDS | 3 rounds of RIDDLES | AKADEMIA | learn |
| `d_words_2` | 1 | SŁÓWKA: 2 RUNDY | WORDS: 2 ROUNDS | 2 rounds of WORDS | AKADEMIA | learn |
| `d_words_3` | 1 | SŁÓWKA: 3 RUNDY | WORDS: 3 ROUNDS | 3 rounds of WORDS | AKADEMIA | learn |
| `d_count_math` | 1 | LICZENIE+RACHUNKI | COUNTING+SUMS | 2 rounds of COUNTING and SUMS (1 each) | AKADEMIA | learn |
| `d_count_shop` | 1 | LICZENIE+SKLEPIK | COUNTING+SHOP | 2 rounds of COUNTING and SHOP (1 each) | AKADEMIA | learn |
| `d_count_clock` | 1 | LICZENIE+ZEGAR | COUNTING+CLOCK | 2 rounds of COUNTING and CLOCK (1 each) | AKADEMIA | learn |
| `d_count_calendar` | 1 | LICZENIE+KALEND. | COUNTING+CALENDAR | 2 rounds of COUNTING and CALENDAR (1 each) | AKADEMIA | learn |
| `d_count_patterns` | 1 | LICZENIE+WZORY | COUNTING+PATTERNS | 2 rounds of COUNTING and PATTERNS (1 each) | AKADEMIA | learn |
| `d_count_letters` | 1 | LICZENIE+LITERY | COUNTING+LETTERS | 2 rounds of COUNTING and LETTERS (1 each) | AKADEMIA | learn |
| `d_count_reading` | 1 | LICZENIE+CZYTANIE | COUNTING+READING | 2 rounds of COUNTING and READING (1 each) | AKADEMIA | learn |
| `d_count_colours` | 1 | LICZENIE+KOLORY | COUNTING+COLOURS | 2 rounds of COUNTING and COLOURS (1 each) | AKADEMIA | learn |
| `d_count_memory` | 1 | LICZENIE+PAMIĘĆ | COUNTING+MEMORY | 2 rounds of COUNTING and MEMORY (1 each) | AKADEMIA | learn |
| `d_count_logic` | 1 | LICZENIE+LOGIKA | COUNTING+LOGIC | 2 rounds of COUNTING and LOGIC (1 each) | AKADEMIA | learn |
| `d_count_nature` | 1 | LICZENIE+PRZYRODA | COUNTING+NATURE | 2 rounds of COUNTING and NATURE (1 each) | AKADEMIA | learn |
| `d_count_riddles` | 1 | LICZENIE+ZAGADKI | COUNTING+RIDDLES | 2 rounds of COUNTING and RIDDLES (1 each) | AKADEMIA | learn |
| `d_count_words` | 1 | LICZENIE+SŁÓWKA | COUNTING+WORDS | 2 rounds of COUNTING and WORDS (1 each) | AKADEMIA | learn |
| `d_math_shop` | 1 | RACHUNKI+SKLEPIK | SUMS+SHOP | 2 rounds of SUMS and SHOP (1 each) | AKADEMIA | learn |
| `d_math_clock` | 1 | RACHUNKI+ZEGAR | SUMS+CLOCK | 2 rounds of SUMS and CLOCK (1 each) | AKADEMIA | learn |
| `d_math_calendar` | 1 | RACHUNKI+KALEND. | SUMS+CALENDAR | 2 rounds of SUMS and CALENDAR (1 each) | AKADEMIA | learn |
| `d_math_patterns` | 1 | RACHUNKI+WZORY | SUMS+PATTERNS | 2 rounds of SUMS and PATTERNS (1 each) | AKADEMIA | learn |
| `d_math_letters` | 1 | RACHUNKI+LITERY | SUMS+LETTERS | 2 rounds of SUMS and LETTERS (1 each) | AKADEMIA | learn |
| `d_math_reading` | 1 | RACHUNKI+CZYTANIE | SUMS+READING | 2 rounds of SUMS and READING (1 each) | AKADEMIA | learn |
| `d_math_colours` | 1 | RACHUNKI+KOLORY | SUMS+COLOURS | 2 rounds of SUMS and COLOURS (1 each) | AKADEMIA | learn |
| `d_math_memory` | 1 | RACHUNKI+PAMIĘĆ | SUMS+MEMORY | 2 rounds of SUMS and MEMORY (1 each) | AKADEMIA | learn |
| `d_math_logic` | 1 | RACHUNKI+LOGIKA | SUMS+LOGIC | 2 rounds of SUMS and LOGIC (1 each) | AKADEMIA | learn |
| `d_math_nature` | 1 | RACHUNKI+PRZYRODA | SUMS+NATURE | 2 rounds of SUMS and NATURE (1 each) | AKADEMIA | learn |
| `d_math_riddles` | 1 | RACHUNKI+ZAGADKI | SUMS+RIDDLES | 2 rounds of SUMS and RIDDLES (1 each) | AKADEMIA | learn |
| `d_math_words` | 1 | RACHUNKI+SŁÓWKA | SUMS+WORDS | 2 rounds of SUMS and WORDS (1 each) | AKADEMIA | learn |
| `d_shop_clock` | 1 | SKLEPIK+ZEGAR | SHOP+CLOCK | 2 rounds of SHOP and CLOCK (1 each) | AKADEMIA | learn |
| `d_shop_calendar` | 1 | SKLEPIK+KALEND. | SHOP+CALENDAR | 2 rounds of SHOP and CALENDAR (1 each) | AKADEMIA | learn |
| `d_shop_patterns` | 1 | SKLEPIK+WZORY | SHOP+PATTERNS | 2 rounds of SHOP and PATTERNS (1 each) | AKADEMIA | learn |
| `d_shop_letters` | 1 | SKLEPIK+LITERY | SHOP+LETTERS | 2 rounds of SHOP and LETTERS (1 each) | AKADEMIA | learn |
| `d_shop_reading` | 1 | SKLEPIK+CZYTANIE | SHOP+READING | 2 rounds of SHOP and READING (1 each) | AKADEMIA | learn |
| `d_shop_colours` | 1 | SKLEPIK+KOLORY | SHOP+COLOURS | 2 rounds of SHOP and COLOURS (1 each) | AKADEMIA | learn |
| `d_shop_memory` | 1 | SKLEPIK+PAMIĘĆ | SHOP+MEMORY | 2 rounds of SHOP and MEMORY (1 each) | AKADEMIA | learn |
| `d_shop_logic` | 1 | SKLEPIK+LOGIKA | SHOP+LOGIC | 2 rounds of SHOP and LOGIC (1 each) | AKADEMIA | learn |
| `d_shop_nature` | 1 | SKLEPIK+PRZYRODA | SHOP+NATURE | 2 rounds of SHOP and NATURE (1 each) | AKADEMIA | learn |
| `d_shop_riddles` | 1 | SKLEPIK+ZAGADKI | SHOP+RIDDLES | 2 rounds of SHOP and RIDDLES (1 each) | AKADEMIA | learn |
| `d_shop_words` | 1 | SKLEPIK+SŁÓWKA | SHOP+WORDS | 2 rounds of SHOP and WORDS (1 each) | AKADEMIA | learn |
| `d_clock_calendar` | 1 | ZEGAR+KALEND. | CLOCK+CALENDAR | 2 rounds of CLOCK and CALENDAR (1 each) | AKADEMIA | learn |
| `d_clock_patterns` | 1 | ZEGAR+WZORY | CLOCK+PATTERNS | 2 rounds of CLOCK and PATTERNS (1 each) | AKADEMIA | learn |
| `d_clock_letters` | 1 | ZEGAR+LITERY | CLOCK+LETTERS | 2 rounds of CLOCK and LETTERS (1 each) | AKADEMIA | learn |
| `d_clock_reading` | 1 | ZEGAR+CZYTANIE | CLOCK+READING | 2 rounds of CLOCK and READING (1 each) | AKADEMIA | learn |
| `d_clock_colours` | 1 | ZEGAR+KOLORY | CLOCK+COLOURS | 2 rounds of CLOCK and COLOURS (1 each) | AKADEMIA | learn |
| `d_clock_memory` | 1 | ZEGAR+PAMIĘĆ | CLOCK+MEMORY | 2 rounds of CLOCK and MEMORY (1 each) | AKADEMIA | learn |
| `d_clock_logic` | 1 | ZEGAR+LOGIKA | CLOCK+LOGIC | 2 rounds of CLOCK and LOGIC (1 each) | AKADEMIA | learn |
| `d_clock_nature` | 1 | ZEGAR+PRZYRODA | CLOCK+NATURE | 2 rounds of CLOCK and NATURE (1 each) | AKADEMIA | learn |
| `d_clock_riddles` | 1 | ZEGAR+ZAGADKI | CLOCK+RIDDLES | 2 rounds of CLOCK and RIDDLES (1 each) | AKADEMIA | learn |
| `d_clock_words` | 1 | ZEGAR+SŁÓWKA | CLOCK+WORDS | 2 rounds of CLOCK and WORDS (1 each) | AKADEMIA | learn |
| `d_calendar_patterns` | 1 | KALEND.+WZORY | CALENDAR+PATTERNS | 2 rounds of CALENDAR and PATTERNS (1 each) | AKADEMIA | learn |
| `d_calendar_letters` | 1 | KALEND.+LITERY | CALENDAR+LETTERS | 2 rounds of CALENDAR and LETTERS (1 each) | AKADEMIA | learn |
| `d_calendar_reading` | 1 | KALEND.+CZYTANIE | CALENDAR+READING | 2 rounds of CALENDAR and READING (1 each) | AKADEMIA | learn |
| `d_calendar_colours` | 1 | KALEND.+KOLORY | CALENDAR+COLOURS | 2 rounds of CALENDAR and COLOURS (1 each) | AKADEMIA | learn |
| `d_calendar_memory` | 1 | KALEND.+PAMIĘĆ | CALENDAR+MEMORY | 2 rounds of CALENDAR and MEMORY (1 each) | AKADEMIA | learn |
| `d_calendar_logic` | 1 | KALEND.+LOGIKA | CALENDAR+LOGIC | 2 rounds of CALENDAR and LOGIC (1 each) | AKADEMIA | learn |
| `d_calendar_nature` | 1 | KALEND.+PRZYRODA | CALENDAR+NATURE | 2 rounds of CALENDAR and NATURE (1 each) | AKADEMIA | learn |
| `d_calendar_riddles` | 1 | KALEND.+ZAGADKI | CALENDAR+RIDDLES | 2 rounds of CALENDAR and RIDDLES (1 each) | AKADEMIA | learn |
| `d_calendar_words` | 1 | KALEND.+SŁÓWKA | CALENDAR+WORDS | 2 rounds of CALENDAR and WORDS (1 each) | AKADEMIA | learn |
| `d_patterns_letters` | 1 | WZORY+LITERY | PATTERNS+LETTERS | 2 rounds of PATTERNS and LETTERS (1 each) | AKADEMIA | learn |
| `d_patterns_reading` | 1 | WZORY+CZYTANIE | PATTERNS+READING | 2 rounds of PATTERNS and READING (1 each) | AKADEMIA | learn |
| `d_patterns_colours` | 1 | WZORY+KOLORY | PATTERNS+COLOURS | 2 rounds of PATTERNS and COLOURS (1 each) | AKADEMIA | learn |
| `d_patterns_memory` | 1 | WZORY+PAMIĘĆ | PATTERNS+MEMORY | 2 rounds of PATTERNS and MEMORY (1 each) | AKADEMIA | learn |
| `d_patterns_logic` | 1 | WZORY+LOGIKA | PATTERNS+LOGIC | 2 rounds of PATTERNS and LOGIC (1 each) | AKADEMIA | learn |
| `d_patterns_nature` | 1 | WZORY+PRZYRODA | PATTERNS+NATURE | 2 rounds of PATTERNS and NATURE (1 each) | AKADEMIA | learn |
| `d_patterns_riddles` | 1 | WZORY+ZAGADKI | PATTERNS+RIDDLES | 2 rounds of PATTERNS and RIDDLES (1 each) | AKADEMIA | learn |
| `d_patterns_words` | 1 | WZORY+SŁÓWKA | PATTERNS+WORDS | 2 rounds of PATTERNS and WORDS (1 each) | AKADEMIA | learn |
| `d_letters_reading` | 1 | LITERY+CZYTANIE | LETTERS+READING | 2 rounds of LETTERS and READING (1 each) | AKADEMIA | learn |
| `d_letters_colours` | 1 | LITERY+KOLORY | LETTERS+COLOURS | 2 rounds of LETTERS and COLOURS (1 each) | AKADEMIA | learn |
| `d_letters_memory` | 1 | LITERY+PAMIĘĆ | LETTERS+MEMORY | 2 rounds of LETTERS and MEMORY (1 each) | AKADEMIA | learn |
| `d_letters_logic` | 1 | LITERY+LOGIKA | LETTERS+LOGIC | 2 rounds of LETTERS and LOGIC (1 each) | AKADEMIA | learn |
| `d_letters_nature` | 1 | LITERY+PRZYRODA | LETTERS+NATURE | 2 rounds of LETTERS and NATURE (1 each) | AKADEMIA | learn |
| `d_letters_riddles` | 1 | LITERY+ZAGADKI | LETTERS+RIDDLES | 2 rounds of LETTERS and RIDDLES (1 each) | AKADEMIA | learn |
| `d_letters_words` | 1 | LITERY+SŁÓWKA | LETTERS+WORDS | 2 rounds of LETTERS and WORDS (1 each) | AKADEMIA | learn |
| `d_reading_colours` | 1 | CZYTANIE+KOLORY | READING+COLOURS | 2 rounds of READING and COLOURS (1 each) | AKADEMIA | learn |
| `d_reading_memory` | 1 | CZYTANIE+PAMIĘĆ | READING+MEMORY | 2 rounds of READING and MEMORY (1 each) | AKADEMIA | learn |
| `d_reading_logic` | 1 | CZYTANIE+LOGIKA | READING+LOGIC | 2 rounds of READING and LOGIC (1 each) | AKADEMIA | learn |
| `d_reading_nature` | 1 | CZYTANIE+PRZYRODA | READING+NATURE | 2 rounds of READING and NATURE (1 each) | AKADEMIA | learn |
| `d_reading_riddles` | 1 | CZYTANIE+ZAGADKI | READING+RIDDLES | 2 rounds of READING and RIDDLES (1 each) | AKADEMIA | learn |
| `d_reading_words` | 1 | CZYTANIE+SŁÓWKA | READING+WORDS | 2 rounds of READING and WORDS (1 each) | AKADEMIA | learn |
| `d_colours_memory` | 1 | KOLORY+PAMIĘĆ | COLOURS+MEMORY | 2 rounds of COLOURS and MEMORY (1 each) | AKADEMIA | learn |
| `d_colours_logic` | 1 | KOLORY+LOGIKA | COLOURS+LOGIC | 2 rounds of COLOURS and LOGIC (1 each) | AKADEMIA | learn |
| `d_colours_nature` | 1 | KOLORY+PRZYRODA | COLOURS+NATURE | 2 rounds of COLOURS and NATURE (1 each) | AKADEMIA | learn |
| `d_colours_riddles` | 1 | KOLORY+ZAGADKI | COLOURS+RIDDLES | 2 rounds of COLOURS and RIDDLES (1 each) | AKADEMIA | learn |
| `d_colours_words` | 1 | KOLORY+SŁÓWKA | COLOURS+WORDS | 2 rounds of COLOURS and WORDS (1 each) | AKADEMIA | learn |
| `d_memory_logic` | 1 | PAMIĘĆ+LOGIKA | MEMORY+LOGIC | 2 rounds of MEMORY and LOGIC (1 each) | AKADEMIA | learn |
| `d_memory_nature` | 1 | PAMIĘĆ+PRZYRODA | MEMORY+NATURE | 2 rounds of MEMORY and NATURE (1 each) | AKADEMIA | learn |
| `d_memory_riddles` | 1 | PAMIĘĆ+ZAGADKI | MEMORY+RIDDLES | 2 rounds of MEMORY and RIDDLES (1 each) | AKADEMIA | learn |
| `d_memory_words` | 1 | PAMIĘĆ+SŁÓWKA | MEMORY+WORDS | 2 rounds of MEMORY and WORDS (1 each) | AKADEMIA | learn |
| `d_logic_nature` | 1 | LOGIKA+PRZYRODA | LOGIC+NATURE | 2 rounds of LOGIC and NATURE (1 each) | AKADEMIA | learn |
| `d_logic_riddles` | 1 | LOGIKA+ZAGADKI | LOGIC+RIDDLES | 2 rounds of LOGIC and RIDDLES (1 each) | AKADEMIA | learn |
| `d_logic_words` | 1 | LOGIKA+SŁÓWKA | LOGIC+WORDS | 2 rounds of LOGIC and WORDS (1 each) | AKADEMIA | learn |
| `d_nature_riddles` | 1 | PRZYRODA+ZAGADKI | NATURE+RIDDLES | 2 rounds of NATURE and RIDDLES (1 each) | AKADEMIA | learn |
| `d_nature_words` | 1 | PRZYRODA+SŁÓWKA | NATURE+WORDS | 2 rounds of NATURE and WORDS (1 each) | AKADEMIA | learn |
| `d_riddles_words` | 1 | ZAGADKI+SŁÓWKA | RIDDLES+WORDS | 2 rounds of RIDDLES and WORDS (1 each) | AKADEMIA | learn |
| `d_cards` | 1 | CZYTAM ENCYKL. | READ THE ENCYC. | encyclopedia cards opened = 3 | ENCYKL. | learn |
| `d_skill` | 1 | ZRĘCZNOŚĆ: 2 RUNDY | SKILL: 2 ROUNDS | skill-game rounds = 2 | skill games | learn |
| `d_new` | 1 | SPRÓBUJ NOWEGO | TRY SOMETHING NEW | finish 1 round of a game not played for 7 days | AKADEMIA | learn |
| `d_mine_15` | 1 | KOPIĘ ×15 | MINE ×15 | blocks mined = 15 | KOPALNIA | gather |
| `d_mine_25` | 1 | KOPIĘ ×25 | MINE ×25 | blocks mined = 25 | KOPALNIA | gather |
| `d_mine_40` | 1 | KOPIĘ ×40 | MINE ×40 | blocks mined = 40 | KOPALNIA | gather |
| `d_ore_coal` | 1 | WĘGIEL ×5 | COAL ×5 | 5 `coal` mined | KOPALNIA | gather |
| `d_ore_copper_ore` | 1 | MIEDŹ ×3 | COPPER ×3 | 3 `copper_ore` mined | KOPALNIA | gather |
| `d_ore_iron_ore` | 3 | ŻELAZO ×3 | IRON ×3 | 3 `iron_ore` mined | KOPALNIA | gather |
| `d_ore_lapis_lazuli` | 3 | LAPIS ×2 | LAPIS ×2 | 2 `lapis_lazuli` mined | KOPALNIA | gather |
| `d_ore_gold_ore` | 5 | ZŁOTO ×2 | GOLD ×2 | 2 `gold_ore` mined | KOPALNIA | gather |
| `d_ore_red_dust` | 5 | CZERWONY PYŁ ×2 | RED DUST ×2 | 2 `red_dust` mined | KOPALNIA | gather |
| `d_ore_diamond` | 8 | DIAMENT ×1 | DIAMOND ×1 | 1 `diamond` mined | KOPALNIA | gather |
| `d_logs_10` | 1 | DREWNO ×10 | LOGS ×10 | logs chopped = 10 | LAS | gather |
| `d_logs_20` | 1 | DREWNO ×20 | LOGS ×20 | logs chopped = 20 | LAS | gather |
| `d_log_oak` | 1 | DĄB ×8 | OAK ×8 | 8 `oak_log` chopped | LAS | gather |
| `d_mob_zombie` | 2 | ZOMBIE ×1 | ZOMBIE ×1 | 1 `zombie` defeated | left screen | adventure |
| `d_log_birch` | 3 | BRZOZA ×8 | BIRCH ×8 | 8 `birch_log` chopped | LAS | gather |
| `d_mob_spider` | 4 | PAJĄK ×1 | SPIDER ×1 | 1 `spider` defeated | left screen | adventure |
| `d_mob_skeleton` | 6 | SZKIELET ×1 | SKELETON ×1 | 1 `skeleton` defeated | left screen | adventure |
| `d_log_dark_oak` | 7 | CIEMNY DĄB ×8 | DARK OAK ×8 | 8 `dark_oak_log` chopped | LAS | gather |
| `d_mob_slimey` | 8 | GLUCIAK ×1 | SLIMEY ×1 | 1 `slimey` defeated | left screen | adventure |
| `d_log_spruce` | 9 | ŚWIERK ×8 | SPRUCE ×8 | 8 `spruce_log` chopped | LAS | gather |
| `d_mob_frostray` | 10 | SZRONIAK ×1 | FROSTRAY ×1 | 1 `frostray` defeated | left screen | adventure |
| `d_log_jungle` | 11 | TROPIKALNE ×8 | JUNGLE WOOD ×8 | 8 `jungle_log` chopped | LAS | gather |
| `d_mob_creepy` | 12 | CREEPY ×1 | CREEPY ×1 | 1 `creepy` defeated | left screen | adventure |
| `d_log_acacia` | 13 | AKACJA ×8 | ACACIA ×8 | 8 `acacia_log` chopped | LAS | gather |
| `d_mob_sandman` | 14 | PIASKUN ×1 | SANDMAN ×1 | 1 `sandman` defeated | left screen | adventure |
| `d_log_mangrove` | 15 | NAMORZYN ×8 | MANGROVE ×8 | 8 `mangrove_log` chopped | LAS | gather |
| `d_mob_sunken` | 16 | UTOPEK ×1 | SUNKEN ×1 | 1 `sunken` defeated | left screen | adventure |
| `d_log_cherry` | 17 | WIŚNIA ×8 | CHERRY ×8 | 8 `cherry_log` chopped | LAS | gather |
| `d_mob_zephyr` | 18 | ZEFIR ×1 | ZEPHYR ×1 | 1 `zephyr` defeated | left screen | adventure |
| `d_log_crimson` | 20 | SZKARŁATNE ×8 | CRIMSON ×8 | 8 `crimson_log` chopped | LAS | gather |
| `d_mob_ember` | 21 | ŻAREK ×1 | EMBER ×1 | 1 `ember` defeated | left screen | adventure |
| `d_log_purpura` | 24 | PURPURA ×8 | PURPURA ×8 | 8 `purpura_log` chopped | LAS | gather |
| `d_mob_wanderman` | 25 | WANDERMAN ×1 | WANDERMAN ×1 | 1 `wanderman` defeated | left screen | adventure |
| `d_apples` | 1 | JABŁKA ×3 | APPLES ×3 | 3 `apple` got | LAS | gather |
| `d_mobs_2` | 2 | DWA MOBY | TWO MOBS | mobs defeated = 2 | left screen | adventure |
| `d_fish_5` | 2 | RYBY ×5 | FISH ×5 | fish caught = 5 | ŁOWISKO | gather |
| `d_fish_10` | 2 | RYBY ×10 | FISH ×10 | fish caught = 10 | ŁOWISKO | gather |
| `d_fish_raw_cod` | 2 | DORSZ ×3 | COD ×3 | 3 `raw_cod` caught | ŁOWISKO | gather |
| `d_fish_raw_salmon` | 2 | ŁOSOŚ ×3 | SALMON ×3 | 3 `raw_salmon` caught | ŁOWISKO | gather |
| `d_fish_tropical_fish` | 11 | KOLOROWE RYBKI ×2 | TROPICAL FISH ×2 | 2 `tropical_fish` caught | ŁOWISKO | gather |
| `d_fish_pufferfish` | 15 | ROZDYMKA ×1 | PUFFERFISH ×1 | 1 `pufferfish` caught | ŁOWISKO | gather |
| `d_fish_kelp` | 2 | WODOROSTY ×2 | KELP ×2 | 2 `kelp` caught | ŁOWISKO | gather |
| `d_plant` | 3 | SIEJĘ ×4 | PLANT ×4 | seeds planted = 4 | FARMA | gather |
| `d_harvest` | 3 | ZBIERAM ×4 | HARVEST ×4 | plots harvested = 4 | FARMA | gather |
| `d_crop_wheat` | 3 | ZBIÓR: PSZENICA | HARVEST: WHEAT | 1 `wheat` harvested | FARMA | gather |
| `d_crop_carrot` | 3 | ZBIÓR: MARCHEWKI | HARVEST: CARROTS | 1 `carrot` harvested | FARMA | gather |
| `d_crop_potato` | 3 | ZBIÓR: ZIEMNIAKI | HARVEST: POTATOES | 1 `potato` harvested | FARMA | gather |
| `d_crop_beetroot` | 3 | ZBIÓR: BURAKI | HARVEST: BEETROOTS | 1 `beetroot` harvested | FARMA | gather |
| `d_crop_melon` | 3 | ZBIÓR: ARBUZ | HARVEST: MELON | 1 `melon` harvested | FARMA | gather |
| `d_crop_pumpkin` | 3 | ZBIÓR: DYNIA | HARVEST: PUMPKIN | 1 `pumpkin` harvested | FARMA | gather |
| `d_bonemeal` | 6 | MĄCZKA KOSTNA | BONE MEAL | 1 `bone_meal` used | FARMA | gather |
| `d_feed_3` | 2 | KARMIĘ ×3 | FEED ×3 | feedings = 3 | ZWIERZAKI | animals |
| `d_feed_5` | 2 | KARMIĘ ×5 | FEED ×5 | feedings = 5 | ZWIERZAKI | animals |
| `d_present` | 2 | PREZENT | A PRESENT | present from a full animal = 1 | ZWIERZAKI | animals |
| `d_feed_chicken` | 2 | KARMA: KURA | FEED: CHICKEN | 2 feedings of `chicken` | ZWIERZAKI | animals |
| `d_feed_cow` | 4 | KARMA: KROWA | FEED: COW | 2 feedings of `cow` | ZWIERZAKI | animals |
| `d_feed_sheep` | 5 | KARMA: OWCA | FEED: SHEEP | 2 feedings of `sheep` | ZWIERZAKI | animals |
| `d_feed_pig` | 6 | KARMA: ŚWINIA | FEED: PIG | 2 feedings of `pig` | ZWIERZAKI | animals |
| `d_feed_horse` | 8 | KARMA: KOŃ | FEED: HORSE | 2 feedings of `horse` | ZWIERZAKI | animals |
| `d_feed_cat` | 10 | KARMA: KOT | FEED: CAT | 2 feedings of `cat` | ZWIERZAKI | animals |
| `d_feed_wolf` | 1 | KARMA: PIES | FEED: DOG | 2 feedings of `wolf` | ZWIERZAKI | animals |
| `d_feed_fox` | 12 | KARMA: LIS | FEED: FOX | 2 feedings of `fox` | ZWIERZAKI | animals |
| `d_feed_rabbit` | 14 | KARMA: KRÓLIK | FEED: RABBIT | 2 feedings of `rabbit` | ZWIERZAKI | animals |
| `d_feed_axolotl` | 7 | KARMA: AKSOLOTL | FEED: AXOLOTL | 2 feedings of `axolotl` | ZWIERZAKI | animals |
| `d_feed_frog` | 16 | KARMA: ŻABA | FEED: FROG | 2 feedings of `frog` | ZWIERZAKI | animals |
| `d_feed_goat` | 9 | KARMA: KOZA | FEED: GOAT | 2 feedings of `goat` | ZWIERZAKI | animals |
| `d_feed_polar_bear` | 18 | KARMA: MIŚ POLARNY | FEED: POLAR BEAR | 2 feedings of `polar_bear` | ZWIERZAKI | animals |
| `d_feed_parrot` | 11 | KARMA: PAPUGA | FEED: PARROT | 2 feedings of `parrot` | ZWIERZAKI | animals |
| `d_feed_panda` | 19 | KARMA: PANDA | FEED: PANDA | 2 feedings of `panda` | ZWIERZAKI | animals |
| `d_feed_camel` | 13 | KARMA: WIELBŁĄD | FEED: CAMEL | 2 feedings of `camel` | ZWIERZAKI | animals |
| `d_feed_llama` | 21 | KARMA: LAMA | FEED: LLAMA | 2 feedings of `llama` | ZWIERZAKI | animals |
| `d_feed_fish` | 15 | KARMA: RYBKI | FEED: FISH | 2 feedings of `fish` | ZWIERZAKI | animals |
| `d_feed_turtle` | 22 | KARMA: ŻÓŁW | FEED: TURTLE | 2 feedings of `turtle` | ZWIERZAKI | animals |
| `d_feed_dolphin` | 23 | KARMA: DELFIN | FEED: DOLPHIN | 2 feedings of `dolphin` | ZWIERZAKI | animals |
| `d_feed_bee` | 17 | KARMA: PSZCZOŁA | FEED: BEE | 2 feedings of `bee` | ZWIERZAKI | animals |
| `d_feed_fire_salamander` | 20 | KARMA: SALAMANDRA | FEED: SALAMANDER | 2 feedings of `fire_salamander` | ZWIERZAKI | animals |
| `d_craft_planks` | 1 | ZRÓB: DESKI | MAKE: PLANKS | `*_planks` crafted | WARSZTAT | build |
| `d_craft_stick` | 1 | ZRÓB: PATYKI | MAKE: STICKS | `stick` crafted | WARSZTAT | build |
| `d_craft_bread` | 3 | ZRÓB: CHLEB | MAKE: BREAD | `bread` crafted | WARSZTAT | build |
| `d_craft_pumpkin_pie` | 3 | CIASTO DYNIOWE | MAKE: PUMPKIN PIE | `pumpkin_pie` crafted | WARSZTAT | build |
| `d_craft_beetroot_soup` | 3 | ZUPA BURACZKOWA | BEETROOT SOUP | `beetroot_soup` crafted | WARSZTAT | build |
| `d_craft_bone_meal` | 6 | ZRÓB: MĄCZKA | MAKE: BONE MEAL | `bone_meal` crafted | WARSZTAT | build |
| `d_craft_gust_ball` | 18 | ZRÓB: KULE WICHRU | MAKE: GUST BALLS | `gust_ball` crafted | WARSZTAT | build |
| `d_craft_tool` | 1 | NOWE NARZĘDZIE | MAKE: A NEW TOOL | `tool` crafted | WARSZTAT | build |
| `d_repair` | 1 | NAPRAWA | REPAIR | tool repaired = 1 | WARSZTAT | build |
| `d_smelt_iron_ingot` | 3 | SZTABKI ŻELAZA ×4 | IRON INGOTS ×4 | 4 `iron_ingot` from the furnace | WARSZTAT | build |
| `d_smelt_copper_ingot` | 1 | SZTABKI MIEDZI ×4 | COPPER INGOTS ×4 | 4 `copper_ingot` from the furnace | WARSZTAT | build |
| `d_smelt_gold_ingot` | 5 | SZTABKI ZŁOTA ×2 | GOLD INGOTS ×2 | 2 `gold_ingot` from the furnace | WARSZTAT | build |
| `d_smelt_glass` | 1 | SZKŁO ×4 | GLASS ×4 | 4 `glass` from the furnace | WARSZTAT | build |
| `d_smelt_brick` | 1 | CEGŁY ×4 | BRICKS ×4 | 4 `brick` from the furnace | WARSZTAT | build |
| `d_smelt_charcoal` | 1 | WĘGIEL DRZEWNY ×4 | CHARCOAL ×4 | 4 `charcoal` from the furnace | WARSZTAT | build |
| `d_smelt_cooked_meat` | 1 | PIECZEŃ ×2 | ROAST MEAT ×2 | 2 `cooked_meat` from the furnace | WARSZTAT | build |
| `d_smelt_cooked_fish` | 2 | PIECZONA RYBA ×2 | COOKED FISH ×2 | 2 `cooked_cod` or `cooked_salmon` from the furnace | WARSZTAT | build |
| `d_smelt_baked_potato` | 3 | PIEKĘ ZIEMNIAKI ×3 | BAKE POTATOES ×3 | 3 `baked_potato` from the furnace | WARSZTAT | build |
| `d_sell` | 2 | SPRZEDAJ ×5 | SELL ×5 | items sold = 5 | TARG | gather |
| `d_buy_seeds` | 3 | KUP NASIONA | BUY SEEDS | 1 `seeds` bought | TARG + FARMA | gather |
| `d_rest` | 1 | ODPOCZNIJ W DOMU | REST AT HOME | rest in the house = 1 | DOM | build |
| `d_decor` | 2 | NOWA OZDOBA | NEW DECORATION | decorations placed in WNĘTRZE = 1 | DOM | build |
| `d_eat` | 1 | ZJEDZ COŚ | EAT SOMETHING | food eaten = 1 | BOHATER | build |
