#!/usr/bin/env bash
# Lush cave watchface art (world 'lush'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst; prompts
# next to each source in art/source/lush/*.prompt.txt; reference art/reference/lush-preview.png): full.png the whole
# scene, front.png its foreground (the rest magenta: only its outline is used, the pixels are full.png's), mid.png
# the pool with the waterfall and the ledges, far.png the cave's back with the daylight opening.
# Every picture gets its native pixels back (tools/degrid.py) and is drawn at 4 source px a pixel, 2x (the far one 8, 4x): 656x520
# (the screen plus 222 px each side for panning).
# Called by art/build_plains.sh (only when this script or its sources changed).
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/lush O=art/new G=tmp/lush_art
rm -rf "$G"; mkdir -p "$G"
# native <in> <out> <module> <scale>: its pixels sampled every <module> source px (like the cave), scaled
native() { python3 -I tools/degrid.py "$1" "$G/n.png" $3 keep >/dev/null; magick "$G/n.png" -sample $4 PNG32:"$2"; }
# the front: full.png's pixels where front.png is not magenta
# (strictly magenta; specks in the rock filled, the bits left hanging in the air dropped)
magick "$C/front.png" -fx 'r > 0.75 && b > 0.75 && g < 0.35 ? 0 : 1' -alpha off -negate \
  -define connected-components:area-threshold=3000 -define connected-components:mean-color=true -connected-components 4 -negate \
  -define connected-components:area-threshold=8000 -define connected-components:mean-color=true -connected-components 4 "$G/fa.png"
# fewer vines: the ones the screen's edges cut (stems in columns 410-539 and 700-899, top 420 rows) taken out:
# there the pixels of a Vercel redraw without them (*_nv.png), only where a vine was (its pixels, grown 8 px)
unvine() { # <picture> <its redraw without them> <vine test> <out>
  magick "$1" -alpha off -fx "((i >= 410 && i < 540) || (i >= 700 && i < 900)) && j < 420 && ($3) ? 1 : 0" \
    -morphology Dilate Disk:8 "$G/vm.png"
  magick "$1" "$2" "$G/vm.png" -compose Over -composite PNG32:"$4"
}
unvine "$C/full.png" "$C/full_nv.png" 'g > b + 0.2 && g > 0.45 && g > r - 0.05' "$G/full.png"
unvine "$C/full_n.png" "$C/full_n_nv.png" 'g > r + 0.2 && g > 0.35' "$G/full_n0.png"
# the night pictures (Vercel redraws of the day ones: *_n.png) laid onto the day's shapes (tools/register_night.py)
python3 -I tools/register_night.py "$G/full_n0.png" "$G/full.png" "$G/full_n.png" 12 >/dev/null
python3 -I tools/register_night.py "$C/mid_n.png" "$C/mid.png" "$G/mid_n.png" 12 >/dev/null
# the far cave's night: its rock (far_rock_n.png: a Vercel recolour of far_hole.png, the day one with its opening
# magenta, so the rock's edges stay the day's) round exactly the day's opening (and what it painted magenta more) (its forest and sky: green or
# light blue, above the pool; closed), and through it far_n.png's night forest and sky
magick "$C/far.png" -alpha off -fx 'j < 600 && (g > r + 0.2 || (b > 0.85 && g > 0.75)) ? 1 : 0' -morphology Close Disk:6 \
  -fill red -draw 'color 760,400 floodfill' -fx 'r > 0.9 && g < 0.1 ? 1 : 0' -morphology Close Disk:4 -negate "$G/om.png"
magick "$C/far_rock_n.png" -alpha off -fx 'r > 0.5 && b > 0.5 && g < min(r, b) - 0.25 ? 0 : 1' -morphology Erode Disk:2 "$G/om.png" -compose Multiply -composite "$G/om.png"
magick "$G/om.png" -morphology Close Disk:10 "$G/om.png" # the rock's edge evened: its small bites filled
magick "$C/far_n.png" \( "$C/far_rock_n.png" "$G/om.png" -alpha off -compose CopyOpacity -composite \) -compose Over -composite \
  PNG32:"$G/far_n.png"
# the middle's outline: transparent where the day one is magenta or magenta-tinted (its fringe), or the night one is
pink() { magick "$1" -alpha off -fx 'r > 0.45 && b > 0.35 && g < min(r, b) - 0.2 ? 0 : 1' "$2"; }
pink "$C/mid.png" "$G/ma_d.png"; pink "$G/mid_n.png" "$G/ma_n.png"
magick "$G/ma_d.png" "$G/ma_n.png" -compose Multiply -composite "$G/ma.png"
# the night front: the day's outline and the big glowing mushroom where the hibiscus was (larger than it: its cyan
# light pixels round there, closed)
magick "$G/full_n.png" -alpha off -fx 'i >= 380 && i < 640 && j >= 470 && j < 730 && b > 0.55 && g > 0.4 && b > r + 0.15 ? 1 : 0' \
  -morphology Close Disk:6 "$G/fa_n.png"
