# Native-resolution art from AI sheets (v0.3)

Problem: v0.2 upscaled sliced texel art x2/x3. On a 212 px screen that looked crude next to the
approved mockup, and fixed-texel slicing clipped the digits.

Fix:
- Generate many sprites per sheet on magenta, with the approved mockup as the style reference, so they match each other.
- Cut them with `tools/cutsheet.py`: blob detection with dilation, reading order, one common box-downscale per sheet (relative sizes stay as drawn), alpha threshold and magenta-fringe cleanup.
- Never upscale world art. Only soft glows may be doubled.
- Images are reduced to at most 255 colours before encoding, because I8 is the format verified on the band.
- Text uses a real bold font rasterized without antialiasing (`tools/ttf2font.py`, DejaVu Sans Bold 17/26 pt). Strokes are 3 px, so the band's smearing does not hurt it.

Checks:
- Compare the masked render side by side with the mockup before sending (`tmp/cmp_v03.png` recipe in the session log).
- Digits sit in fixed 50x64 cells, bottom-centred; never trim them to a texel grid.

## Fonts (v0.3.1)
- Use a real pixel TTF (owner's picks from Google Fonts, OFL; licence in `art/font/ttf/`).
- Rasterize it with `tools/ttf2atlas.py`, which keeps the font's advance widths and side bearings. Spacing comes from the designer, not from a fixed 1 px gap.
- Pick sizes on or near the font's pixel grid. Jersey 20 has 34 px/em: 34 pt gives 20 px caps (GRAJ), and 25.5 pt (0.75 of the grid) gives clean 15 px caps for labels.
- 23.8 pt made "8" look like "B" and "6" like "b". Zoom into digits before choosing a size.
- Centre text by cap metrics (`font.cap`) inside the free area of its button or badge, not by the line box.

## Font stroke width on the band (v0.3.3)
- Pixel fonts at their native grid (Jersey 10 at 18.67 pt, 1-px strokes) broke up on the band in v0.3.2. This is the known platform fact "1-px detail smears". Every label font needs strokes of at least 2 px: render Jersey 10 at 2x its grid (37.33 pt, caps 20 px).
- Before choosing a font size, check the stroke width in the atlas (`pixdump`), not only the desktop render. The simulator does not show the smearing.
- The larger text does not fit fixed frames, so widen frames with `hstretch` in `app/build.sh` (the middle columns stretch, the ends stay). Show optional icons, such as the plaque calendar, only when they fit.

## Glyph bitmaps (v0.3.4)
- Labels use `tools/ttf2sprites.py`. Each glyph is rasterized at the font's own grid, so the shape is exactly the font's, then scaled by an integer factor with nearest neighbour. Do not rasterize at a non-grid size such as 37.33 pt: strokes come out uneven (1/3 px).
- The owner wants letters identical to the font, only as bitmaps. No restyling (outline or shading).
