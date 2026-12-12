# The band's screen smears 1-pixel detail

**Symptom (v0.1.2 on the band, 2026-12-11):** the 10-px "bold" font drawn at x1 (date, steps, battery %)
was unreadable. It looked as if its pixels did not fit or went through lossy anti-aliasing. The whole
x1 "HD" art variant also looked too small. The x2 font (GRAJ) and the x2 scene were sharp.

**Cause (likely):** the AMOLED subpixel layout cannot render isolated 1-px strokes cleanly at ~326 ppi.

**Rule:** anything that must be read or seen clearly uses at least 2x2 screen pixels per art texel.
All text uses the pixel5 font at x2. The world art stays at x2 (owner choice: the "classic" variant).
x1 art is acceptable only for soft effects or detail-rich textures where no single pixel carries meaning
(clock digit texture, glows).
