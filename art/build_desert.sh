#!/usr/bin/env bash
# Desert watchface art (world 'desert'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst,
# prompts next to each source in art/source/desert/*.prompt.txt; reference
# art/reference/desert-preview.png; each guide was the reference's own crop in the canvas, the
# sides left for the model to fill): the sand behind (the stepped dune and the terraces behind the
# figures), the cacti (cut above their dry bushes: those stand on the ground) behind a row of sandstone blocks and the ground (its wide
# flat sand with the bushes, the bricks),
# each area-averaged to its width (no stretching) and cut to its height. Night (owner: a navy-black
# veil is enough here): each picture's shape in #384272 at 50 % (sand turns moonlit grey-beige as in the reference) (<name>_n), laid over it at night.
# Animations, frames as drawn, paled to show on the sand, at night in the veil's colour: a tongue of
# blown sand (4 frames, growing as it travels) and the gust's whirl (its frames 5-8) where it stops.
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/desert O=art/new
T=tmp/desert_art; rm -rf "$T"; mkdir -p "$T"
for l in 'far 464 213' 'ground 652 222'; do
  set -- $l
  magick "$C/$1.png" -filter Box -resize $2x -crop $2x$3+0+0 +repage PNG32:"$T/$1.png"
done
# the cacti grow from behind a row of sandstone blocks, their own layer between the sand and the
# ground: mid_wide.png, the model's continuation to both sides of the cacti (mid.png, cut above its
# bushes) set behind the sand's terrace blocks (its guide, x3, in the middle)
magick "$C/mid_wide.png" -filter Box -resize 464x -crop 464x186+0+0 +repage PNG32:"$O/desert_mid.png"
cp "$T/far.png" "$O/desert_far.png"
# the two dry bushes by the figures stand in front of them: cut out of the ground (their place cleared
# above the sand, its sand top patched from 60 px to the right) into 'bush', 2 frames of 38x48 (down to the sand)
g="$T/ground.png" i=0
for b in '200 38' '416 36'; do
  set -- $b
  magick "$g" -crop $2x48+$1+30 +repage -background none -gravity south -extent 38x48 PNG32:"$T/bush$i.png"
  magick "$g" -crop $2x7+$(($1 + 60))+78 +repage PNG32:"$T/patch.png"
  magick -size $2x48 xc:none PNG32:"$T/clear.png"
  magick "$g" "$T/clear.png" -geometry +$1+30 -compose Copy -composite PNG32:"$g"
  magick "$g" "$T/patch.png" -geometry +$1+78 -compose Copy -composite PNG32:"$g"
  i=$((i + 1))
done
magick "$T/bush0.png" "$T/bush1.png" +append PNG32:"$O/bush.png"
cp "$g" "$O/desert_ground.png"
for n in far mid ground; do # the night: the navy veil in the picture's shape
  magick "$O/desert_$n.png" -fill '#384272' -colorize 100 -channel A -evaluate multiply 0.5 +channel PNG32:"$O/desert_${n}_n.png"
done
python3 -I tools/sheet_frames.py "$C/wind.png" "$O/gust.png" 8 box:0.22 1 >/dev/null
magick "$O/gust.png" -crop 144x60+144+0 +repage PNG32:"$O/gust.png" # its whirl: frames 5-8
python3 -I tools/sheet_frames.py "$C/tongue.png" "$O/tongue.png" 4 box:0.22 1 >/dev/null
for n in gust tongue bush; do # the wind pale, to show on the sand; at night the veil in their shape
  [ $n = bush ] || magick "$O/$n.png" -modulate 125,40 PNG32:"$O/$n.png"
  magick "$O/$n.png" -fill '#384272' -colorize 100 -channel A -evaluate multiply 0.5 +channel PNG32:"$O/${n}_n.png"
done
# desert_far: only the columns pan and tilt can show (36-360; assets.lua keeps the 36 cut off the left)
for n in desert_far desert_far_n; do magick "$O/$n.png" -crop 324x+36+0 +repage PNG32:"$O/$n.png"; done
for n in desert_far desert_far_n desert_mid desert_mid_n desert_ground desert_ground_n gust gust_n tongue tongue_n bush bush_n; do
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
