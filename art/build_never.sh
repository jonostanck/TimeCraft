#!/usr/bin/env bash
# Fiery cave watchface art (world 'never'): the far cave with the lava fall, the middle (the crimson
# fungus tree with its vines, rock steps, the second row of stalactites) and the front (stalactites
# above, the ground with mushrooms, red grass and lava veins in its cut). Drawn by Vercel AI Gateway
# (openai/gpt-image-2.6-sunburst at twice the size; each prompt next to its source in
# art/source/never/*.prompt.txt): each layer from art/reference/never-preview.png's day frame, put
# where the centred view shows that layer, the layer's own things kept and its sides drawn on, so
# the centred view is the reference's.
# The lava glows: its bright orange-yellow pixels, taken out of each picture (a bit brighter), lie on
# it and pulse, with no night look (they stay bright when the rest darkens); the fall's lava flows
# (4 frames: its stream moved down). Night: each picture darker, as rich in colour.
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/never O=art/new
# at the screen's size; the middle and far ones only down to the front's solid ground (row 362 + 10)
magick "$C/front.png" -filter Box -resize 50% -channel A -fx 'a < 0.5 ? 0 : 1' +channel PNG32:"$O/never_front.png"
# the stalactite tip by the screen's round top-left corner, its bright core darker (it looked like a stray pixel)
magick "$O/never_front.png" \( +clone -crop 10x20+242+28 +repage -modulate 55 \) -geometry +242+28 -composite PNG32:"$O/never_front.png"
# the middle's stalactites hang from the ceiling rock the model drew above them (mid_top.png): in each column down to
# where its stalactite row starts (the row's outline, rows above 280, stretched to the top)
magick "$C/mid.png" -alpha extract -threshold 50% -crop 960x280+0+0 +repage -background black -extent 960x1040 \
  -morphology Dilate Rectangle:1x300+0+299 tmp/never_top_mask.png
magick \( "$C/mid_top.png" tmp/never_top_mask.png -compose CopyOpacity -composite \) "$C/mid.png" -compose Over -composite \
  -filter Box -resize 50% -channel A -fx 'a < 0.5 ? 0 : 1' +channel -crop x372+0+0 +repage PNG32:"$O/never_mid.png"
rm tmp/never_top_mask.png
# the far cave without its stalactites (they doubled the middle's): its upper part from far_top.png (the model's
# plain wall), down to row 290, blending into the picture by row 350 (of 1040)
magick "$C/far.png" "$C/far_top.png" \( -size 672x290 xc:white -size 672x60 gradient:white-black -size 672x690 xc:black -append \) \
  -compose Over -composite -filter Box -resize 50% -crop x372+0+0 +repage PNG32:"$O/never_far.png"
for n in front mid far; do
  # the glow: the lava's and the mushrooms' orange-yellow pixels (red high, green over 80, blue low), brighter
  # than drawn (over them it only lightens)
  magick "$O/never_$n.png" \( +clone -fx 'a > 0.5 && r > 0.7 && g > 0.32 && r - b > 0.4 ? 1 : 0' \) \
    -compose CopyOpacity -composite -modulate 118,125 PNG32:"$O/never_${n}_glow.png"
  magick "$O/never_$n.png" -modulate 62,104 PNG32:"$O/never_${n}_n.png" # night: darker, as rich in colour
done
# the lava fall (its stream, x 235-257, rows 150-260 of the far picture), flowing: 4 frames; between its lip
# (14 rows) and its splash (14 rows) a seamless loop of its lava (rows 30-53 and the same flipped: 48 rows)
# moves 12 rows down a frame, in the stream's own outline
magick "$O/never_far_glow.png" -crop 22x110+235+150 +repage PNG32:tmp/never_fall.png
magick tmp/never_fall.png -crop 22x24+0+30 +repage \( +clone -flip \) -append \( +clone \) \( +clone \) -append PNG32:tmp/never_loop.png
for k in 0 1 2 3; do
  magick tmp/never_fall.png \( tmp/never_loop.png -crop 22x82+0+$((48 - 12 * k)) +repage \) -geometry +0+14 -compose Copy -composite \
    \( tmp/never_fall.png -alpha extract \) -compose CopyOpacity -composite PNG32:tmp/never_fall_$k.png
done
magick tmp/never_fall_{0,1,2,3}.png +append PNG32:"$O/lava_fall.png"
rm tmp/never_fall*.png tmp/never_loop.png
# the far lava bubbling (tools/lava_bubbles.py: its box's place goes to the layout)
python3 -I tools/lava_bubbles.py "$O/never_far_glow.png" "$O/lava_bubble.png" 30 233-260 2 # its box: the layout's place
# the lava lighting the rock round it: a soft light orange halo outside the lava (one colour, its alpha in 8
# steps: a few KB): the ground's veins (rows 340-519 of the front), fainter round the far lava
halo() { # <glow> <crop> <strength> <out>
  magick "$1" -crop $2 +repage -alpha extract -threshold 50% \( +clone -blur 0x6 -level 0,45% \) +swap -compose MinusSrc -composite \
    -evaluate multiply $3 \( +clone -fill '#ffb048' -colorize 100 \) +swap -compose CopyOpacity -composite -channel A -posterize 8 +channel PNG32:"$4"
}
halo "$O/never_front_glow.png" 656x180+0+340 0.55 "$O/never_halo.png"
halo "$O/never_far_glow.png" 336x372+0+0 0.35 "$O/never_far_halo.png"
for n in front mid far; do for v in never_$n never_${n}_n never_${n}_glow; do
  target/release/tc quant "$O/$v.png" "$O/$v.png" --quality 70-88 >/dev/null
done; done
for n in lava_fall lava_bubble; do target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null; done
# the glows, the halos and the bubbles cut to what they show (assets.lua: the columns and rows cut off the
# left and top): the band redraws a changing picture's whole box, transparent or not
cut() { magick "$O/$1.png" -crop "$2" +repage PNG32:"$O/$1.png"; } # <name> <WxH+left+top>
cut never_far_glow 203x158+89+149; cut never_far_halo 161x157+119+143; cut never_mid_glow 262x59+38+151
# the front's glow in three bands (the stalactite tips, the mushrooms, the veins): not the empty rows between
for b in "a 0 21 134" "b 0 320 372" "c 0 425 498"; do set -- $b
  g=$(magick "$O/never_front_glow.png" -crop 656x$(($4 - $3))+0+$3 +repage -alpha extract -threshold 0 -format '%@' info:) # WxH+x+y
  magick "$O/never_front_glow.png" -crop 656x$(($4 - $3))+0+$3 +repage -crop "$g" +repage PNG32:"$O/never_front_glow_$1.png"
  echo "never_front_glow_$1 $g (+$3 rows: assets.lua)"
done
rm "$O/never_front_glow.png"
cut never_halo 641x161+1+0; cut lava_bubble 808x71+0+80
