# TimeCraft — Game Design Document

**Version 1.2 · Xiaomi Smart Band 10 · implementation specification**

A single offline, peaceful 2D world and watchface, originally designed for a six-year-old child. Languages: English and Polish initially, with additional languages supported by architecture. English is the canonical project and content language. All filenames, directories, IDs, manifests, code, documentation and development metadata use English. Player-facing strings are resolved from `locales/`. See [Art Bible](ART_BIBLE.md), [Screen Specification](SCREEN_SPEC.md), [Content Catalog](CONTENT_CATALOG.md) and `../content/catalog.json`. Numerical balance is provisional until tested; the approved mechanics and art direction are binding. There is no working device implementation yet.

## 01 / Goals, scope and non-negotiable rules

The watchface remains beautiful, readable and useful without playing. It shows time, date, battery, steps, the player's home and selected pet. An original low-resolution pixel-art world evokes block-building games without copying official Minecraft assets, logos, sound or code. Mining, crafting, commerce, collecting, building, pets, quests, travel and learning share inventory, emeralds, discoveries, trophies and a single save.

No death, game-over, loss of acquired items through collision, hunger or absence, compulsory daily visits, paid random draws, streaks, rankings, advertising, real-money purchases, pressure or notifications urging play. No rewards for exhausting play time or rapid tapping. Pets remain safe and happy while away. Resource spending and tool wear are deliberate gameplay costs, not penalties for absence. Parents control every playable module, including encyclopedia and reward screens. Time and normal device functions remain available. No account, server, telemetry, GPS or health data beyond the local step counter and optional motion samples. No assessment of a child's real activity. Prefer finite, comprehensible activities; free building and collecting remain available without obligatory grinding.

## 02 / World architecture and navigation

WATCHFACE → PLAY → HUB → module → HUB → WATCHFACE. Each module is a scene, not a separate watchface. A permanent back or return-to-watchface action and functional system gesture are required. If access is blocked, PLAY opens a static explanation only, without using play time.

The hub uses scrollable pages with 4–6 large tiles per screen: Mine, Inventory, Workshop, Village, Friends, Home, Book, Adventures, Quests, Trophy Room and Academy. Traveller's Chest belongs to Village; appearance settings to Home; biome map is accessible from Mine and Adventures. Only unlocked tiles are shown. Show new locations once upon unlock without animated badges.

| Module | Provides | Uses |
|---|---|---|
| Mine | Blocks, ores, food, eggs, treasures, discoveries | Tools, biomes |
| Workshop | Tools, blocks, decorations | Ingredients, recipes |
| Village | Emeralds, fixed offers, free chest | Surplus resources |
| Friends | Pets, animations, discoveries, occasional products | Eggs and food |
| Home | Structures, decorations, watchface appearance | Building materials |
| Adventures | Alternative materials and treasures | Accessible biomes |
| Quests | Emeralds, items, unique mission trophies | Events from other modules |
| Academy | Practice, fixed modest rewards and badges | Parent access |
| Book and trophies | Permanent discovery and reward history | Events across all modules |
| Steps | Small resource bundles | Ordinary physical activity |

## 03 / Unlocking content

Manual parent-controlled progression is the default. Parents may activate or deactivate any module without deleting its save. A disabled workshop must not prevent basic tool recovery; disabled mining hides mining quests. Automatic progression requires explicit parent approval; milestones are permanent, not time-, login- or luck-based. Parents can enable all locations regardless of milestones.

| Chapter | Features | Readiness for next chapter |
|---|---|---|
| 1 Explorer | Mine, inventory, book, steps, parent panel | Discover three material types, change tool, return to hub |
| 2 Crafter | Workshop, shop, chest, first quests | One recipe, one sale, claim a quest |
| 3 Friends | All pet habitats including aquarium | Hatch a guaranteed first egg and feed a pet |
| 4 Builder | 8x12 home, decorations, appearance, trophy room | Place and remove a block, save structure |
| 5 Traveller | More biomes, minecart, Academy | No final threshold; further discoveries by interest |

No separate aquarium chapter or Master Explorer chapter. Trophy room is visible from the first claimed mission, even before Home is unlocked. Expand existing modules rather than introducing artificial ranks.

## 04 / Watchface and interface direction

