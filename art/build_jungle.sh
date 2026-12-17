#!/usr/bin/env bash
# Jungle watchface art (world 'jungle'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst,
# prompts next to each source in art/source/jungle/*.prompt.txt; reference
# art/reference/jungle-preview.png; the tree's and the ground's guides were the reference's own crop
# in the middle of the canvas, the sides left for the model to fill): the far jungle with the temple,
# the big tree with its plants (two of its vines taken out: they sway as sprites) and the ground,
# each area-averaged to its width (no stretching) and cut to its height. The ground's source has a
# faint haze over the grass (dropped: transparent above the grass, alpha cut at 80 %) and its big
# bottom leaves are lifted 50 source px (they stay on screen).
# Night: each picture redrawn by the model in the reference's night palette on the same pixels
# (<name>_n.png; the temple lit by its doorway lamps), given the day picture's outline (alpha), so
# day and night match and cross-fade without anything moving.
# Animations, frames as drawn: the vine sways (4 frames of the tree's own vine, day and night, hung
# from its top, area-averaged like the tree), the firefly glows (4 frames, turned from green to
# yellow: it stands out from the leaves), the temple's doorway lamp flickers (4 frames).
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/jungle O=art/new G=tmp/jungle_art
rm -rf "$G"; mkdir -p "$G"
magick "$C/ground.png" -channel A -fx 'j < 256 ? 0 : (a > 0.8 ? 1 : 0)' +channel \
  \( +clone -crop 1968x192+0+480 +repage \) -geometry +0+430 -composite PNG32:"$G/ground.png"
cp "$C/far.png" "$C/vine.png" "$C/far_n.png" "$C/ground_n.png" "$C/vine_n.png" "$G/"
for n in tree tree_n; do # the tree with its plants, cut at the picture's sides, uncropped whole by the model
  # (tree*_ext.png: tree.png at 1061x1024 put at +237 in a 1536x1024 canvas; the tree stays in place):
  # its columns from 31 px (of the layer) left of the old picture's edge, 3.9 canvas px a layer px
  magick "$C/${n}_ext.png" -crop 1291x1022+116+0 +repage -filter Box -resize 331x262! PNG32:"$G/$n.png"
done
for n in far tree ground vine; do # the night picture with the day one's outline
  magick "$G/${n}_n.png" \( "$G/$n.png" -alpha extract \) -compose CopyOpacity -composite PNG32:"$G/${n}_n.png"
done
for l in 'far 464 250' 'tree 331 262' 'ground 652 222'; do
  set -- $l
  for n in $1 ${1}_n; do
    magick "$G/$n.png" -filter Box -resize $2x -crop $2x$3+0+0 +repage PNG32:"$O/jungle_$n.png"
  done
done
for n in vine vine_n; do python3 -I tools/sheet_frames.py "$G/$n.png" "$O/$n.png" 4 box:0.06 1 top >/dev/null; done
python3 -I tools/sheet_frames.py "$C/fly.png" "$O/firefly.png" 4 20 1 >/dev/null
magick "$O/firefly.png" -modulate 100,110,90 PNG32:"$O/firefly.png"
python3 -I tools/sheet_frames.py "$C/lamp.png" "$O/temple_lamp.png" 4 16 1 >/dev/null
# jungle_far: only the columns pan and tilt can show (36-360; assets.lua keeps the 36 cut off the left)
for n in jungle_far jungle_far_n; do magick "$O/$n.png" -crop 324x+36+0 +repage PNG32:"$O/$n.png"; done
for n in jungle_far jungle_far_n jungle_tree jungle_tree_n jungle_ground jungle_ground_n vine vine_n firefly temple_lamp; do
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
