# Main menu — brief for references and icons

For the image model that prepares the reference board and the tile icons. Rules: `docs/GAME_RULES.md` §3.

## Screen

**The band's screen is a pill**: the full 212 px width only between y 100 and 420; above and below, the
corners are cut by half-ellipses 100 px high (x radius 106). Nothing may reach into them: at y 40 the
first visible x is ~22, at y 20 ~42 (the same at the bottom). The menu's brand is therefore 151 px wide at
y 42 (rule y 88, tiles from y 102, pager y 384: as much space above the pager as below), the BACK button 120 × 46 at y 440 ("WRÓĆ" / "BACK"). The build checks every screen
(`tools/screen_shape.py`).

Band screen 212 × 520 px, dark purple-grey UI. **The menu must look like our watchface**
(`art/reference/boards/watchface-pixel-scale.png`, real size): the same pixel art, the same pixel size.
Two tries missed it — the first too crude (tiny 1-bit icons, blocky lettering), the second too smooth
(painted icons, vector buttons and font, no pixels at all). The target sits between them, as the
"MY WORLD" board (`my-world-menu.png`) and our hero and dog:

- **Pixel art at the face's grid: one art pixel = 2 × 2 screen px** — exactly the size of the pixels of
  the hero, the dog and the trees on the watchface. Every edge is stepped in those pixels: no
  anti-aliasing, no smooth curves, no painted gradients.
- **Icons rich within that grid**, as on the MY WORLD board: up to 24 × 22 art pixels (48 × 44 px), the
  object **filling most of that box**, a 1-art-pixel dark outline, 4–6 shades per colour, a bright
  highlight, simple dithering allowed. Bold and readable, like the hero — not thin or sparse.
- **Tiles and buttons rounded in pixels** as on the MY WORLD board: corners stepped in 2-px pixels
  (radius ~8 px), dark panel, lighter 2-px rim, a darker bottom edge.
- **Lettering in the face's pixel font, Jersey 10** (tile names, ~19 px tall; Jersey 20 for the title;
  Google Fonts), white with a dark 1-px shadow, letters **1 px further apart** than the font's default.
  Not a smooth font, not a tiny blocky font.

From top to bottom:

1. **Header** (as now): house icon, the title "MÓJ ŚWIAT" / "MY WORLD", a thin line under it (to y ≈ 92).
   **No world picture** under the header (the board's landscape is removed): the tiles start at once.
2. **Tiles: 2 columns × 3 rows = 6 a page**, each **92 × 80 px**, 4 px between the columns, 8 px between
   the rows (grid y 104–352). Icon above, name below, centred. Rounded dark panel with a light rim, like
   the board. All tiles look the same at rest; **green is the pressed state** (a tile turns green for a
   moment when tapped) — draw one tile in that state.
3. **Pager** (y ≈ 364): `◀  1 / 3  ▶` — two small square buttons with white triangles, the page number
   between them (as the bag already has). An arrow is dimmed on the first / last page.
4. **WRÓĆ / BACK** button at the bottom (120 × 46, y 440).

All tiles are open for now (testing builds). Later a locked tile is the same tile dimmed, with a small
padlock over the icon, **its own name kept** and **the level it opens at as a number in the top right
corner** (owner 2026-12-17); a tap opens a small window with the condition, a tap anywhere closes it.
A small static dot (top-right corner of the tile) marks something good waiting — draw one example.

## Tiles (18, three pages)

**All names in one font, one size** (the game's own font, as every other label). A name fits the
tile (≤ 76 px with the wider spacing: at most ~9 letters); a longer word is shortened with a dot
(ENCYKL., ENCYC., USTAW.), never set smaller. Icon: up to **48 × 44 px**, centred in the upper
~56 px of the tile, in the board's style (above).

| # | PL | EN | Icon (one object) | Opens |
|--:|---|---|---|---|
| **Page 1 — learn and gather** |||||
| 1 | AKADEMIA | ACADEMY | open book with a pencil (or a graduation cap) | learning games |
| 2 | KOPALNIA | MINE | iron pickaxe | mining grid |
| 3 | LAS | WOODS | axe in a log | woodcutting grid |
| 4 | ŁOWISKO | FISHING | fishing rod with a fish | fishing grid |
| 5 | FARMA | FARM | wheat sheaf (or a hoe and a sprout) | farm plots |
| 6 | SPACER | WALK | boot with a small footprint trail | today's walk and trip finds |
| **Page 2 — make and care** |||||
| 7 | WARSZTAT | WORKSHOP | anvil (as the board's CRAFT) | crafting, furnace, repair |
| 8 | PLECAK | BACKPACK | brown backpack | the bag |
| 9 | ZWIERZAKI | PETS | pink paw (as the board) | animals and eggs |
| 10 | DOM | HOME | small house with a red roof (as the board's BUILD) | build the house / its inside |
| 11 | BOHATER | HERO | the hero's head | looks, outfits, armour, weapon |
| 12 | ŚWIATY | WORLDS | small globe made of grass blocks | choose world, mob and house |
| **Page 3 — rewards and knowledge** |||||
| 13 | SKRZYNIA | CHEST | golden treasure chest | daily and level chests |
| 14 | ZADANIA | QUESTS | scroll with a tick | quests |
| 15 | TROFEA | TROPHIES | golden cup (as the board) | trophies |
| 16 | TARG | MARKET | emerald with a small market stall / bag of emeralds | buy and sell |
| 17 | ENCYKL. | ENCYC. | thick brown book (as the board's ENCYC.) | encyclopedia of everything found |
| 18 | USTAW. | SETTINGS | grey cog (as the board) | the parent panel (PIN): play time, content, progress, account |

## What to deliver

- One reference board per page (3 screens 212 × 520) in the style above.
- The 18 icons separately, each on a transparent background, **at the art-pixel size (up to 24 × 22 px,
  one PNG pixel per art pixel)**; we scale them 2× without smoothing. Plus the padlock and the dot.
- No text baked into the icons (the names are drawn by the game in both languages).