Device canvas 212x520 px with rounded ends; verify physical safe area. Starting safe zone x=12..200, y=55..465. Time as large readable block-built digits in two HH/MM rows, 24-hour format; optional two small torches or lamps. Short localized date; steps icon and number; separate battery icon/percentage (not character life). Custom home above ground with selected pet. Day 06:00–19:59, night 20:00–05:59, cosmetic only. PLAY button with pickaxe icon. During cooldown it is static and reads Break; tapping shows return time and remaining whole minutes. No seconds countdown on the main watchface. AOD: dim static time/date, only if packaging test succeeds.

Follow the Art Bible: crisp low-resolution sprites, 16x16 base terrain and item icons; use 24x24/32x32 only where needed. Flat front/side view, no isometric terrain, no thick black outlines around hero or pets, nearest-neighbor scaling. Earth, green, stone and turquoise palette; bright green emeralds. Default instruction text at least 18 px, controls 22–26 px, clock larger. Most touch targets at least 40x40 px except grids; zoom available for building. No controls compressed by adjacent long labels; parent settings stack vertically. Rotate minecart view only if touch/rotation adapter works; otherwise portrait fallback. Text and numbers are always rendered separately from production graphics.

Digit skins: dirt, wood, stone, iron, gold, diamond, emerald, crystal, snow, cherry. Unlock with discovery of corresponding material, not purchase. Backdrop from discovered biome, home from saved structure, pet from hatching, trophy from earning. Appearance changes are explicit, not automatic; free and do not spend items. Static scene option reduces battery use; clock updates independently of game.

## 05 / Parent panel and game clock

Default budget B=300 seconds of active game time, cooldown C=3300 seconds after exhaustion; rolling interval, not a fixed clock-hour window. Unused budget survives exit and does not stack; if at least C has elapsed since the last exit with a partially used budget, restore one full budget. Example: play 14:00–14:03 and 14:20–14:22, then cooldown until 15:17; instead returning at 15:00 after a 57-minute break restores the full five minutes. Parent choices: session 1/3/5/10/15 min, cooldown 15/30/45/55/60/90 min, optional daily cap 10/15/20/30/45/60 min or disabled. Daily cap disabled by default; 20 min is an optional additional safeguard. Quiet hours 19:00–08:00 by default, editable or disabled. Settings do not automatically restore used time.

Access: hold date for five seconds, then enter a four-digit PIN. First launch requires parent-set PIN, confirmed twice, no public default. Five failed attempts lock panel entry for 60 seconds; time remains accessible. Persist attempt counter and PIN protection. This is local game access control, not a system-level Xiaomi parental control: removing a watchface or modifying its files may bypass it. Immediate manual lock/unlock; one-time additional B minutes requires PIN and confirmation, with no reset of the daily cap unless explicitly approved. Unlock respects quiet hours, cooldown and daily cap. Parent settings include module flags, sensors, chest, steps, reduced motion and Academy difficulty. Remote control is out of scope.

States: CLOCK, AVAILABLE, PLAYING, COOLDOWN, DAILY_LOCK, QUIET, MANUAL_LOCK. Priority: MANUAL_LOCK > QUIET > DAILY_LOCK > COOLDOWN > AVAILABLE. A common GameGate checks entry and each mutation, including wake. Play time includes menus, reading and all games, not the clock, parent panel, static lock explanation, sleeping display or background app. Measure with monotonic time. Persist usage at most every five seconds and on transitions, exit, sleep and close; reserve each five-second lease before use so an unexpected restart cannot recover already reserved time. Track cooldown and date using wall clock plus last trusted timestamp. Backward clock change retains locks/time and requires PIN correction; a large forward jump in one boot cannot shorten the cooldown. A valid RTC may account for downtime after reboot; without a trusted clock, manipulation cannot be fully prevented. Reset daily usage only on trusted local date change; never reset an active cooldown. Settings take effect immediately without refunding used time.

On exhaustion, stop initiating actions, complete the atomic transaction only (not the whole level), save and show a static summary for at most eight seconds, then return to the watchface. Example: “Great adventure, Jerzyk! Today: 24 blocks, 3 discoveries, 12 emeralds, 1 egg. Your treasures are safe.” Use actual nonzero values, 1–3 short sentences and language-specific plurals. The break explanation may include a static current/return clock illustration for learning time. Do not show a ticking seconds countdown or a prompt to resume immediately. Clock and home preview remain available, all world interaction stops.

