#!/usr/bin/env bash
# Snowy taiga watchface art (world 'snow'): the plains' mountain, tree and ground redrawn for winter by
# Vercel AI Gateway (openai/gpt-image-2.6-sunburst; each prompt next to its source in
# art/source/snow/*.prompt.txt, with the plains picture enlarged on the canvas's top left as the
# guide and art/reference/snow-preview.png as the style). Each is cut back to the guide's area (its
# width on the canvas, the plains picture's proportions) and area-averaged to the plains picture's
# size, so the scene keeps the plains' layout; its night is graded from the same pixels (nothing
# moves at dusk). Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/snow R=art/source/plains/ready O=art/new
for l in 'mountain 1392' 'tree 1030' 'ground 1968'; do
  set -- $l
  read -r w h < <(magick identify -format '%w %h\n' "$R/$1.png")
  magick "$C/$1.png" -crop $2x$(($2 * h / w))+0+0 +repage -filter Box -resize ${w}x$h! PNG32:"$O/snow_$1.png"
  python3 -I tools/night_grade.py "$O/snow_$1.png" "$O/snow_$1_n.png" char
  for n in snow_$1 snow_$1_n; do target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null; done
done
# snow_mountain: only the columns pan and tilt can show (2-326; assets.lua keeps the 2 cut off the left)
for n in snow_mountain snow_mountain_n; do magick "$O/$n.png" -crop 324x+2+0 +repage PNG32:"$O/$n.png"; done
