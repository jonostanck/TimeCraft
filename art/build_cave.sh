#!/usr/bin/env bash
# Cave watchface art (world 'mine'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst,
# prompts next to each source in art/source/cave/*.prompt.txt; reference art/reference/cave-preview.png).
# Every picture gets its native pixels back (tools/degrid.py) and is drawn nearest-neighbour: the
# front rocks at 4 source px a pixel, 2x (fine like the plains: the crystals keep their facets;
# transparent where the far cave shows, 656x520: the screen plus 222 px each side for panning; its
# night is graded from the same pixels, so nothing moves), the far cave (day, night) as big at 8
# source px, 4x; the torch flame (4 frames) and the glint (6 frames) 3x and 2x.
# Called by art/build_plains.sh (only when this script or its sources changed).
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/cave O=art/new G=tmp/cave_art
rm -rf "$G"; mkdir -p "$G"
native() { python3 -I tools/degrid.py "$C/$1.png" "$G/$1.png" $3 >/dev/null; magick "$G/$1.png" -sample $4 PNG32:"$O/$2.png"; }
native front cave 4 200%; native far cave_far 8 400%; native far_n cave_far_n 8 400%
python3 -I tools/night_grade.py "$O/cave.png" "$O/cave_n.png" land
for n in cave cave_n; do # the owner's touched-up rocks (ready/, as big), whole, in place of the generated ones
  [ ! -f "$C/ready/$n.png" ] || cp "$C/ready/$n.png" "$O/$n.png"
done
# the rock edge's light top by the screen's round top-left corner, darker (it looked like a stray pixel there)
for n in cave cave_n; do
  magick "$O/$n.png" \( +clone -crop 24x10+239+21 +repage -modulate 72 \) -geometry +239+21 -composite PNG32:"$O/$n.png"
done
python3 -I tools/sheet_frames.py "$C/torch.png" "$O/torch.png" 4 24 3 >/dev/null
python3 -I tools/sheet_frames.py "$C/glint.png" "$O/sparkle.png" 6 24 2 >/dev/null
magick -size 88x88 radial-gradient:'#ffb040'-'#ffb04000' -channel A -evaluate multiply 0.55 +channel PNG32:"$O/torch_glow.png"
# cave_far: only the columns pan and tilt can show (82-574; assets.lua keeps the 82 cut off the left)
for n in cave_far cave_far_n; do magick "$O/$n.png" -crop 492x+82+0 +repage PNG32:"$O/$n.png"; done
for n in cave cave_n cave_far cave_far_n torch torch_glow sparkle; do
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