## 06 / Mine: loop and rules

4x6 grid, tile around 44 px, biome/depth at top and three tool slots at bottom; extra tools via selection. Each cell stores visible block, HP and preselected next content. A valid hit shows a crack; at zero HP, a 150–250 ms break effect, transfer item and reveal next block. Pick next content once and persist it, preventing restart rerolls. No required cell or time pressure. Depth increases every 12 mined blocks and is exploration information only. Back is always accessible; preserve grid on exit.

Soft blocks HP 1, stone/wood 2, ores 3, special 4. Correct tool power: wooden/stone 1, iron/golden 2, diamond/netherite 3. At most one mined block per accepted action. Wrong tools take two hits instead of one for soft blocks; inaccessible hard ores do not consume durability. Show required tool. Hand can obtain dirt, wood and plants to recover basic crafting. Minimum tiers: copper/coal wooden; iron/lapis stone; gold/diamond/redstone/emerald iron; obsidian/ancient debris diamond. Always at least six accessible cells; offer biome switching or a guaranteed basic path. Do not trap player behind hard blocks. Tap debounce 250 ms, animations do not require waiting for a reward screen.

Biome weights: 65% common, 22% uncommon, 10% rare, 3% special; uniform within eligible group. Exclude content unavailable by chapter/biome except visible ores requiring a higher tool. After 20 mined blocks without a first discovery, reveal a new eligible undiscovered block if one exists. Do not expose this as a countdown or streak. No essential progress depends on random loot. First chicken spawn egg and five wheat seeds guaranteed when Friends unlocks. Ordinary block/ore produces one corresponding item; chest or cache yields a biome-specific item. No extra reward for tapping faster. Catalog controls rarity, sources and item IDs; a `tile.diamond_ore` world texture and `item.diamond` inventory icon refer to the same catalog discovery without creating a new gameplay resource.

## 07 / Inventory, crafting and trade

Inventory categories: materials, ores, food, eggs, tools, decorations, treasures. Three-column grid or list, icon + count, owned/all filter. Stack maximum 9999, no type-count limit. Avoid losing overflow: reject an operation that would exceed capacity or raise technical capacity. No dropping items by accident. Discoveries persist after consumption or sale. Tools are instances with UID, tier and durability; a broken tool remains for repair. Basic recovery must always be possible using hand-collected resources.

Workshop: select recipe icon, display ingredients with available/required quantities and result, CRAFT button. Optional automatic 3x3 animation; precise slot placement is not required (an optional Academy activity). Deduct inputs and add output atomically. One durability point per successful tool hit, not a tap in air. Repair with one tier material restores 40% of max durability rounded up, capped at max. Tier values are design defaults.

| Tier | Durability | Power |
|---|---:|---:|
| Wooden | 30 | 1 |
| Stone | 75 | 1 |
| Iron | 150 | 2 |
| Golden | 100 | 2 |
| Diamond | 300 | 3 |
| Netherite | 600 | 3 |

Pickaxe 3 materials + 2 sticks; shovel 1 + 2; axe 3 + 2. One oak log → four oak planks; two planks → four sticks; two iron ingots → shears; three sticks + two string → fishing rod. Netherite upgrade consumes the matching diamond tool plus one netherite ingot. Refine iron, copper, gold and ancient debris in the workshop; no separate furnace timer. Catalog lists all exact recipes. Golden tools are optional. Unlock places separately from expensive materials.

Emeralds are the single currency; mining emerald ore yields an ore item, refining yields one currency unit. Decorative emerald block can be purchased or crafted with currency; do not double-count value. Visible item, quantity, price; sell common at 1 per 5, uncommon at 1 per 2, rare 2 each, special 5 each; buy at 3 per 5, 3 per 2, 5 each, 12 each respectively. Crafted, pet-produced and shop-only goods are not sellable by default; eggs, unique treasures, quest-protected items and trophies not sellable. Shop offers discovered ordinary materials plus basic food/wood even before discovery; all shop-only decorations visible after building unlock. Fixed egg variants and prices (12–30 emeralds, catalog is authoritative); first chicken free. Protect last two planks and two sticks if player has no usable basic tool. No debt, expiry, auction or paid random offers. Verify balance and inventory in atomic transaction; debounce double purchase. No profitable buy/craft/sell loops. Starter bag, tools and wallet from catalog defaults.

