# PRZERWA / BREAK screen — brief for the image model

First paste `docs/design/common-screen-rules.md`. The owner's chosen look:
`art/reference/boards/break-screen.png` (**style only: that watch is wider; ours is 212 × 520**).
Rules: the play-time gate (GDD 05; default 5 min of play, then a 55-min break). The handoff forbids a
ticking countdown: the screen shows **when** play is possible again and the whole minutes left, no
seconds.

## When it shows
The child taps PLAY during the break (or the play time has just ended, after the summary). It stays
until WRÓĆ; the game opens again by itself once the break is over.

## Board (212 × 520), top to bottom
1. **Header:** an **hourglass icon** (48 × 44, the menu's icon style, gold frame and sand) centred in
   the top narrowing (x 82, y 10); title **"PRZERWA"** / "BREAK" under it (centre y 68); the line at y 90.
2. **Scene picture: 212 × 190 px at y 96** (full width — inside the full-width band y 100–420 except its
   top 4 px, which stay sky). As the reference: a meadow under a big tree, mountains and clouds, **the
   hero sitting asleep against the tree, the pet dog asleep beside him, "z z z"**. Day colours of our
   forest/plains worlds (attach `tmp/app_build_classic/render_day.png` for the hero, the dog and the
   grass): the same hero and dog designs and sizes (the hero ~44 px tall sitting, the dog ~30 px), the
   grass edge at the bottom of the picture fading to the background (#1D1828) over its last ~12 px.
   One picture, no text in it. Optionally a second frame where the "z z z" moves up (2-frame loop).
3. **"WRÓĆ O" / "BACK AT"** label, centre y 312 (Jersey 10, light).
4. **Time box: 160 × 52 px at x 26, y 326** — the reference's rounded box (the menu's tile frame and rim,
   2-px rounded corners as the BACK button), a **small hourglass (24 × 28)** at its left, the return
   time **"13:45"** drawn by the game (Jersey 20, white) right of it.
5. **"JESZCZE 29 MIN" / "29 MIN LEFT"**, centre y 396; under it, centre y 416, one friendly line
   **"ODPOCZNIJ, POBAW SIĘ NA DWORZE!"** / "REST, PLAY OUTSIDE!" (Jersey 10, muted).
6. **WRÓĆ / BACK** at y 440.

## Deliver (no text in any of them)
- `break_scene.png` 212 × 190 (and `break_scene_2.png` if animated);
- `icon_break.png` 48 × 44 (hourglass, header);
- `break_box.png` 160 × 52 (empty time box);
- `hourglass_small.png` 24 × 28;
- the board in PL and EN.
Keep the scene simple and flat-coloured: it is the biggest picture (the whole face must stay ≤ 3.5 MB).
