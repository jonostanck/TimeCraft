# AKADEMIA — how much content it needs (calculation)

Status: proposal, 2026-12-17, for the owner's request "riddles and educational tasks must be plentiful
so they don't start repeating soon — really a lot; calculate it". Inputs: `docs/GAME_RULES.md` §5 (Academy
round 10 XP, 3–5 tasks, first finish of a level +20, ~10 rounds a day), §16 and GDD 05 (5 min play, 55 min
break), GDD 17 (Academy games, no failure, hints, three difficulty levels, local dictionaries),
`docs/content/items.md` (the things a question can be about), ADR 0007 (size budget).
Numbers marked **(proposal)** are not in GAME_RULES; they become rules only by an ADR 0009 addendum.
The calculation is reproducible: `tmp/quests_academy/academy_volume.py` (scratch, not shipped).

## 1. Result in one table

| Question | Answer |
|---|---|
| Academy tasks a typical child sees | **~39 a day, ~270 a week, ~1 180 a month, ~14 100 a year** |
| A heavy player (8 sessions a day) | ~93 a day, ~2 800 a month, ~34 000 a year |
| Games (subjects) | **14**, each with **5 levels** (70 game-levels) |
| Distinct tasks available | **~2.3 M (band 4–5), ~2.3 M (band 6), ~3.1 M (band 7–8)** — almost all from generators |
| No-repeat target | the same task (same question, same answer) not again for **≥ 12 months** in a game the child plays at an average share, **≥ 6 months** in its favourite game (30 % of its Academy time) |
| Target met | **35 of 40** band-games at the 12-month bar (the 5 misses: clock and calendar levels 1–3 in bands A and B, WORDS in band B — few facts by nature); favourite ≥ 6 months in all except those and two lexicon-bound ones (nature, band 4–5: 4.0 months; reading, band 6: 5.2 months) — §6 |
| Hand-written content | **~1 610 short entries per language** (≈ 3 220 PL + EN), plus the 300 encyclopedia facts a language that §1 of the rules already requires |
| Storage | authored banks **~66 KB PL + ~55 KB EN = ~121 KB**; language-free relations ~3 KB; generator and task-screen code **~34 KB** (stripped) |

## 2. How many tasks a day

Play model (GDD 05 defaults; GAME_RULES §5 assumes ~4 sessions and ~10 Academy rounds a day). A round is 4
tasks (§5 says 3–5). A task takes a 4–8-year-old ~13 s (look, think, tap, see the answer); a round adds ~10 s
for the start and the praise: **~62 s a round**.

| Player | Sessions a day | Play min | Academy share | Academy min | Rounds/day | **Tasks/day** | Week | Month | Year |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Light | 2 | 10 | 40 % | 4 | 3.9 | **15** | 108 | 471 | 5 650 |
| **Typical (§5 pace)** | 4 | 20 | 50 % | 10 | 9.7 | **39** | 271 | 1 177 | 14 130 |
| Heavy | 8 | 40 | 60 % | 24 | 23 | **93** | 650 | 2 824 | 33 900 |
| Maximum the gate allows (07:00–20:00, every hour) | 13 | 65 | 70 % | 45 | 44 | 176 | 1 233 | 5 354 | 64 300 |

The typical line matches §5 (10 rounds ≈ 100 XP a day). Everything below is sized for the typical child and
checked against the heavy one.

**Share per game.** A child does not spread rounds evenly. Model: its favourite game takes **30 %** of its
Academy tasks (typical: **12 a day**, heavy: 28); the others share the rest (typical: 39 ÷ 12–14 games ≈ **3
a day** each — the "average share").

## 3. The games (subjects) and their levels

14 games. Each has **5 levels** (GDD 17 had three; five give the 4–8 range room — **proposal**). Every level
works with pictures, numbers and symbols; words appear only where reading *is* the skill. Answers are always
"tap one of three" (or tap n things, set the clock hands, tap arrows): no keyboard.