## 08 / Traveller's Chest and treasures

One free chest at first availability; next after local date changes and at least 20 hours since opening. At most one available; no stacking, expiry, streak or notifications. Parent can disable it. Other chests are finds or mission rewards, never paid draws. Contents: 50% three ordinary materials, 30% two food/plants, 15% one rare material, 5% one egg/decoration from an enabled module; fallback three oak planks if pool unavailable. Save result before animation; opening is atomic and loot already stored before returning. Short lid-opening and light effect, no slot-machine or near-miss animation. Every required item has an alternative acquisition path through exploration, shop or crafting.

## 09 / Biomes and discovery catalog

Ten biomes: Plains, Forest, Stone Caverns, Lush Caves, Snowy Taiga, Jungle, Desert, Ocean, Cherry Grove, Nether. Plains/Forest/Stone Caverns accessible initially. Manual mode: parent enables later biomes with Traveller; automatic mode: after Traveller unlock, one completed adventure or discovery in current biome unlocks next. No required paid map or energy gate; a map may change appearance only. Exact ID, source, tier, recipes, pet food and quests are in `content/catalog.json` (502 discovery cards, 86 pet variants and 86 eggs, 35 recipes, 25 mission trophies). Original simplified variants, not a claim of exact Minecraft parity. `name_key` and `title_key` resolve player-facing text from locales. Entries are activated by chapter/module flags. Shop-only entries discovered by purchase, available after corresponding module. Every item can have multiple uses. Book shows discovered/available in enabled modules, not hundreds of inaccessible silhouettes at once. Card shows picture, name, location and use. Discover each type once, including purchases, crafts, eggs and pets as distinct cards. IDs never change with locale; future content additions retain stable IDs.

## 10 / Friends: pets and aquarium

Single module, tabs Farm, Forest, Garden, Aquarium, Jungle, Winter, Special. Spawn egg indicates exact species/variant by icon and color; select habitat, hatch 1–2 seconds, pet immediately appears. No timed incubation. Duplicate eggs may be kept, gifted to a villager for fixed three emeralds, or used to hatch a second pet; max two per variant in active world. Only visible pets are rendered; the collection itself is data. Pick a name from a short locale-specific list or use the species default, no keyboard needed. Feed the appropriate catalog food, showing the icon and available amount. Water pets go directly to aquarium. Happiness 0–5 hearts, +1 per feed/pet action (petting does not require food), never falls with time. Five hearts are cosmetic; feeding at full is optional without unnecessary spending. Reactions: heart, small hop, wag, bubbles. Chicken/cow/sheep/bee products (egg, milk, wool, honey) after first feeding and then voluntary action after a day, no stacking or daily obligation. No killing pets; fish food is a resource, never removed from the pet collection. Selected pet appears on watchface without consuming play time or energy. A pet never gets sick, dies, or disappears due to absence.

## 11 / 2D building

8x12 = 96 cells, ~23 px each. Optional 2x zoom of 4x6 cells, with pan arrows. Flat facade, not 3D building. Free starter house: 12 oak planks, four glass, eight bricks, two oak logs, eight grass blocks as preallocated builder materials. Templates are optional inspiration (house, castle, greenhouse, garden). Select material, tap or drag to paint; interpolate between touch samples (Bresenham), at most once per cell per stroke. Consume one new block and refund replaced material; same type = no change. Out of material stops painting safely, shows hint. Eraser refunds blocks. Undo last 20 strokes during scene: restore inventory deltas and cells as one operation; reset undo stack on exit. Save automatically. If continuous touch unavailable, single taps and line-fill tool (start/end). Confirm clearing work. Initially one active plan; later up to three saved projects, each with reserved materials and refunds on deletion. Two dedicated decoration/trophy slots outside grid. Watchface renders miniaturized selected project. Building counts toward GameGate.

## 12 / Minecart adventures

45 active seconds or 12 segments, whichever comes first. Calm automatic movement. Landscape view rotated if supported; otherwise portrait scrolling. Tap for single jump, ~0.7 seconds airborne; 0.4-second recovery after landing. Obstacles visible at least 2.5 seconds in advance, separated by at least 3.5 seconds. Collision slows to 60% and disables jumping for two seconds, with a neutral icon, then normal movement resumes. No lost lives, possessions, score or ability to finish. A treasure may be missed. At least two accessible items per route without jumping; others above track. No comparison score. Collect and save each resource immediately. Short end-of-route results, return to hub, no automatic restart. Early exit or play-time limit preserves all acquired loot. Lava is visual, no violence. Parent assists: remove jump lockout, slow movement, larger hitboxes. Variation by biome/route, no mandatory escalating difficulty.

