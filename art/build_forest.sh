#!/usr/bin/env bash
# Forest watchface art (world 'forest'), from Vercel AI Gateway pictures (openai/gpt-image-2.6-sunburst; prompts next to
# each source in art/source/forest/*.prompt.txt; reference art/reference/forest-preview.png), its sky see-through (the
# watchface's own sky, sun, moon and stars): full.png the whole scene (sky magenta), front.png its foreground (the
# rest magenta: only its outline is used, the pixels are full.png's), mid.png the big trees, far.png the distant
# forest with its bushes. Every picture sampled every 4 source px (its native pixels, like the caves), drawn 2x: 656x520.
# Called by art/build_plains.sh (only when this script or its sources changed).
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/forest O=art/new G=tmp/forest_art
rm -rf "$G"; mkdir -p "$G"
native() { python3 -I tools/degrid.py "$1" "$G/n.png" $3 keep >/dev/null; magick "$G/n.png" -sample $4 PNG32:"$2"; }
# magenta (and its magenta-tinted fringe) clear
clear() { magick "$1" -alpha set -channel A -fx 'r > 0.5 && b > 0.4 && g < min(r, b) - 0.25 ? 0 : a' +channel PNG32:"$2"; }
# the front: full.png's pixels where front.png is not magenta (specks filled, bits in the air dropped)
magick "$C/front.png" -fx 'r > 0.75 && b > 0.75 && g < 0.35 ? 0 : 1' -alpha off -negate \
  -define connected-components:area-threshold=3000 -define connected-components:mean-color=true -connected-components 4 -negate \
  -define connected-components:area-threshold=3000 -define connected-components:mean-color=true -connected-components 4 "$G/fa.png"
# the night pictures (Vercel redraws of the day ones: *_n.png) laid onto the day's shapes (tools/register_night.py),
# each with the day one's outline: day and night cross-fade without anything moving
for n in full mid far; do python3 -I tools/register_night.py "$C/${n}_n.png" "$C/$n.png" "$G/${n}_n.png" 12 >/dev/null; done
magick "$C/full.png" "$G/fa.png" -compose CopyOpacity -composite PNG32:"$G/front.png"
magick "$G/full_n.png" "$G/fa.png" -alpha off -compose CopyOpacity -composite PNG32:"$G/front_n.png"
for n in mid far; do
  clear "$C/$n.png" "$G/$n.png"
  magick "$G/${n}_n.png" \( "$G/$n.png" -alpha extract \) -alpha off -compose CopyOpacity -composite PNG32:"$G/${n}_n.png"
done
for n in front mid far; do for v in '' _n; do native "$G/$n$v.png" "$O/forest_$n$v.png" 4 200%; done; done
# the pink-violet pixels left on the edges (next to the clear; twice: 2 rows) clear: the magenta's fringe
for n in forest_{front,mid,far}{,_n}; do
  for _ in 1 2; do
    magick "$O/$n.png" \( +clone -alpha extract -morphology Erode Square:1 \) \
      -fx 'v < 0.5 && r > 0.4 && b > 0.4 && g < min(r, b) - 0.12 ? 0 : u.a' "$G/ea.png"
    magick "$O/$n.png" "$G/ea.png" -alpha off -compose CopyOpacity -composite PNG32:"$O/$n.png"
  done
done
# the light shaft under the crowns (from the sun by day, the moon by night): 13 frames, tilted -42..42 degrees (7 apart)
# (the watchface picks the one the sky's light falls at): three soft bands of light (their edges blurred), coming
# in from behind the crowns at the top and fading out toward the ground, turned about their top on the native
# grid (nearest, the alpha in 8 steps), drawn 2x
rm -f "$G/beam_sizes.txt"
for v in '' _n; do
  c='#fff8c0'; o=0.55; [ -z "$v" ] || { c='#b8d8ff'; o=0.36; }
  magick -size 100x100 xc:black -fill white -draw 'rectangle 38,0 46,100' -draw 'rectangle 50,0 53,100' -draw 'rectangle 57,0 62,100' \
    -morphology Convolve '3x1: 0.25,0.5,0.25' \
    \( -size 100x100 xc: -fx 'j < 12 ? j / 12 : 1 - pow((j - 12) / 88, 2)' \) -compose Multiply -composite -evaluate multiply $o "$G/ba.png"
  magick -size 100x100 xc:"$c" "$G/ba.png" -alpha off -compose CopyOpacity -composite PNG32:"$G/beam.png"
  for a in $(seq -42 7 42); do
    magick "$G/beam.png" -virtual-pixel transparent -interpolate nearest-neighbor -distort SRT "50,0 1 $a" \
      -channel A -fx 'round(u * 8) / 8' +channel -sample 200% PNG32:"$G/beam_$a.png"
  done
  # a file a frame, cut to what it draws (its place in the 200 x 200 frame: assets.lua, x and y after the size)
  i=0; for a in $(seq -42 7 42); do magick "$G/beam_$a.png" -trim PNG32:"$O/forest_beam${v}_f$i.png"
    echo "  forest_beam${v}_f$i = { $(magick "$G/beam_$a.png" -format '%@' info: | sed 's/\([0-9]*\)x\([0-9]*\)+\([0-9]*\)+\([0-9]*\)/\1, \2, \3, \4/') }," >> "$G/beam_sizes.txt"
    i=$((i + 1)); done