| Game (id) | PL / EN | L1 | L2 | L3 | L4 | L5 |
|---|---|---|---|---|---|---|
| `count` | LICZENIE / COUNTING | count 1–5 | count 1–10 | more / fewer / same | to 20 in tens frames | numbers to 100: neighbours, < > = |
| `math` | RACHUNKI / SUMS | add, take away within 5 (pictures) | ± within 10 | ± within 20, missing number | tens and ones to 100 | ± to 100, equal groups, doubles and halves |
| `shop` | SKLEPIK / SHOP (emeralds) | pay a price 1–5 | can I buy it? (wallet ≤ 10) | total of two things | change from 10, 20 | three things to 50, change from 50 |
| `clock` | ZEGAR / CLOCK | full hours | half past ("wpół do") | quarters | every 5 min; 24 h ↔ dial | how long? ±15 min … 3 h |
| `calendar` | KALENDARZ / CALENDAR | times of day (world sky) | days of the week | months, seasons | calendar page | how many days? |
| `patterns` | WZORY / PATTERNS | shapes | AB repeats | AAB, ABB, ABC | colour and shape change together | 3×3 magic square |
| `letters` | LITERY / LETTERS | same letter among three | first letter of a picture | missing letter | build the word from tiles; digraphs | spelling: right one of three |
| `reading` | CZYTANIE / READING | picture → short word | word → picture; syllables | two words (colour/number + noun, animal + verb) | sentence → picture | true or not? cloze, facts |
| `colours` | KOLORY / COLOURS | same colour (swatch → thing) | odd colour out | colour names | light → dark; count the red things | colour grid (each colour once a row) |
| `memory` | PAMIĘĆ / MEMORY | 2 pairs | 3 pairs | 6 pairs | what's missing? | remember the order |
| `logic` | LOGIKA / LOGIC | odd one out (by kind) | sort into two baskets | robot path, 2–3 arrows | robot around obstacles | analogies (cow : milk = hen : ?), life cycles |
| `nature` | PRZYRODA / NATURE | who eats / gives / lives where (pictures) | where does it come from | what is it for | true or false (relations) | fun facts: true or false |
| `riddles` | ZAGADKI / RIDDLES | picture riddles (2–3 picture clues) | two text clues | three text clues | who am I? (four clues) | hard riddles (authored) |
| `words` | SŁÓWKA / WORDS (the other language) | picture → word | game words both ways | numbers, colours, days, months | short phrases | whole sentences |

Skill games (minecart, balance; §5: 5 XP a round) are not Academy content and are not counted here.

## 4. Age bands (parent setting)

The parent panel (USTAW. → TREŚCI) gets one row **WIEK / AGE: 4–5 · 6 · 7–8** (**proposal**; GDD 05 already
lists "Academy difficulty"). The band decides which games show and which levels are open; the child may always
pick a lower level, never a level above the band. The parent may also switch single games off (e.g. WORDS).

| Band | Who | Games shown (levels) |
|---|---|---|
| **A 4–5** | pre-readers | count 1–3, math 1–2, shop 1–2, clock 1, calendar 1, patterns 1–3, letters 1–2, colours 1–3, memory 1–3, logic 1–3, nature 1–3, riddles 1 — **12 games, no text needed** |
| **B 6** | early readers | count 2–4, math 2–3, shop 2–3, clock 1–3, calendar 1–3, patterns 2–4, letters 2–4, reading 1–3, colours 2–4, memory 2–4, logic 2–4, nature 1–4, riddles 1–3, words 1–3 — **14 games** |
| **C 7–8** | readers | count 4–5, math 3–5, shop 3–5, clock 2–5, calendar 2–5, patterns 3–5, letters 3–5, reading 2–5, colours 3–5, memory 3–5, logic 3–5, nature 2–5, riddles 2–5, words 1–4 — **14 games** |

Pre-readers: the band never has sound (no speaker use is assumed on the band, unverified), so band A tasks
show the question as a picture (a "?" over the empty slot, a pulsing example the first time), never as text.

**Moving up (proposal):** after 5 rounds of a level with ≥ 3 of 4 right without a hint, the next level is
offered (a glowing arrow; the child taps it or not). Nothing ever moves down by itself.

## 5. "No repeats" — what it means and why some repetition stays