## 13 / Energy and food

Character hunger/energy separate from battery: 0–5, starts at 3, decreases by one per 12 mined blocks, not in breaks. At zero, basic mining and all other activities still work. Food restores 1–2, no need to eat at full. At 4–5, +1 power against soft/ordinary blocks only; never bypass ore tier. No death, fainting, damage, sad screen or lockout. Food also serves pets; no judgement of real nutrition.

## 14 / Quests, mission trophies and achievements

Village quest board offers up to three active missions, short sentences and icons. No deadlines. Requirements use enabled modules and accessible items. Track permanent progress from acceptance except possession checks, which use current inventory. Mistakes do not reduce progress. Delivery consumes specified materials only when claimed; other tasks consume nothing. Do not offer unknown resource requirements unless guaranteed. Swap freely without cost, keeping progress; completed rewards cannot reset. Claim fixed reward atomically once. Each mission has unique `mission_<id>` trophy and optional 2–8 emeralds, item or egg. Copper/gold/cyan trophy style by category with meaningful icon; no infinite random tasks or forced daily repeat. Completed tasks remain viewable. Trophy Room separates Mission Trophies and Explorer Badges. Place any earned trophy as house/watchface decoration. All 25 exact predicates and rewards in catalog.

Global badges awarded once: first block, first recipe, 10/25/50/100/200 discoveries, first trade, first pet, 5/15 pet variants, first project, first project displayed on watchface, first adventure, 3/5 biomes, first puzzle in each of four core Academy categories, five different quests. No awards for hours played, daily streaks, steps or tap count. No leaderboards. Brief noninteractive trophy reveal.

## 15 / Explorer's Walk

Local firmware step count only; no GPS or heart rate. Provisional conversion: every 500 steps, one small three-item bundle, max four daily (deterministic rotation of seeds, sticks, apples, stone). This is not a health goal. No progress-to-next-bundle display on the watchface or mandatory step-gated special item. Reconcile after wake/resume. Persist local day, highest observed step count and credited bundles. First reading establishes baseline unless adapter supplies a trustworthy daily total; in that case safely credit existing steps with deduplication. No double credit after counter reset, no estimation of skipped days. At cooldown, auto-credit without notification; optional report on next voluntary session. No late-night walking prompt, comparisons or shaking incentives. Exclude motion-game step deltas where possible; otherwise pause credit and rebaseline during such sessions. Step detection is not fraud-proof. Parent toggle. If API unavailable, disable bundles only, not clock or game.

## 16 / Motion sensors and gestures

Accelerometer, gyroscope and compass hardware are reported; community MB10-SensorTest shows experiments but warns about resets. Firmware Lua access is unverified. Do not assume Vela JS API maps to Lua. Require `motion_supported`, explicit parent consent and successful device test; OFF by default. Every motion action has touch equivalent, never required for exclusive loot. Calm small wrist movements seated in clear space, no vigorous arm swings, hitting objects or playing while walking. No reward for force or speed beyond safe cap. Exit at will; haptics only if supported.

Motion mining: select block, choose motion mode, one-second neutral calibration. Initial sample target 20 Hz subject to API. Estimate gravity with low-pass filter, detect gentle up/down or tilt-and-return using 0.25–0.5 g preliminary dynamic threshold, hysteresis and neutral state; tune on device. One recognized cycle = one normal hit with identical durability, max one hit/sec. Ignore shaking, abrupt gestures, repeated motion without neutral return. Max 20 seconds per motion series, no autorestart; return to mine and offer touch. Crack animation per hit. Exit/sleep/cooldown/error/pause unsubscribes, clears timer and saves. No samples for two seconds → use touch. No raw sample persistence.

Fishing: select place, small tilt casts, visible persistent bubble, tap or tilt to reel. No reaction-time requirement. One water resource/food from defined pool; never take a collection pet. Touch fallback Cast/Reel. Crystal Balance: gently tilt left/right to three broad targets, no drop or time limit, arrows as fallback. Motion feeding: select food, tilt to pour seeds; same transaction as tap. Minecart optional small jump gesture with identical jump limits, touch default. Compass: gently orient wrist in place toward indicated cardinal direction; no street search/distance reward. Do not use microphone, heart rate or light to induce activity. Disable experimental features if they cause reset or poor frame rate.

