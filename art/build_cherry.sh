#!/usr/bin/env bash
# Cherry grove watchface art (world 'cherry'): the plains' layout and mountain (the same files) with a
# blossoming tree, a grove of small cherry trees on hills between the mountain and the tree, the
# ground in spring (flowers, grass tufts; the plains ground enlarged 3x as the guide) and falling petals. Drawn by Vercel AI Gateway
# (openai/gpt-image-2.6-sunburst; each prompt next to its source in art/source/cherry/*.prompt.txt,
# art/reference/cherry-preview.png's day half as the style; the tree with the plains tree enlarged
# 5x on the canvas's top left as the guide). Night: graded from the same pixels (nothing moves at
# dusk). Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/cherry O=art/new
# the tree: cut back to the guide's area, area-averaged to the plains tree's size (its place)
magick "$C/tree.png" -crop 1030x1200+0+0 +repage -filter Box -resize 206x240! PNG32:"$O/cherry_tree.png"
# the grove: its strip (from the trees' tops, row 604, to the canvas's bottom) at 400 px, the panning's width
magick "$C/grove.png" -channel A -fx 'a < 0.5 ? 0 : 1' +channel -crop 1536x420+0+604 +repage -filter Box -resize 400x109! PNG32:"$O/cherry_grove.png"
# the ground: the whole canvas area-averaged at the plains ground's scale (its grass lower, its dirt deeper)
magick "$C/ground.png" -filter Box -resize 652x223! PNG32:"$O/cherry_ground.png"
# the petal tumbling (4 frames), the sheet's pixels taken at 10 px (the reference's size)
magick "$C/petal.png" -channel A -fx 'a < 0.5 ? 0 : 1' +channel PNG32:tmp/cherry_petal.png
python3 -I tools/sheet_frames.py tmp/cherry_petal.png "$O/petal.png" 4 10 1 >/dev/null
rm tmp/cherry_petal.png
python3 -I tools/night_grade.py "$O/cherry_grove.png" "$O/cherry_grove_n.png" land
for n in cherry_tree cherry_ground petal; do python3 -I tools/night_grade.py "$O/$n.png" "$O/${n}_n.png" char; done
for n in cherry_tree cherry_tree_n cherry_grove cherry_grove_n cherry_ground cherry_ground_n petal petal_n; do
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