- **Verbatim repeat** = the same question with the same correct answer (for "find the same one" tasks —
  letters L1, odd-one-out, memory — the whole screen, because the distractors *are* the task). Option order,
  the picture used for counting and the clock's skin are *not* counted, so the real number of different
  screens is higher than the tables say.
- **Repetition of a fact is wanted.** Retrieval practice spread over days (the spacing effect, Leitner boxes)
  is how 4–8-year-olds keep number facts, letters and words. What bores them is the identical screen. So the
  rule is: **a fact may come back, a screen may not** — the fact returns with a new picture, new wrong
  answers, a new layout.
- **Target (proposal):** no verbatim repeat within **12 months** in any game played at an average share and
  within **6 months** in the favourite game, for the typical child. Skills with very few facts (12 full hours,
  7 days of the week) cannot meet it and should not: the child masters them in days and moves up (§6).

**Round composition (proposal):** 4 tasks = **2 new** (from the deck) + **1 review** (due from the review
queue) + **1 interleaved** (a task from the level below, or a 3rd new one if nothing is due).
**Review queue:** per game at most 8 entries `{task index, box 1–3, due day}`. A wrong answer or a hint puts
the task in box 1 (due tomorrow); right in review moves it up (due in 3, then 7 days); right in box 3 removes
it. The review re-asks the **fact** with a new surface, never the same screen.

How often a fact returns anyway (no review needed): sums within 10 have 131 facts; at the average share
(~3 tasks a day) each returns about every **6 weeks**, at the favourite share about every **11 days** — a
good spacing for learning, each time with a new picture.

## 6. Unique tasks per game and level

G = generator (code + parameters), GA = generator over an authored lexicon, A = authored bank. Sizes are
distinct tasks (§5 definition), computed from the parameter ranges in §8 with these inputs: 60 countable item
icons, a lexicon of 250 picture nouns a language (100 of them short), 120 riddle entities × 6 clue lines,
600 language-free relations, 300 encyclopedia facts with a false twin each, 150 hard riddles a language.

| Game | Source | L1 | L2 | L3 | L4 | L5 | All levels |
|---|---|---:|---:|---:|---:|---:|---:|
| count | G | 600 | 1 200 | 6 000 | 2 400 | 10 198 | 20 398 |
| math | G | 1 200 | 7 860 | 924 | 1 674 | 7 476 | 19 134 |
| shop | G | 600 | 3 300 | 6 000 | 1 680 | 6 750 | 18 330 |
| clock | G | 36 | 72 | 144 | 720 | 2 016 | 2 988 |
| calendar | G | 56 | 49 | 92 | 1 064 | 2 190 | 3 451 |
| patterns | G | 156 | 11 556 | > 1 M | 10 080 | 362 880 | > 1 M |
| letters | G / GA | 29 760 | 500 | 1 375 | 320 | 2 500 | 34 455 |
| reading | GA | 100 | 500 | 1 236 | 800 | 2 200 | 4 836 |
| colours | G / GA | 216 | ≥ 100 000 | 432 | ≥ 100 000 | > 1 M | > 1 M |
| memory | G | 5 310 | 513 300 | > 1 M | > 1 M | > 1 M | > 1 M |
| logic | G / GA | ≥ 100 000 | ≥ 100 000 | 78 | 3 090 | 1 040 | 204 208 |
| nature | G / A | 636 | 400 | 380 | 1 230 | 1 200 | 3 846 |
| riddles | G / A | 2 400 | 1 800 | 2 400 | 1 800 | 150 | 8 550 |
| words | GA | 100 | 500 | 110 | 1 600 | 800 | 3 110 |

(Per language for letters, reading, nature L5, riddles L2–L5 and words; the rest are language-free.)

### Months without a verbatim repeat, by band (typical child)

"Fav." = favourite game, 30 % of Academy time (11.6 tasks a day); "avg." = average share (3.2 tasks a day in
band A, 2.8 in B and C); "heavy fav." = favourite of the heavy player (27.9 a day). ✓ = target met.

**Band A (4–5)**