magick "$G/fa.png" "$G/fa_n.png" -compose Lighten -composite "$G/fa_n.png"
for v in '' _n; do
  s=$C; [ -z "$v" ] || s=$G
  magick "$G/full$v.png" "$G/fa$v.png" -compose CopyOpacity -composite PNG32:"$G/front$v.png"
  native "$G/front$v.png" "$O/lush_front$v.png" 4 200%
  # the middle: transparent where the day one is magenta (and its magenta-tinted fringe), at night too
  magick "$s/mid$v.png" "$G/ma.png" -compose CopyOpacity -composite PNG32:"$G/mid$v.png"
  native "$G/mid$v.png" "$O/lush_mid$v.png" 4 200%
  # and the pink-violet pixels left on its edge (next to the clear; twice: 2 rows) clear: the magenta's fringe
  for _ in 1 2; do
    magick "$O/lush_mid$v.png" \( +clone -alpha extract -morphology Erode Square:1 \) \
      -fx 'v < 0.5 && r > 0.4 && b > 0.4 && g < min(r, b) - 0.12 ? 0 : u.a' "$G/ea.png"
    magick "$O/lush_mid$v.png" "$G/ea.png" -alpha off -compose CopyOpacity -composite PNG32:"$O/lush_mid$v.png"
  done
  native "$s/far$v.png" "$O/lush_far$v.png" 8 400%
done
# the waterfall (its water, x 364-401, rows 198-273 of the middle), flowing: 4 frames; under its lip (8 rows) a
# seamless loop of its water (rows 14-37 and the same flipped: 48 rows) moves 12 rows down a frame, in the water's
# own outline (the day's light blue pixels; at night the same)
magick "$O/lush_mid.png" -crop 38x76+364+198 +repage -alpha set -channel A -fx 'b > 0.7 && g > 0.55 && r > 0.35 ? a : 0' +channel \
  -alpha extract "$G/wa.png"
for v in '' _n; do
  magick "$O/lush_mid$v.png" -crop 38x76+364+198 +repage PNG32:"$G/fall.png"
  magick "$G/fall.png" -crop 38x24+0+14 +repage \( +clone -flip \) -append \( +clone \) \( +clone \) -append PNG32:"$G/loop.png"
  for k in 0 1 2 3; do
    magick "$G/fall.png" \( "$G/loop.png" -crop 38x68+0+$((48 - 12 * k)) +repage \) -geometry +0+8 -compose Copy -composite \
      "$G/wa.png" -compose CopyOpacity -composite PNG32:"$G/fall_$k.png"
  done
  magick "$G"/fall_{0,1,2,3}.png +append PNG32:"$O/lush_fall$v.png"
done
# swaying vines (the whole one at x 98-121, rows 14-151 of the whole scene: the front cuts its end, which hangs over
# the opening): its leaves and their dark edge, one piece (the largest), 4 frames
for v in '' _n; do native "$G/full$v.png" "$G/scene$v.png" 4 200%; done
magick "$G/scene.png" -crop 24x138+98+14 +repage -alpha off \( +clone -fx 'g > r + 0.1 && g > b + 0.05 ? 1 : 0' \) \
  \( -clone 1 -morphology Dilate Square:2 \) \( -clone 0 -colorspace gray -fx 'u < 0.2 ? 1 : 0' \) \
  -delete 0 \( -clone 1,2 -compose Multiply -composite \) -delete 1,2 -compose Lighten -composite \
  -define connected-components:area-threshold=40 -define connected-components:mean-color=true -connected-components 8 "$G/vm.png"
# sway <name> <first row> <rows>: those rows of it, the bottom swung 0, 2, 4, 2 px (each row by its depth, 2 px steps)
sway() {
  for v in '' _n; do
    magick "$G/scene$v.png" -crop 24x138+98+14 +repage "$G/vm.png" -alpha off -compose CopyOpacity -composite \
      -crop 24x$3+0+$2 +repage PNG32:"$G/vine.png"
    for k in 0 1 2 3; do
      a=$(( k == 2 ? 4 : k % 2 * 2 ))
      magick -size 28x$3 xc:none PNG32:"$G/v_$k.png"
      for y in $(seq 0 2 $(($3 - 2))); do
        d=$(( a * y * y / (($3 - 2) * ($3 - 2)) / 2 * 2 ))
        magick "$G/v_$k.png" \( "$G/vine.png" -crop 24x2+0+$y +repage \) -geometry +$d+$y -compose Over -composite PNG32:"$G/v_$k.png"
      done
    done
    magick "$G"/v_{0,1,2,3}.png +append PNG32:"$O/$1$v.png"
  done
}
sway lush_vine 0 116; sway lush_vine_s 40 76 # the whole vine, and its lower part (a shorter one)
# the splash under the waterfall: droplets popping (tools/lava_bubbles.py in its box, x 344-419, rows 250-277 of
# the middle: printed for the layout), recoloured to the water's white and cyan; and the pool's glints, bright at
# night too (the ocean's, without its night veil)
magick -size 656x520 xc:none -fill white -draw 'rectangle 344,250 419,277' PNG32:"$G/splash.png"
python3 -I tools/lava_bubbles.py "$G/splash.png" "$G/drops.png" 16 0-0 2
magick "$G/drops.png" -fill '#E6FFFF' -opaque '#FFF6AA' -fill '#5AD8FF' -opaque '#FFC83C' PNG32:"$O/lush_drops.png"
cp "$O/glint.png" "$O/lush_glint.png"
# the night far cave's last magenta-tinted pixels (at its rock's edge) take their left neighbour's colour
magick "$O/lush_far_n.png" -fx 'r > 0.5 && b > 0.5 && g < min(r, b) - 0.2 ? p[-8,0] : u' PNG32:"$O/lush_far_n.png"
# only what pan and tilt can show (assets.lua: the columns and rows cut off the left and top): the far cave above
# the ground, columns 82-573; the middle rows 140-399, columns 32-623
for v in '' _n; do
  magick "$O/lush_far$v.png" -crop 492x400+82+0 +repage PNG32:"$O/lush_far$v.png"
  magick "$O/lush_mid$v.png" -crop 592x260+32+140 +repage PNG32:"$O/lush_mid$v.png"
done
for n in lush_{front,mid,far,fall,vine,vine_s}{,_n} lush_drops; do target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null; done