## 17 / Academy: educational games ages 5–7

Each activity has 3–5 questions or a short route, no countdown, loss or score deduction. Incorrect answer gives calm hint; after two attempts show assistance; skip without penalty. No ability grading. Three selectable difficulty levels, no required perfection. First completed level in each category grants two emeralds plus badge/discovery; repeats for enjoyment without currency. Educational quest rewards are one-time. End with brief praise and return; never restart automatically. Parent flag, normally Traveller unlock, earlier manual access possible.

| Game | Skill | Levels/rules |
|---|---|---|
| Number Shop | Counting, comparing, arithmetic | Count 1–5, 1–10, then add/subtract to 20; three large options and item pictures |
| Village Clock | Reading time | Full hours, half-hours, quarters and simple time differences |
| Reading Signs | Reading | Match picture to short word, then two syllables, then short sentence |
| Blacksmith Patterns | Sequences | Complete AB, ABC, AAB using shapes as well as color |
| Chest Memory | Working memory | 2x2, 2x3, 3x4 matching pairs without move limit |
| Robot Path | Planning and directions | 2/3/4 arrows on 3x4 grid; run; return to start on error without loss |
| Sorting | Categorization and nature | Match tool/block, pet/food, recipe/material; three options |
| Mosaic | Visual and motor skills | Copy 3x3, 4x4, 5x5 pattern; optional preview, no timer |
| Crystal Balance | Coordination | Three broad then smaller targets; motion or touch; no falling |
| Minecart | Coordination | Separate Adventures module, not an exam |

Deterministic prompts from small numeric ranges and local dictionaries, no external AI. Clock includes HH:MM and analog face. Reading lists and sentences reside in `locales/en_reading.json` and `locales/pl_reading.json`; future languages require appropriate educational content, not literal syllable translation. No violent text. No reward for speed. Initial Academy release: Number Shop, Blacksmith Patterns, Reading Signs, Village Clock; later remaining activities.

## 18 / Technology and implementation architecture

Target o66, Lua 5.4 and LVGL community examples, exact firmware unknown. EasyFace Gen2 `.face`/`.bin` package. Band10 Toolkit helps inspect standard resources and AOD but lacks full script/touch packing. RedBand-GB provides examples of packer, `lua/main.lua`, timers, input and save. Verify licenses; implement original domain and assets; do not bundle ROMs or ambiguous-license code. Validate packer against legally reusable reference (e.g. MIT facebin), verify header magic 5A A5 34 12, sizes/offsets, entrypoint sentinel, manifest, preview dimensions. Start without AOD then test separately. Use platform adapter, do not invent APIs or modify firmware/root device. Manual installation through Notify after reviewing recovery, retain working system watchface, preferably use a resettable test unit without valuable data; no automatic install.

```
app/lua/main.lua
app/lua/platform.lua
app/lua/domain/{state,gate,inventory,craft,trade,mine,pets,build,missions,travel,academy}.lua
app/lua/ui/{clock,hub,mine,bag,workshop,market,pets,build,book,travel,quests,trophies,academy,parent}.lua
app/lua/content/        # generated from content/catalog.json
art/production/        # original PNG sprites, palette, licensed font
locales/               # localized text and reading material
tools/                 # atlas generator, packer, validation
simulator/             # desktop mock of LVGL, input, time and sensors
tests/                 # unit, integration, fixtures, round-trip
dist/                  # .face/.bin, preview, hash and release notes
```

Domain is independent of LVGL. UI dispatches validated actions through GameGate; reducer returns state and events. Every reward uses `grant(id, qty, source, txid)` and discovery; achievements react once. Adapter handles time, touch, motion and wake; scenes provide enter/render/exit/suspend/resume; exit destroys objects, timers, subscriptions and unused sprite references. Load graphics by scene, bounded LRU after tests, not all 502 icons together. Initial unverified targets: package <4 MB V1, <8 MB full; animation 10–15 FPS, minecart ≥15 FPS; render static outside play; clock timer once per second/minute; sensors only during gesture. If memory limited, simplify effects rather than persistence or GameGate. No networking. Simulator does not establish hardware compatibility.