| Game | Levels | Unique | Fav. (mo) | Avg. (mo) | Heavy fav. (mo) | Target |
|---|---|---:|---:|---:|---:|---|
| count | 1–3 | 7 800 | 22 | 80 | 9 | ✓ |
| math | 1–2 | 9 060 | 26 | 92 | 11 | ✓ |
| shop | 1–2 | 3 900 | 11 | 40 | 4.6 | ✓ |
| clock | 1 | 36 | 0.1 | 0.4 | 0 | few facts (12 hours) |
| calendar | 1 | 56 | 0.2 | 0.6 | 0.1 | few facts |
| patterns | 1–3 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| letters | 1–2 | 30 260 | 86 | 309 | 36 | ✓ |
| colours | 1–3 | > 100 000 | ∞ | ∞ | ∞ | ✓ |
| memory | 1–3 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| logic | 1–3 | > 200 000 | ∞ | ∞ | ∞ | ✓ |
| nature | 1–3 | 1 416 | **4.0** | 14 | 1.7 | avg ✓, fav ✗ |
| riddles | 1 | 2 400 | 6.8 | 25 | 2.8 | ✓ |

**Band B (6)**

| Game | Levels | Unique | Fav. | Avg. | Heavy fav. | Target |
|---|---|---:|---:|---:|---:|---|
| count | 2–4 | 9 600 | 27 | 114 | 11 | ✓ |
| math | 2–3 | 8 784 | 25 | 105 | 10 | ✓ |
| shop | 2–3 | 9 300 | 26 | 111 | 11 | ✓ |
| clock | 1–3 | 252 | 0.7 | 3.0 | 0.3 | few facts (84 times) |
| calendar | 1–3 | 197 | 0.6 | 2.3 | 0.2 | few facts |
| patterns | 2–4 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| letters | 2–4 | 2 195 | 6.2 | 26 | 2.6 | ✓ |
| reading | 1–3 | 1 836 | **5.2** | 22 | 2.2 | avg ✓, fav ✗ |
| colours | 2–4 | > 200 000 | ∞ | ∞ | ∞ | ✓ |
| memory | 2–4 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| logic | 2–4 | > 100 000 | ∞ | ∞ | ∞ | ✓ |
| nature | 1–4 | 2 646 | 7.5 | 32 | 3.1 | ✓ |
| riddles | 1–3 | 6 600 | 19 | 79 | 7.8 | ✓ |
| words | 1–3 | 710 | 2.0 | 8.4 | 0.8 | vocabulary (repeats wanted) |

**Band C (7–8)**

| Game | Levels | Unique | Fav. | Avg. | Heavy fav. | Target |
|---|---|---:|---:|---:|---:|---|
| count | 4–5 | 12 598 | 36 | 150 | 15 | ✓ |
| math | 3–5 | 10 074 | 29 | 120 | 12 | ✓ |
| shop | 3–5 | 14 430 | 41 | 172 | 17 | ✓ |
| clock | 2–5 | 2 952 | 8.4 | 35 | 3.5 | ✓ |
| calendar | 2–5 | 3 395 | 9.6 | 40 | 4.0 | ✓ |
| patterns | 3–5 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| letters | 3–5 | 4 195 | 12 | 50 | 5.0 | ✓ |
| reading | 2–5 | 4 736 | 13 | 56 | 5.6 | ✓ |
| colours | 3–5 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| memory | 3–5 | > 1 M | ∞ | ∞ | ∞ | ✓ |
| logic | 3–5 | 4 208 | 12 | 50 | 5.0 | ✓ |
| nature | 2–5 | 3 210 | 9.1 | 38 | 3.8 | ✓ |
| riddles | 2–5 | 6 150 | 17 | 73 | 7.3 | ✓ |
| words | 1–4 | 2 310 | 6.5 | 28 | 2.7 | ✓ |

**Where it falls short and what to do:**
- **Clock 1–3, calendar 1–3** (36–252 tasks): the facts themselves are few. Fine by design: the surface varies
  (11 world clock faces, 3 answer formats, new wrong answers), the review queue drives mastery and the child
  moves up within days. No extra content can fix this; none is needed.
