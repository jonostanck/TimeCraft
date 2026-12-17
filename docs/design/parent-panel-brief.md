# PANEL RODZICA / PARENT PANEL — brief for the image model

First paste `docs/design/common-screen-rules.md`. Reference: `art/reference/boards/parent-panel.png`
(**style only: that watch is wider; ours is 212 × 520**). Rules: `docs/GAME_RULES.md` §3 (USTAW.), GDD 05.
It is for the **parent**: calm, clear, the menu's look but with less play (no glow, no sparkles).
Menu tile: **USTAW.** / SETTINGS (gear icon `icons/18_settings.png`).

## Screens (each a board 212 × 520 in PL)

### 1. PIN (before the panel)
- Header: a **padlock icon** (48 × 44) in the top narrowing, title "PIN" under it, the line at y 90.
- "WPISZ PIN RODZICA" / "ENTER PARENT PIN" centre y 112.
- **4 PIN dots** (14 × 14 each, 12 px apart, centred) at y 132: empty ring / filled.
- **Keypad 3 × 4** at y 160–420 (inside the full-width band): keys **56 × 56**, 8 px apart (x 16, 80,
  144; y 160, 224, 288, 352): 1–9, then [⌫] [0] [✓]. Key = the menu's tile frame at that size; pressed key
  green as the menu's pressed tile. Digits drawn by the game; ⌫ and ✓ are glyphs (20 × 20).
- WRÓĆ at y 440. First start: the same screen asks for a new PIN twice ("USTAW PIN" / "POWTÓRZ PIN").

### 2. Panel (list)
- Header: the **gear icon** (the menu's) in the narrowing, title "RODZIC" / "PARENT".
- **4 rows 188 × 64** at x 12, y 102 / 174 / 246 / 318 (8 px apart), as the reference: a **32 × 32
  icon** left, **name** (Jersey 10, white) and a **second line** (smaller, muted) right of it, a **›** at
  the right end (8 × 14):
  - CZAS GRY / PLAY TIME — "5 MIN GRY, 55 MIN PRZERWY" (hourglass-and-clock icon);
  - TREŚCI / CONTENT — "ŚWIATY I AKADEMIA" (shield icon);
  - POSTĘPY / PROGRESS — "AKTYWNOŚĆ I NAUKA" (bar chart icon);
  - KONTO / ACCOUNT — "IMIĘ, MIASTO, DANE" (padlock-person icon).
- WRÓĆ at y 440.

### 3. CZAS GRY / PLAY TIME
Rows 188 × 56 (x 12, from y 102, 8 px apart), each: name left, value right with **[−] [+] buttons
(30 × 30, the pager's frame)**:
- GRA / PLAY: 5 MIN (1–30);
- PRZERWA / BREAK: 55 MIN (5–240);
- LIMIT DZIENNY / DAILY LIMIT: BRAK / 30 MIN …;
- CISZA NOCNA / QUIET HOURS: 20:00–7:00 (an on/off **switch 40 × 22**);
- BLOKADA / LOCK: an on/off switch (locks play now).
WRÓĆ at y 440.

### 4. KONTO / ACCOUNT — MIASTO / CITY
- A **list of cities, 5 rows 188 × 48** a page (name only, the chosen one with the gold rim and a ✓),
  the menu's pager at y 384 ("3 / 16"); WRÓĆ at y 440.
- The KONTO screen itself: rows IMIĘ / NAME, MIASTO / CITY (shows "WARSZAWA ›"), ZACZNIJ OD NOWA /
  START OVER (red text, asks twice).

### TREŚCI and POSTĘPY
Same row style (TREŚCI: switches per world and the Academy; POSTĘPY: a week of play minutes as 7
small bars 16 × up-to-60, and "LEKCJE: 12" lines). Boards only; the game reuses the row and switch parts.

## Deliver (no text in any of them)
- icons 48 × 44: `icon_pin` (padlock); 32 × 32: `p_time`, `p_content`, `p_progress`, `p_account`;
- `f_row_64` 188 × 64, `f_row_56` 188 × 56, `f_row_48` 188 × 48 (and their gold-rim "chosen" versions
  for 48), `f_key` 56 × 56 + `f_key_on`, `pin_dot`/`pin_dot_on` 14 × 14, `switch_off`/`switch_on`
  40 × 22, `g_minus`/`g_plus` 14 × 14, `g_more` (›) 8 × 14, `g_del` (⌫) and `g_ok` (✓) 20 × 20;
- the 4 + 2 boards in PL (EN for the panel list).
Frames should be built like the menu's (ends + a repeatable middle column) so one frame serves several widths.