## 19 / Persistence and state model

One versioned state document with generation and checksum, alternating A/B copies. Write inactive copy, close and verify; load highest valid generation. Verify storage rights. All economic transactions and rewards atomic; failed write must not show success. Minor hits may batch up to five seconds; acquired resources persist immediately. Time/game saved together or separate small parent lease record when required. Explicit tested migrations; no silent reset on update. If both copies invalid, clock-only mode and parent message. Local export/import possible later if platform permits. Persistence after switching/reinstalling is unverified; mandatory test. Factory reset resilience not promised.

```
state = {
 version, generation, worldSeed, rngState,
 settings: {pinHash,salt,sessionSec,cooldownSec,dailyCapSec,quietStart,quietEnd,manualLock,enabledModules,enabledBiomes,motion,steps,chest,reduceMotion,locale},
 time: {dayKey,usedToday,remainingBudget,lastExit,blockedUntil,lastWall,lease,lockAttempts},
 wallet, bag: {itemId:count}, tools: [{uid,itemId,durability}], selectedToolUid,
 discoveries: {itemId:true}, discoveredBiomes, mine: {biome,grid,depth,missCount},
 pets: [{uid,speciesId,name,happiness,lastProductDay}], selectedPet,
 house: {cells:[96 itemIds or null],decorSlots:[2],selectedProject},
 appearance: {digitSkin,biome,petUid,trophyId,showSteps},
 chest: {lastOpenedDay,lastOpenedAt}, steps: {dayKey,baseline,maxSeen,creditedPacks},
 stats: {today,lifetime,eventCounters}, quests: {active,progress,claimed},
 trophies: {missionIds,achievementIds}, academy: {completedLevels}, energy,lastTransactionId
}
```

Nonnegative integers, valid canonical English IDs, durability in bounds, unique UIDs; no direct UI mutation. Seconds and local date plus epoch, not just HH:MM. Hash/salt PIN where supported, otherwise explicitly label weak local protection and never claim strong security. Game unavailable until parent setup.

## 20 / Screen acceptance criteria

Full registry: `content/screens_manifest.json` (59 screens, 183 states). [Screen Specification](SCREEN_SPEC.md) defines production format. Every screen uses shared assets, real data and locale keys. All playable screens require GameGate and return path.

| Screen | Acceptance |
|---|---|
| Watchface | Readable without game; updates time; lock prevents entry |
| Cooldown | Correct reason and return time; no seconds countdown |
| Hub | Only enabled modules are reachable |
| Mine | 24 tiles, cracks, correct tool tier and durability, correct loot |
| Inventory | Quantities, filters; discovery remains after sale |
| Workshop | Recipe and repair cannot spend missing inputs |
| Village | Fixed prices, one free chest, no duplicate claim |
| Friends | Habitat tabs, hatching, food; aquarium included; no decay |
| Home | Refunds, swipe or fallback, undo, save and watchface display |
| Book | One discovery per catalog type |
| Quests | Up to three active, swap, correct progress, unique idempotent trophy |
| Trophy Room | Separate mission trophies and badges |
| Adventures | Biome, jump, finish; collision slows and locks jump for two seconds only |
| Academy | No failure, hints, first completion reward |
| Summary | Short localized sentences, return to clock, no next round |
| Parent | PIN, limits, modules, manual lock survive restart; vertical controls |

## 21 / Delivery plan and autonomous implementation

P0 mandatory technical proof: minimal `.bin` clock/button/timer, time/battery/steps read, write/read persistence, wake/exit, basic PIN and game lock. Sensor experiment isolated. Provide preview, hash, installation and recovery guidance. Necessary physical feedback: firmware/model, installation/restart/touch/save result and error description/screenshot. P1: clock, parent controls, mining, inventory, book, workshop, shop, chest, steps and first missions. P2: pets, building, customization and trophies. P3: biomes, adventures, Academy and validated sensors. Production phases differ from child-facing chapters; final aim is one watchface. Unknown AOD/sensor/animation compatibility must not block other modules; document fallback. No guarantee of iteration count before hardware test.

Implementation should proceed from this specification, deciding minor colors, durations and labels consistently without asking for each item. Balance changes via data; record changes. Only request user input when a physical test or fundamental requirement decision is needed. Each phase delivers test report, documentation, manifest/licenses, simulator instructions, artifact and limitations. Art direction is approved; next: canonical reusable production sprites and vertical-slice screens, then full library and interactive prototype. Do not treat generated reference boards as finished sprites.