- **Words** (band B): vocabulary needs many repeats; the parent can switch the game off.
- **Nature, band A (4.0 months as favourite)** and **reading, band B (5.2)**: bound by how many pictured things
  the game has. Both grow with the item list (`docs/content/items.md` is growing: more walk finds, farm, crafted
  and animal products): every +50 picture nouns adds ~+400 nature tasks and ~+350 reading tasks a band, so a
  lexicon of **~350** (instead of 250) meets the 6-month bar for both. No extra art is needed for nouns that
  already have a bag icon or an encyclopedia card.
- **Heavy player**: the favourite game repeats after 1.7–17 months; at the average share nothing repeats within
  14 months except the few-facts skills.

## 7. Totals a child will see vs what exists

| Band | Unique tasks (games capped at 1 M) | Typical child, 1 year | Heavy child, 1 year |
|---|---:|---:|---:|
| A 4–5 | ~2.36 M | 14 100 (0.6 %) | 33 900 (1.4 %) |
| B 6 | ~2.35 M | 14 100 | 33 900 |
| C 7–8 | ~3.07 M | 14 100 | 33 900 |

The bottleneck is never the total, only the few lexicon-bound games above.

## 8. Generation strategy

### 8.1 Generators (code; no stored tasks)

| Game | Parameters (per level) | Wrong answers |
|---|---|---|
| count | n in the level's range; icon of a thing from the bag; layout (row, grid, scatter); task form (how many? / tap n) | n ± 1, n ± 2 |
| math | a, b in range (sum ≤ cap, no negatives); form (a + b = ?, a − b = ?, a + ? = c); pictures up to L2 | result ± 1, ± 10 (L4–L5), the other operation |
| shop | prices 1–15 drawn per item (the Academy's own price tags, not TARG prices); wallet; form | ± 1, the sum instead of the change |
| clock | time (step 60/30/15/5 min); form (dial → digital, digital → dial, set the hands); skin (world colours) | mirrored hands, hour off by one, minute hand read as hours |
| calendar | weekday, month, offset (± 1–3, + 7, + 14), month page (first weekday, length) | off by one day / month |
| patterns | tokens (6 shapes × 8 colours + item icons), rule (AB, AAB, ABB, ABC, two attributes, 3×3 square), gap position | tokens of the same pattern |
| letters | letter (PL 32, EN 26), case pairing; lexicon word, position; misspelling by swap / drop / double | similar shapes (b d p, ł l, ó o, ż z) |
| colours | 16 colours of the game's wool palette; lexicon colour tag; tints for light → dark; latin-square grids | neighbouring hues |
| memory | icon sets, board size, hidden one, order length | — |
| logic | item kinds (from the item list), robot grid 4 × 3 with obstacles, relation pairs for analogies | same-kind items |
| nature | the relation table (who eats / gives / lives / comes from / is used for), its swaps for "false" | same-relation items |
| riddles L1 | 2–3 of 5 picture clues of an entity (world badge, food, product or loot, colour, section) | entities sharing one clue |
| reading, words | lexicon word + templates; number and colour agreement from the lexicon's forms | same first letter, same length |

**No repeats without a list:** every game-level's tasks are numbered 0 … N − 1 (mixed-radix: icon × a × b …).
The child's seed picks a permutation (a 4-round Feistel network over the next power of two, cycle-walking
down to N); the save keeps **one counter per game-level** (70 numbers). Task k = permute(seed, counter).
Nothing repeats until the counter passes N. Cheap in Lua (a few multiplications per task).

### 8.2 Authored banks (hand-written, per language)

