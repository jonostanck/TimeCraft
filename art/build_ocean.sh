#!/usr/bin/env bash
# Ocean watchface art (world 'ocean'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst,
# prompts next to each source in art/source/ocean/*.prompt.txt; reference
# art/reference/ocean-preview.png; the water's and the front's guides were the reference's own crop
# in the canvas, the sides left for the model to fill): the island far out, the open sea, the front (the beach with its sand
# blocks and seaweed, the surf, the sea below with its floor, corals and golden block), each
# area-averaged to its width (no stretching) and cut to its height. The island's and the
# front's night: a navy veil in their shape (#384272 at 50 %). (The sky's reflection: art/build_plains.sh.)
# Animations, frames as drawn: the seaweed sways in the current (4), the fish swims (4), a crest flashes (6), the bubble
# wobbles (4), the surf (the front's own foam band, cut along its crests) rocks with the waves; a copy of the open
# sea, a little to the side, fades in and out over it (its waves drift); at night under the veil in their shape.
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/ocean O=art/new T=tmp/ocean_art
rm -rf "$T"; mkdir -p "$T"
magick "$C/island.png" -trim +repage -filter Box -resize 60x PNG32:"$O/ocean_island.png"
# the sea: its bright horizon line (3 rows) toned down to a hair above the water's blue
magick "$C/water.png" -filter Box -resize 464x -crop 464x130+0+0 +repage \
  -fill '#1468da' -draw 'rectangle 0,0 463,2' PNG32:"$O/ocean_water.png"
magick "$C/front.png" -filter Box -resize 656x PNG32:"$T/front.png"
# the surf: the front's foam band (rows 138-163) cut along its crests (the sand above them, r > b,
# stays in the front), 4 px more on each side (edge pixels) to rock without a gap; in the front its
# place filled with the beach's sand (rows 128-139, repeated) under the sand it had
magick "$T/front.png" -crop 656x26+0+138 +repage -channel A -fx 'r > b + 0.08 ? 0 : a' +channel \
  -set option:distort:viewport 664x26-4+0 -virtual-pixel Edge -distort SRT 0 +repage PNG32:"$O/surf.png"
magick "$T/front.png" -crop 656x12+0+128 +repage \( +clone \) \( +clone \) -append -crop 656x26+0+0 +repage \
  \( "$T/front.png" -crop 656x26+0+138 +repage -channel A -fx 'r > b + 0.08 ? a : 0' +channel \) \
  -composite PNG32:"$T/sandband.png"
magick "$T/front.png" "$T/sandband.png" -geometry +0+138 -composite PNG32:"$O/ocean_front.png"
# the seaweed's sheet has a faint haze and cell borders: alpha cut at 50 %, the borders cleared
magick "$C/weed.png" -channel A -fx 'a < 0.5 ? 0 : 1' +channel \
  \( -size 10x1024 xc:none \) -compose Copy -geometry +379+0 -composite \
  \( -size 10x1024 xc:none \) -geometry +763+0 -composite \
  \( -size 10x1024 xc:none \) -geometry +1147+0 -composite \
  \( -size 6x1024 xc:none \) -geometry +0+0 -composite \
  \( -size 6x1024 xc:none \) -geometry +1530+0 -composite PNG32:"$T/weed.png"
python3 -I tools/sheet_frames.py "$T/weed.png" "$O/seaweed.png" 4 box:0.145 1 >/dev/null
for n in fish bubble; do # their sheets' faint haze cut (alpha 50 %): it would misalign the frames
  magick "$C/$n.png" -channel A -fx 'a < 0.5 ? 0 : 1' +channel PNG32:"$T/$n.png"
done
python3 -I tools/sheet_frames.py "$T/fish.png" "$O/fish.png" 4 box:0.13 1 left >/dev/null # by its head
python3 -I tools/sheet_frames.py "$T/bubble.png" "$O/bubble.png" 4 box:0.12 1 >/dev/null
python3 -I tools/sheet_frames.py "$C/glint.png" "$O/glint.png" 6 20 2 >/dev/null # a crest flashing, at the sea's 2 px grain
magick "$O/ocean_island.png" -fill '#384272' -colorize 100 -channel A -evaluate multiply 0.5 +channel PNG32:"$O/ocean_island_n.png" # its night: the navy veil in its shape
# the front's night: the veil in its shape, darker the deeper under the sea (from its surface, row 150, to the
# bottom: navy #384272 at 50 % to #060824 at 92 %); <top>: the picture's row 0 in the front's rows (the sprites on it, at their place)
deep() { local d="max(0, min(1, (j + $3 - 150) / 186))" # 0 at the surface, 1 at the bottom
  magick "$1" -channel R -fx "(56 - 50 * $d) / 255" -channel G -fx "(66 - 58 * $d) / 255" -channel B -fx "(114 - 78 * $d) / 255" \
    -channel A -fx "(a < 0.5 ? 0 : 1) * (0.5 + 0.42 * $d)" +channel PNG32:"$2"; }
deep "$O/ocean_front.png" "$O/ocean_front_n.png" 0
# the island in the sea: its part above the horizon (34 rows) flipped, half as tall, sea-tinted, nearly opaque (it hides the sky's
# reflection behind it, as the island hides the sky); its night: the sea's veil in its shape
magick "$O/ocean_island.png" -crop 60x34+0+0 +repage -flip -filter Box -resize 100%x50% -fill '#0b3c8c' -colorize 45 \
  -channel A -evaluate multiply 0.85 +channel PNG32:"$O/ocean_island_r.png"
magick "$O/ocean_island_r.png" -fill '#0a1440' -colorize 100 -channel A -evaluate multiply 0.7 +channel PNG32:"$O/ocean_island_r_n.png"
# the open sea's night: a darker veil (one colour, a few hundred bytes)
magick "$O/ocean_water.png" -fill '#0a1440' -colorize 100 -channel A -evaluate multiply 0.7 +channel PNG32:"$O/ocean_water_n.png"
magick "$O/glint.png" -fill '#0a1440' -colorize 100 -channel A -evaluate multiply 0.55 +channel PNG32:"$O/glint_n.png" # moonlit: dimmer
deep "$O/seaweed.png" "$O/seaweed_n.png" 195; deep "$O/fish.png" "$O/fish_n.png" 198 # on the front: its veil
deep "$O/bubble.png" "$O/bubble_n.png" 270; deep "$O/surf.png" "$O/surf_n.png" 138
# ocean_water: only the columns pan and tilt can show (46-418; assets.lua keeps the 46 cut off the left)
for n in ocean_water ocean_water_n; do magick "$O/$n.png" -crop 372x+46+0 +repage PNG32:"$O/$n.png"; done
for n in ocean_island ocean_island_n ocean_island_r ocean_island_r_n ocean_water ocean_water_n ocean_front seaweed fish bubble surf glint glint_n; do # not the deep veils: one colour a row, a smooth
  # gradient in under 256 colours (packed losslessly); quantized it bands
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
