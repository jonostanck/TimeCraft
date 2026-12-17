# Rules every screen brief for the image model repeats

Paste this block at the top of every prompt (ŚWIATY, PANEL RODZICA, PRZERWA, …).

- **Our real screen: 212 × 520 px, portrait, width : height ≈ 0.41.** The reference boards
  (`art/reference/boards/section-screens*.png`, `break-screen.png`, `parent-panel.png`) show a **wider
  watch (≈ 0.6)**: take only their style from them, **never their proportions**. Draw every board at
  212 × 520 (or 424 × 1040 at 2×, then exactly 2× — nothing between grid lines).
- **One art pixel = 2 × 2 screen px**, the main menu's pixel size (`art/source/menu/menu_pl_1.png`):
  the same palette, tile frame, rims, pager (30 × 30) and BACK button (120 × 46). Reuse them, do not
  redraw them.
- **The screen is a pill.** The full 212 px width only between y 100 and 420; above and below, the ends
  are half-ellipses 100 px high (x radius 106). First visible x: y 10 → ~60, y 20 → ~42, y 40 → ~22,
  y 60 → ~12, y 80 → ~4 (the same mirrored at the bottom: y 500 → ~42, y 480 → ~22). Nothing but the
  background may reach into the cut corners. The build checks it (`tools/screen_shape.py`).
- **Section header** (as every section screen of the game now): the section's **coloured icon centred
  in the top narrowing** (48 × 44 at x 82, y 10), **the title under it** (centre y 68, Jersey 20,
  white, dark shadow), a 2-px line #77698D at y 90 from x 14 to 198. Background #1D1828.
- **Bottom:** WRÓĆ / BACK button 120 × 46 at x 46, y 440 (the menu's).
- **Text is drawn by the game** (Polish and English, Jersey 10 / 20): deliver boards with sample text so
  the layout can be judged, but **all parts without text** (frames, icons, pictures as separate
  transparent PNGs).
- **Locked things** (tiles, worlds, outfits, house parts): dimmed, a padlock over the icon, **their own name
  kept**, **the level they open at as a number in the top right corner**; a tap opens a small window
  (icon, name, "ODBLOKUJESZ NA POZIOMIE n", "TWÓJ POZIOM: m") over the dimmed screen, a tap anywhere
  closes it. The window's frame and the dimming come with the next art package.
- Pixel art for children 4–8, Minecraft-inspired but original; no Minecraft names, logos or textures.
- Deliver: the board (PL), every part as its own PNG at native size with transparency, and a manifest
  (name, size, position on the board).