| Bank | Entries a language | Used by | Why authored |
|---|---:|---|---|
| Lexicon: picture nouns (word, syllables, PL case forms nom./acc./plural/gen. pl., gender, colour tag, kind, picture id) | 250 → 350 (§6) | letters, reading, words, colours, riddles, nature | Polish morphology and syllables can't be computed reliably |
| Function words (colour forms by gender, numbers 0–20, days, months, seasons, 40 verbs) | 110 | reading, words, calendar | grammar |
| Sentence templates over relations ("{animal} je {food:acc}.") | 40 | reading L4–L5, words L5 | one template serves a whole relation |
| Riddle clue lines (120 entities × 6: "Daję mleko.", "Mieszkam na równinach.") | 720 | riddles L2–L4 (combined 2–4 at a time → 8 550 riddles) | the words |
| Hard riddles (rhyme, word play; answers are game things with pictures) | 150 | riddles L5 | craft |
| False twin of each encyclopedia fact ("Krowa ma cztery żołądki" → "Krowa ma dwa żołądki") | 300 | nature L5, reading L5 | must be plausible and clearly false |
| Hints, praise, instructions (for readers; pre-readers get pictures) | 40 | all | — |
| **Total** | **~1 610** (~1 710 with the 350 lexicon) | | |

Already required elsewhere and reused: **300 encyclopedia facts a language** (§1 of the rules: one true fact
per card), the item names (locale files), the relation table (built from `rules.lua` and the item list at
build time, language-free), 30 life cycles as id chains (seed → sprout → wheat → bread). Writing load: ~1 600
short lines a language, most under 30 characters — a few days of writing per language, reviewed by a native
speaker; EN is written, not translated (GDD 17: no literal syllable translation).

## 9. Storage on the band

| Part | PL | EN | Note |
|---|---:|---:|---|
| Lexicon 250 (350) | 10.3 KB (14.4) | 6.3 KB (8.8) | ~42 / 26 bytes an entry |
| Function words + templates + hints | 5.2 KB | 4.0 KB | |
| Riddle clues 720 | 21.1 KB | 18.3 KB | |
| Hard riddles 150 | 12.5 KB | 11.0 KB | |
| Fact false twins 300 | 17.0 KB | 15.2 KB | |
| **Academy banks** | **~66 KB** | **~55 KB** | **~121 KB both** (~131 KB with the 350 lexicon) |
| Relations, life cycles (language-free) | | | ~3.3 KB |
| Encyclopedia facts (ENCYKL., counted there) | 18 KB | 16 KB | |
| Generators, round engine, task screens (code) | | | ~34 KB stripped (14 games × ~1.1 KB, engine ~4 KB, 7 task screens × ~2 KB, parser ~1 KB) |
| Save additions | | | 70 counters + 14 review queues × 8 + seed ≈ 0.6 KB |

**Format (proposal):** one data module per language and bank group,
`app/lua/app/academy/<bank>_<lang>.lua`, each `return [[...]]` — one record a line, fields split by `|`
(`krowa|kro-wa|krowę|krowy|krów|f|cow_brown|animal|brown`). Parsed lazily with `string.gmatch` when the child
opens a game that needs it, kept while the Academy is open, dropped on exit. Text, not Lua tables: ~40 %
smaller in the package and almost no load cost until used. Only the selected language's banks are read
(WORDS also reads the other lexicon).

**Budget consequence:** the stripped code is already **143 KB of the 150 KB code allowance** (ADR 0007), so
neither the ~34 KB of Academy code nor the ~121 KB of banks fit in it. The banks are data: give them their
own **data allowance (~140 KB)** in ADR 0007's table. Whether a packaged non-entry file can be opened with
`io.open` on the band is **unverified** (only `/data` saves are verified); until a probe confirms it, the
banks ride inside the bundle as lazily-called modules (the simulator has no `io` either).

## 10. Owner decisions

**2026-12-18 (owner), over the tables above:**
- **SKLEPIK → MONETY / COINS:** play coins 1, 2, 5 (no currency name, no emeralds), so it never mixes with TARG,
  where emeralds really pay.
- **RACHUNKI** also takes measuring: the balance scale ("which weight balances it?" = an equation), longer /
  heavier / holds more. **A 6th level** for ages 9–10: times tables, division, fractions (half, quarter of a
  pizza), reading a simple bar chart.
- **New games:** KSZTAŁTY / SHAPES (shape names, symmetry: finish the mosaic as in a mirror, turns, above /
  under / left / right; tap-based, a 4×4 grid fits the screen) and UCZUCIA / FEELINGS (faces and what to do).
