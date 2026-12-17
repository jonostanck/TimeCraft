#!/usr/bin/env bash
# Starfall Isles watchface art (world 'endless'): the sky (day: violet, stars, a spiral galaxy; night: deep
# violet, stars, the galaxy softly glowing) with its aurora, the far land (on the sides only: a cliff with a
# waterfall, crystal hills), the floating islands (their own layer: farther than the trees, they pan slower),
# the middle (glowing-flower trees, crystal pillars) and the front (the lilac sand the figures stand on, dark stone blocks with crystals). Every
# picture, the night ones too, drawn by Vercel AI Gateway (openai/gpt-image-2.6-sunburst at twice the size;
# each prompt next to its source in art/source/endless/*.prompt.txt): each day layer from
# art/reference/endless-preview.png's day frame, put where the centred view shows that layer, its sides drawn
# on (art/reference/endless-panorama-*.png); each night one from its day layer in the look of that preview's
# night frame (the same outlines: they cross-fade; the far one fitted by tools/align_night.py, each one's rows
# by tools/register_night.py).
# Animations: the aurora waves (3 frames of its streaks, each column moved along a sine at another phase);
# each flower pulses with a soft halo round it (endless_bloom); the crystals sparkle (the mine's sparkle).
# The layers' pixels put back on the model's grid (native below). Each picture keeps only the columns the
# panning shows (assets.lua: the columns cut off the left).
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/endless O=art/new T=tmp/endless_art
rm -rf "$T"; mkdir -p "$T"
# native <name> <out>: the model's big pixels (4 px of the source, 2 on the screen) put back on their grid
# (tools/degrid.py: flat pixels, far fewer bytes), the night picture on its day one's grid (they cross-fade)
native() {
  local ph; ph=$(python3 -I tools/degrid.py "$C/${1%_n}.png" /dev/null 4 keep | grep -o '@[0-9.,]*')
  python3 -I tools/degrid.py "$C/$1.png" "$T/g.png" "4$ph" keep >/dev/null
  magick "$T/g.png" -sample 200% PNG32:"$2"
}
cols() { magick "$1" -crop "$2"x+"$3"+0 +repage PNG32:"$1"; } # <png> <width> <left>: the columns the panning shows
# lower <png> <height>: 30 px lower than drawn (the galaxy clear of the date), its top 30 rows mirrored above
lower() { magick "$1" \( +clone -crop x30+0+0 +repage -flip \) +swap -append -crop x"$2"+0+0 +repage PNG32:"$1"; }
for n in sky sky_n; do
  magick "$C/$n.png" -filter Box -resize 50% -alpha off PNG32:"$O/endless_$n.png"
  lower "$O/endless_$n.png" 520; cols "$O/endless_$n.png" 244 46
done
for n in far far_n; do native $n "$O/endless_$n.png"; cols "$O/endless_$n.png" 284 26; done
# the middle: its two floating islands out to their own layer (the big one 13 px further right, as in the
# reference); the left tree with its flowers and crystals (columns 0-229) 4 px further left (room beside the
# boy; its left branch whole in the centred view)
for n in mid mid_n; do
  native $n "$T/$n.png"
  python3 -I tools/split_part.py "$T/$n.png" 178,140 "$T/small.png" "$T/r.png"
  python3 -I tools/split_part.py "$T/r.png" 290,200 "$T/big.png" "$T/r.png"
  magick "$T/small.png" "$T/big.png" -geometry +13+0 -composite PNG32:"$O/endless_isles${n#mid}.png"
  magick "$T/r.png" \( -size 226x520 xc:none \) -compose Copy -composite \
    \( "$T/r.png" -crop 230x520+0+0 +repage \) -geometry -4+0 -compose Over -composite PNG32:"$T/$n.png"
  cp "$T/$n.png" "$O/endless_$n.png"; cols "$O/endless_$n.png" 452 14; cols "$O/endless_isles${n#mid}.png" 352 64
done
# the front 35 rows higher than drawn (its sand where the reference's is), the 35 rows left at the bottom the
# blocks' dark soil with its glowing lumps (its rows 466-484 again, in the same columns: no lit block rims there)
for n in front front_n; do
  native $n "$T/$n.png"
  magick "$T/$n.png" -crop 656x485+0+35 +repage \( +clone -crop 656x19+0+466 +repage \) \( +clone -crop 656x16+0+0 +repage \) \
    -append PNG32:"$O/endless_$n.png"
done
# the aurora: its streaks without the galaxy the model drew in them (the sky has its own), softer, 30 px lower
# with the sky, in the sky's columns
magick "$C/aurora.png" \( +clone -alpha extract \( -size 672x1040 xc:white -fill black -draw 'ellipse 320,235 125,80 0,360' -blur 0x12 \) \
  -compose Multiply -composite -evaluate multiply 0.8 \) -compose CopyOpacity -composite -filter Box -resize 50% -crop 244x210+46+0 +repage PNG32:"$T/aurora.png"
lower "$T/aurora.png" 240
for k in 0 1 2; do
  magick "$T/aurora.png" -channel RGBA -fx "p{i, j + round(5 * sin(2 * pi * i / 60 + $k * 2.094))}" +channel PNG32:"$T/aurora_$k.png"
done
# a file a frame (the band decodes a picture whole: only the frames shown), cut to what it draws (its place
# in the 244 x 240 frame: assets.lua, x and y after the size)
: > "$T/aurora_sizes.txt"
for k in 0 1 2; do
  magick "$T/aurora_$k.png" -channel A -fx 'round(a * 7) / 7' +channel PNG32:"$T/aurora_q$k.png"
  magick "$T/aurora_q$k.png" -trim PNG32:"$O/endless_aurora_f$k.png"
  echo "  endless_aurora_f$k = { $(magick "$T/aurora_q$k.png" -format '%@' info: | sed 's/\([0-9]*\)x\([0-9]*\)+\([0-9]*\)+\([0-9]*\)/\1, \2, \3, \4/') }," >> "$T/aurora_sizes.txt"
done
# the flowers' pulse: a soft pink glow round each flower (its centre in the middle picture: the layout's
# blooms), outside it only, fading out over ~8 px, in a 40x40 cell
python3 -I tools/glow_pick.py "$T/mid.png" "$T/mid_glow.png" 180 60 240
cells=()
for p in 151,185 186,210 134,240 84,278 66,295 104,293 375,252 348,280 395,275; do
  x=$((${p%,*} - 20)) y=$((${p#*,} - 20))
  magick "$T/mid_glow.png" -crop 40x40+$x+$y +repage -alpha extract -threshold 50% "$T/m.png"
  magick "$T/m.png" -blur 0x5 -level 0,55% "$T/m.png" -compose MinusSrc -composite -evaluate multiply 0.85 "$T/a.png"
  magick -size 40x40 xc:'#ff6ef0' "$T/a.png" -compose CopyOpacity -composite -channel A -fx 'round(a * 7) / 7' +channel PNG32:"$T/cell_$x.png"
  cells+=("$T/cell_$x.png")
done
magick "${cells[@]}" +append PNG32:"$O/endless_bloom.png"
# each night picture's rows laid onto its day picture's shapes (the model's redraw sits a few px off here and there)
for n in far isles mid front; do python3 -I tools/register_night.py "$O/endless_${n}_n.png" "$O/endless_$n.png" "$O/endless_${n}_n.png" >/dev/null; done
for n in endless_sky endless_sky_n endless_far endless_far_n endless_isles endless_isles_n endless_mid endless_mid_n endless_front endless_front_n endless_aurora_f{0,1,2}; do
  target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null
done
