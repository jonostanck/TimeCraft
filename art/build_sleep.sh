#!/usr/bin/env bash
# The night camp (owner, v0.7): the boy and his pet asleep and what they sleep by, one set of pieces for
# every world (the layout's camps put them together). Drawn by Vercel AI Gateway (openai/gpt-image-2.6-sunburst;
# prompts next to the sheets in art/source/sleep/*.prompt.txt) from the hero and the dog as the owner's sheet
# has them (ref_pair.png) and the owner's camp ideas (art/reference/sleep-*.png): figures.png (the boy
# sitting and lying asleep, the dog curled up), props.png (tent, awning, igloo, hammock, armour stand),
# small.png (4 campfire frames, mat, petal blanket, violet lantern, three Z letters). The hammock is drawn
# again over the boy lying in it (the layout): he lies in it, not on it.
# Cut at the sheets' scale of the boy (36 %, the dog 32 %: as the day figures; the sitting boy 35 %, the lying
# one 30 %: drawn bigger, their heads as big as the standing boy's). Only seen at night: the
# props get the figures' night colour (#081030 at 20 %; the boy and the dog 8 %) baked in, the fire, the lanterns
# and the Zs glow as drawn. The warm lantern is the violet one turned to lamp-orange.
# Called by art/build_plains.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/sleep O=art/new T=tmp/sleep_art
rm -rf "$T"; mkdir -p "$T"
python3 -I tools/cutsheet.py "$C/figures.png" "$T" 0.36 sit,lie,wolf_white --scale-of wolf_white=0.32,lie=0.30,sit=0.35 --clear 1 >/dev/null
python3 -I tools/cutsheet.py "$C/props.png" "$T" 0.36 tent,awning,igloo,hammock,stand --clear 1 >/dev/null
python3 -I tools/cutsheet.py "$C/small.png" "$T" 0.36 fire0,fire1,fire2,fire3,mat,blanket,lantern_v,z1,z2,z3 --min-area 400 --dilate 18 --clear 1 >/dev/null
# the forest's leaf shelter (its own picture, seen only at night: its night version shelter_n.png, a Vercel redraw
# of shelter.png with the night forest's blue-teal leaves; cut at 18 %: smaller than the boy)
python3 -I tools/cutsheet.py "$C/shelter_n.png" "$T" 0.18 shelter --clear 1 >/dev/null
# the sitting boy without his last row (half an outline left by the scaling)
magick "$T/sit.png" -gravity south -chop 0x1 +repage PNG32:"$T/sit.png"
for n in sit lie wolf_white tent awning igloo hammock mat blanket shelter; do
  k=0.2; case $n in sit|lie|wolf_white) k=0.08 ;; shelter) k=0 ;; esac # the boy and the dog lighter: they stand out of the night; the shelter drawn for the night
  magick "$T/$n.png" \( +clone -fill '#081030' -colorize 100 -channel A -evaluate multiply $k +channel \) -compose Over -composite PNG32:"$O/sleep_$n.png"
done
# the shelter's shadow on the grass: soft (a smooth fade per screen pixel, not on the 2 px grid), from the
# shelter's bottom (its top row under it: no gap) 5 px down, fading toward both ends
magick -size 140x6 xc:'#020a10' -alpha set -channel A -fx '0.5 * pow(1 - j / 6, 1.5) * min(1, min(i + 1, 140 - i) / 34)' \
  -fx 'round(u * 16) / 16' +channel PNG32:"$O/sleep_shadow.png"
# the shelter without its bottom edge between its poles: its dark inside down to its bottom (the boy lies on
# the grass there, no line under him);
# its front (its poles, leaves and lantern without the dark inside: the one big dark area, the thin dark strips
# along the poles kept), drawn again over the boy: his legs inside it
magick "$O/sleep_shelter.png" -fx 'j > h - 6 && i > 12 && i < 104 ? (i > 16 && p{i, h - 7}.a > 0.5 ? p{i, h - 7} : p{20, h - 7}) : u' PNG32:"$O/sleep_shelter.png"
magick "$O/sleep_shelter.png" -fx 'a > 0 && r - b > 0.04 && r < 0.42 && g < 0.27 ? 1 : 0' -alpha off \
  -define connected-components:area-threshold=400 -define connected-components:mean-color=true -connected-components 4 \
  -threshold 50% "$T/inside.png"
magick "$O/sleep_shelter.png" \( +clone -alpha extract "$T/inside.png" -compose Minus_Src -composite \) \
  -alpha off -compose CopyOpacity -composite PNG32:"$O/sleep_shelter_front.png"