- **LITERY** also takes rhymes and syllables (how many syllables, which word rhymes).
- **Age bands:** WIEK 4–5 · 6 · 7–8 · 9–10 in USTAWIENIA → TREŚCI (band D 9–10 opens level 6).
- No separate health and safety game.
- **Generated first:** every game whose tasks code can make uses generators (§8.1), not stored banks: the
  .face must stay light. Art comes as small reusable pieces the generators compose.
- **SŁÓWKA = learning English, Polish version only.** The English version has no foreign-language game for now
  (maybe paid language packs later). The game ships in PL and EN first,
  more languages later, probably one package per language (each language's banks ~140 KB).
- **Picture lexicon: 500 everyday pictures** besides the game's item icons (owner 2026-12-18: 60 would repeat too
  soon), in 14 categories; stored at 22 × 22 art px and zoomed ×2 on the band (zoom verified crisp,
  band10-platform), ≤ 16 colours: ~0.4 KB each, ~200 KB for all; the lexicon text grows to ~500 entries a language.
- **TREŚCI → AKADEMIA: WYBÓR GIER:** the parent switches single Academy games off (16 games, a list of switches).
- Previews v3 accepted (art/reference/boards/academy, GPT 2026-12-18); the production package is ordered with
  art/prompts/gpt_games_package.md.
- Skill games: WAGONIK with generated tracks (random segments, harder the further you ride; mobs of the worlds
  already unlocked stand on the rails: jump them or hit them with the sword), RÓWNOWAGA,
  KOMPAS (needs the band's magnetometer: unverified); one shared end screen. ŁOWISKO stays a menu section
  like KOPALNIA and DRWAL, never a game.

1. **Age setting** WIEK 4–5 / 6 / 7–8 in TREŚCI, and the band table (§4).
2. **5 levels a game** instead of GDD 17's three (§3); +20 XP for each first finish (§5 of the rules) then
   comes to 70 × 20 = 1 400 XP over the whole Academy.
3. **No-repeat target** 12 months (average share) / 6 months (favourite) (§5), and the round composition
   with a review queue.
4. **Lexicon 350 picture nouns** a language (meets the target for nature and reading) vs 250.
5. **Size:** a separate ~140 KB data allowance for the banks, and room for ~34 KB more code (the code
   allowance is nearly full); a band probe for reading packaged files with `io.open`.
6. **Second-language WORDS** game on by default from band B, or off until the parent turns it on.
- **Production package v6 accepted (owner 2026-12-18)** (`tmp/TimeCraft_Akademia_Production_v6`, 797 PNG, 285 KB):
  UCZUCIA's eighth face is **disgust (wstręt)** instead of pride. **Age bands** (WIEK DZIECKA) open the starting
  levels: 4–5 → levels 1–2 without reading, 6 → 1–3, 7–8 → 1–5, 9–10 → all. **Each further level opens when the one
  before is passed** (3 good rounds); a padlock's window names that level (owner 2026-12-18, correcting an "all
  open" build). Passed levels show a green tick and can be played again; the next one has a gold frame.
- **Lexicon pictures from the owner's sheets (owner 2026-12-18)**: the 14 transparent category sheets in
  `art/source/academy/lexicon/owner/` replace the v6 22 px pictures: each cut whole (blobs to their grid cell),
  nearest-neighbour to 44 x 44 (no grid recovery: the sheets are drawn smooth), 64 colours a strip at build.
- **Items, animals and armour package** ordered from GPT the same day (`art/prompts/gpt_items_package.md`):
  until it arrives the Academy shows lexicon pictures where it needs game things.

## 11. Final art order (owner 2026-12-18)

The v6 boards stay the design. They were composed from GPT's concept drawings at non-integer scales; the delivered
sprites (lexicon 22 px, shapes, clues, mobs) are simplified and look worse in the game. The final order
(`art/prompts/gpt_academy_final.md`): every picture once at 24 x 24 art px with the boards' concept-art detail,
shown x4 (96 px) as the board's big picture and x2 in answers; integer zoom only; proof = every board recomposed
from the delivered files beside the accepted one. The code moves to 24 px pictures and the x4 big picture on import.
