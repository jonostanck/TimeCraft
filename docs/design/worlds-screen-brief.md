# ŚWIATY / WORLDS screen — brief for references and icons

First paste `docs/design/common-screen-rules.md`.

For the image model that prepares the WORLDS screen. It continues the main menu package (v7,
`art/source/menu`): **the same look, the same pixels, the same tiles, pager and BACK button** — reuse them,
do not redraw them. Rules: `docs/GAME_RULES.md` §3 and §5.

References to attach:
- `art/source/menu/menu_pl_1.png` — the approved main menu (the look to keep: colours, pixel size, tile
  frame, pager, BACK).
- `art/reference/boards/section-screens.png`, `section-screens-2.png` — the style of section screens
  (coloured icon + title in one line); **their watch is wider than ours: style only, not proportions**.
- `art/reference/boards/biome-badges.png` — the idea of the world badges (a square block of the world's
  material).

## Screen — our real screen, not the references' proportions

**The band's screen is 212 × 520 px** (width : height ≈ 0.41). The reference boards show a wider watch
(≈ 0.6): use them only for the style, **never for the proportions** — every size and position below is
in our real pixels. One art pixel = 2 × 2 screen px, as the menu.

**The screen is a pill**: the full 212 px width only between y 100 and 420; above and below, the corners
are cut by half-ellipses 100 px high (x radius 106). Nothing may reach into them: at y 40 the first
visible x is ~22, at y 20 ~42 (the same at the bottom). The build checks every screen
(`tools/screen_shape.py`).

From top to bottom (as every section screen of the game, already built this way):

1. **Header (y 0–92)** — instead of the TIME [watch] CRAFT brand (the brand is only on the main menu):
   **the section's coloured menu icon centred at the top, in the screen's narrowing** (48 × 44 at x 82,
   y 10; the menu's ŚWIATY globe `icons/12_worlds.png`), **the title under it** ("ŚWIATY" / "WORLDS",
   centre y 68, Jersey 20, white, dark shadow; drawn by the game — deliver no text); a 2-px line
   (#77698D) at y 90 from x 14 to 198; the menu's background (#1D1828) everywhere. Every section screen
   of the game already looks like this.
2. **World list (y 102–350): 4 rows a page**, each a wide tile **188 × 56 px** at x 12 (the menu tile's
   frame and rim, stretched; 8 px between rows), the 11 worlds in level order on 3 pages (4 + 4 + 3):
   - **badge** at the left (48 × 44 px, as the menu icons), vertically centred;
   - right of it, left-aligned: **the world's name** (Jersey 10, white) and under it a **second line**
     (smaller pixel font, a muted colour): "TU MIESZKASZ" / "YOU LIVE HERE" on the current world, nothing
     on other open ones, nothing on locked ones (a locked world keeps its name);
   - **current world**: the row's rim gold (2 px) — the one the hero lives in now;
   - **locked world**: the row dimmed as the menu's locked tile, the badge dimmed with the menu's padlock
     over it (same as `tile_locked_1x.png`), **its name kept**, and **the level it opens at as a number in
     the row's top right corner** (the game draws the digits; leave the corner free).
   Names may be long (up to ~110 px: "BUJNE JASKINIE"); a longer one ends in a dot, never smaller type.
3. **Pager** at y 384 (the menu's: 30 × 30 buttons), **WRÓĆ / BACK** at y 440 (the menu's, 120 × 46).

## Tap

- An **open** world: the hero moves there (the row turns gold), the watchface shows it after the game.
- A **locked** world: a small **window** over the screen (the rest dimmed), so the child sees what to aim
  for without seeing the world itself:
  - a panel **188 × ~210 px** at x 12, y ~150 (inside the full-width band), centred, the menu tile's frame and rim;
  - the world's **badge** (48 × 44) with the padlock, its **name**;
  - **"ODBLOKUJESZ NA POZIOMIE 13"** / "UNLOCKS AT LEVEL 13" (the level big, Jersey 20);
  - an **XP bar**: how far the child is to that level, with "1 240 / 2 730 XP" under it (Jersey 10);
    the bar 2-px rimmed, green fill (as the hero's XP bar);
  - one short line: "UCZ SIĘ I SPACERUJ!" / "LEARN AND WALK!";
  - **no button: a tap anywhere closes it** (owner 2026-12-17). The same window serves the main menu's
    locked tiles (icon, name, "ODBLOKUJESZ NA POZIOMIE n", "TWÓJ POZIOM: m"): one frame and one dimming
    for both.
  Draw one example of this window (PL and EN).

## The 11 badges (to deliver)

The same criteria as the menu icons: **up to 24 × 22 art pixels (48 × 44 px), one PNG pixel per art
pixel**, dark 1-art-px outline, 4–6 shades a colour, a bright highlight, no text. Each a **square block of
the world's typical material, slightly turned (as on biome-badges.png)** — telling the world apart at a
glance but **not showing the place itself** (no landscape, no mobs).

| # | World (PL / EN) | Level | Badge: the block |
|--:|---|--:|---|
| 1 | RÓWNINY / PLAINS | 1 | grass block (green top, brown soil sides) |
| 2 | LAS / FOREST | 3 | oak leaves block with a few apples |
| 3 | KOPALNIA / MINE | 5 | stone block with iron and coal ore specks |
| 4 | BUJNE JASKINIE / LUSH CAVES | 7 | moss block with a glowing berry |
| 5 | ŚNIEŻNA TAJGA / SNOWY TAIGA | 9 | snow block with ice-blue shading |
| 6 | DŻUNGLA / JUNGLE | 11 | jungle leaves block with a hanging vine |
| 7 | PUSTYNIA / DESERT | 13 | sand block |
| 8 | OCEAN / OCEAN | 15 | water block with a white wave crest |
| 9 | WIŚNIOWY GAJ / CHERRY GROVE | 17 | pink cherry-blossom leaves block |
| 10 | NEVER / NEVER (volcano) | 20 | dark rock block with glowing lava cracks |
| 11 | BEZKRES / ENDLESS (starry islands) | 24 | pale purple stone block with a tiny star |

## What to deliver

- Boards (212 × 520, PL and EN): page 1 with the current world gold and some worlds locked; page 3; the
  locked-world window.
- The 11 badges (`badge_<id>.png`: plains, forest, mine, lush, snow, jungle, desert, ocean, cherry, never,
  endless), the wide row frame (normal, gold, locked) at its art pixels (94 × 28 art px), the window frame
  if it is not the menu tile's.
- No text baked into anything; the names, levels and numbers are drawn by the game in both languages.