# the petal blanket without its head hole, cut along petal bumps (the boy's head lies over that end: the
# layout draws it again on top)
python3 -I tools/scallop_edge.py "$O/sleep_blanket.png" "$O/sleep_blanket.png" 30 4
# the igloo mirrored (its door on the right), the boy lying inside (his head in the doorway): its lit
# doorway behind him (sleep_igloo_in), the igloo with the doorway (only it) see-through in front of him
magick "$O/sleep_igloo.png" -flop PNG32:"$O/sleep_igloo.png"
magick "$O/sleep_igloo.png" -crop 48x53+72+44 +repage PNG32:"$O/sleep_igloo_in.png"
magick "$O/sleep_lie.png" -flop -crop 48x54+46+0 +repage PNG32:"$O/sleep_lie_in.png" # lying inside, his head at the door
# the lying boy's head alone (over the petal blanket's end): his left 60 columns without the shirt (orange) and
# the trousers (blue), their corner (right of column 44, below row 24) and the specks left
magick "$O/sleep_lie.png" -crop 60x54+0+0 +repage -channel A \
  -fx 'a > 0 && ((r > 0.7 && g > 0.4 && g < 0.8 && b < 0.35 && r - g > 0.2) || (b > r + 0.1 && b > 0.3) || (i > 44 && j > 24)) ? 0 : a' \
  +channel PNG32:"$T/head.png"
magick "$T/head.png" -alpha extract -threshold 50% -define connected-components:area-threshold=40 \
  -define connected-components:mean-color=true -connected-components 8 "$T/hm.png"
magick "$T/head.png" "$T/hm.png" -alpha off -compose CopyOpacity -composite PNG32:"$O/sleep_head.png"
magick "$O/sleep_igloo.png" -channel A -fx 'i >= 75 && i <= 117 && r > 0.7 && g > 0.35 && r > b + 0.1 ? 0 : a' +channel PNG32:"$O/sleep_igloo.png"
cp "$T/lantern_v.png" "$O/sleep_lantern_v.png"
magick "$T/lantern_v.png" -modulate 100,120,161 PNG32:"$O/sleep_lantern.png"
# the lanterns' light: a soft round glow round each (warm; violet for the crystal one), pulsing in the layout
magick -size 120x120 radial-gradient:'#ffb040'-'#ffb04000' -channel A -evaluate multiply 0.75 +channel PNG32:"$O/sleep_glow.png"
magick -size 120x120 radial-gradient:'#f0c0ff'-'#e090ff00' -channel A -evaluate multiply 0.9 +channel PNG32:"$O/sleep_glow_v.png"
# strips of equal cells, each frame at the bottom centre of its cell: the fire's 4 flickers; the snore
# (the small z, then with the middle one, then all three rising up and to the right, then none)
# (the stones and logs of the first fire in every frame, only its flame and sparks from each: they flicker,
# the fire stays put; each frame placed by its stone ring's left end)
for i in 0 1 2 3; do
  f="$T/fire$i.png"; read -r w h < <(magick identify -format '%w %h\n' "$f")
  ring=$(magick "$f" -gravity south -crop x1+0+20 +repage -alpha extract -format '%@' info: | cut -d+ -f2)
  magick -size 64x81 xc:none \( "$f" -crop ${w}x$((h - 22))+0+0 +repage \) -geometry +$((4 - ring))+$((81 - h)) -composite \
    \( "$T/fire0.png" -gravity south -crop x22+0+0 +repage \) -gravity northwest -geometry +1+59 -composite PNG32:"$T/fc$i.png"
done
magick "$T"/fc{0,1,2,3}.png +append PNG32:"$O/sleep_fire.png"
z() { magick -size 56x60 xc:none "${@:2}" PNG32:"$T/zc$1.png"; }
z 0 "$T/z1.png" -geometry +0+41 -composite
z 1 "$T/z1.png" -geometry +0+41 -composite "$T/z2.png" -geometry +12+20 -composite
z 2 "$T/z1.png" -geometry +0+41 -composite "$T/z2.png" -geometry +12+20 -composite "$T/z3.png" -geometry +25+0 -composite
z 3
magick "$T"/zc{0,1,2,3}.png +append PNG32:"$O/sleep_z.png"
for f in "$O"/sleep_*.png; do target/release/tc quant "$f" "$f" --quality 70-88 >/dev/null; done