## 22 / Mandatory validation

- GameGate: split five-minute budget, 55-minute cooldown, short exit, long break restoring partial budget, sleep/wake, reboot with lease, clock change, midnight, overnight quiet hours, manual lock during action, bonus time, daily cap, setup PIN and failed attempts. Every playable route blocks; sleep consumes no more than reserved five seconds.
- Data: 100 randomized operations with nonnegative state, duplicate claim, crash mid-write, both copies, migration, duplicate transaction, insufficient material, broken pickaxe hand recovery, erase/refund, undo stroke, material exhaustion mid-stroke, exit during chest, no loss of committed loot.
- Content: unique IDs, all recipe ingredients/outputs and eggs/pets/food exist, missions reachable under enabled modules, basic blocks per biome, no profitable purchase/craft/resale cycle. Correct prices or disable problematic resale. Check locale keys and asset paths.
- Sensors: rest false positives, gentle movement, ignored force, max one hit/sec, 20-second series, two-second no-data fallback, unsubscribe on exit/lock, exclude motion steps, failure preserves save. Set motion=false if unreliable.
- Device: minimal watchface, corner touch, localized glyphs, wake/sleep, system return, switch watchface and return, reboot, update, low battery, frame rate, memory, timer leaks, recovery, actual o66 install. AOD separate.
- Usability: child finds mine, changes tool, returns to clock, builds and understands break; adult finds settings, changes limit and locks/unlocks. Simplify if unclear, no pressure. Test English, Polish and +40% pseudo-localization.

## 23 / Risks and technical references

Device resolution and sensor hardware reported by manufacturer; community projects report Lua/LVGL, packing, touch, timers, files and sensor experiments. These are not proof that the full game works on the user's firmware. Unknown exact APIs, filesystem permissions, update persistence, steps in Lua, memory/frame rate, continuous touch, rotation, AOD and sensor stability. P0 and feature-specific hardware tests must resolve them.

- Xiaomi specifications: https://www.mi.com/global/product/xiaomi-smart-band-10/specs/
- Band10 Toolkit: https://github.com/utsabfdahal/band10-toolkit ; format https://github.com/utsabfdahal/band10-toolkit/blob/main/docs/format.md ; limitations https://github.com/utsabfdahal/band10-toolkit/blob/main/docs/limitations.md
- RedBand-GB: https://github.com/sahilsingh2402/RedBand-GB/ ; packer https://github.com/sahilsingh2402/RedBand-GB/blob/main/RedBandLuaWatchface/build_face.py
- Sensor experiment (reset warning): https://github.com/Sucharek233/MB10-SensorTest
- Lua examples: https://github.com/m0tral/MiWatchLuaWatchfaces
- Vela JS sensor API (separate, not proof for Lua): https://iot.mi.com/vela/quickapp/en/features/system/sensor.html
- Minecraft Wiki feeding inspiration: https://minecraft.wiki/w/Breeding ; original simplified game rules.

Provisional decisions: rolling cooldown, optional 20-minute daily safeguard disabled initially, balance parameters, chapter flags, rarity and gentle motion constraints. Configure without requiring further approval of every minor value; do not reward forceful motion. No hardware verification, implementation or complete production sprite library included.

## 24 / Approved art direction and localization

[Art Bible](ART_BIBLE.md) and [Screen Specification](SCREEN_SPEC.md) are normative. The three approved original boards in `art/reference/` establish aesthetic direction, not runtime assets. GDD overrides illustrative UI behavior; Art Bible governs aesthetic choices. Use canonical English identifiers everywhere, stable regardless of locale. Text and numbers are generated from localized keys, not baked into PNGs. The initial locale bundles define catalog and screen names and core UI labels; extend them with every new UI string. Each catalog entry maps to canonical asset IDs; distinct tile and item graphics share an aesthetic and discovery ID. Manifests define complete planned production scope. Reference images may display Polish sample UI because they are preserved original visual evidence, not production UI resources.


## Revision 1.3 addendum
See `PRODUCTION_ASSETS.md` for added content and binding art decisions. Existing peaceful rules, emerald economy, cooldown and offline mode remain authoritative.