done
# the two wildflower patches (props.png, its first item unused; at night props_n.png, laid onto it, with its
# outline) cut at 11.55 % (one art pixel a native pixel); the square wild beehive (front view) (hive.png, at night
# hive_n.png) sampled on its own pixel grid (23 px, day and night alike), cut to the day one's box: each drawn 2x
box() { magick "$1" -alpha extract -threshold 50% -format '%@' info:; } # the box of what is drawn
python3 -I tools/register_night.py "$C/props_n.png" "$C/props.png" "$G/props_n.png" 12 >/dev/null
d=$(box "$C/hive.png") n=$(box "$C/hive_n.png") # the hive alone on its picture: moved by its box onto the day one's
IFS='x+' read -r _ _ dx dy <<<"$d"; IFS='x+' read -r _ _ nx ny <<<"$n"
magick -size 1024x1024 xc:none "$C/hive_n.png" -geometry +$((dx - nx))+$((dy - ny)) -composite PNG32:"$G/hive_n.png"
for n in props hive; do
  magick "$G/${n}_n.png" \( "$C/$n.png" -alpha extract \) -alpha off -compose CopyOpacity -composite PNG32:"$G/${n}_n.png"
done
for v in '' _n; do
  p="$C/props.png" h="$C/hive.png"; [ -z "$v" ] || p="$G/props_n.png" h="$G/hive_n.png"
  mkdir -p "$G/cut$v"
  python3 -I tools/cutsheet.py "$p" "$G/cut$v" 0.1155 unused,flowers,flowers2 --clear 1 >/dev/null
  python3 -I tools/degrid.py "$h" "$G/cut$v/hive.png" 22.8,23.2@21.9,20.94 keep >/dev/null
  [ -n "$v" ] || hb=$(magick "$G/cut/hive.png" -format '%@' info:) # the day hive's box, for both
  magick "$G/cut$v/hive.png" -crop "$hb" +repage PNG32:"$G/cut$v/hive.png"
  for n in hive flowers flowers2; do magick "$G/cut$v/$n.png" -sample 200% PNG32:"$O/forest_$n$v.png"; done
done
# the bee (by day only): a small striped square block, its eye on the left, two frames of its wings, drawn 2x
bee() { # its file, then the rows of the frame: . clear, W wing, K outline, Y yellow, B brown stripe, E eye
  local out=$1 y=0 d=''
  shift
  for row in "$@"; do
    for ((x = 0; x < ${#row}; x++)); do
      case ${row:x:1} in W) c='#E8F4FF' ;; K) c='#3A2410' ;; Y) c='#F7C635' ;; B) c='#5A3414' ;; E) c='#000000' ;; *) continue ;; esac
      d+=" -fill '$c' -draw 'point $x,$y'"
    done
    y=$((y + 1))
  done
  eval "magick -size 9x7 xc:none $d PNG32:$out"
}
bee "$G/bee0.png" '.WW..WW..' '.WW..WW..' 'KKKKKKKK.' 'KEYBYYBK.' 'KYYBYYBKK' 'KYYBYYBK.' 'KKKKKKKK.'
bee "$G/bee1.png" '.........' 'WWW.WWW..' 'KKKKKKKK.' 'KEYBYYBK.' 'KYYBYYBKK' 'KYYBYYBK.' 'KKKKKKKK.'
magick "$G/bee0.png" "$G/bee1.png" +append -sample 200% PNG32:"$O/forest_bee.png"
# only what pan and tilt can show, the picture's own rows (assets.lua: the columns cut off the left; the layout:
# the rows): the far forest rows 204-391, columns 82-573; the trees rows 106-367, columns 32-623; the front rows 290-519
for v in '' _n; do
  magick "$O/forest_far$v.png" -crop 492x188+82+204 +repage PNG32:"$O/forest_far$v.png"
  magick "$O/forest_mid$v.png" -crop 592x262+32+106 +repage PNG32:"$O/forest_mid$v.png"
  magick "$O/forest_front$v.png" -crop 656x230+0+290 +repage PNG32:"$O/forest_front$v.png"
done
for n in forest_{front,mid,far,hive,flowers,flowers2}{,_n} forest_bee forest_beam{,_n}_f{0..12}; do target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null; done
