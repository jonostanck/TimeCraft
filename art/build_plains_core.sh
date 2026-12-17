#!/usr/bin/env bash
# Plains art (run by art/build_plains.sh) from the owner's transparent sheet (art/source/plains/sheet.png).
# Every element is cut out with its own alpha (connected component of the sheet's alpha) and
# downscaled by area averaging; no stretching, no recolouring. Writes art/new/<asset>.png.
# Layout reference: art/reference/plains-preview.png.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/tools/bin:$PATH"
S=art/source/plains/sheet.png
G=tmp/plains_art
O=art/new
rm -rf "$G"; mkdir -p "$G" "$O"
CC="-threshold 3% -morphology Dilate Disk:3 -define connected-components:area-threshold=300"

# cut <name> <component id> <bbox>: the component with its alpha, trimmed
cut() {
  magick "$S" -alpha extract $CC -define connected-components:mean-color=true \
    -define connected-components:keep=$2 -connected-components 8 -threshold 50% "$G/mask_$1.png"
  magick "$S" -alpha extract "$G/mask_$1.png" -compose Multiply -composite -crop "$3" +repage "$G/a_$1.png"
  magick "$S" -crop "$3" +repage "$G/a_$1.png" -compose CopyOpacity -composite PNG32:"$G/c_$1.png"
  local b; b=$(magick "$G/c_$1.png" -alpha extract -threshold 4% -format '%@' info:)
  magick "$G/c_$1.png" -crop "$b" +repage PNG32:"$G/el_$1.png"
}
# component ids and boxes of the sheet (magick ... -connected-components, see docs/solutions)
cut boy 8 203x269+879+416
cut cloud1 2 355x140+526+30
cut cloud2 3 242x107+957+58
cut dog 9 195x190+1119+495
cut heart 10 94x88+1351+523
cut skyobj 4 250x332+1222+66 # cloud3 and the sun touch through the sun's glow
magick "$G/el_skyobj.png" -crop 250x88+0+0 +repage "$G/c3.png"
b=$(magick "$G/c3.png" -alpha extract -threshold 4% -format '%@' info:); magick "$G/c3.png" -crop "$b" +repage PNG32:"$G/el_cloud3.png"
magick "$G/el_skyobj.png" -crop 250x244+0+88 +repage "$G/sn.png"
b=$(magick "$G/sn.png" -alpha extract -threshold 2% -format '%@' info:); magick "$G/sn.png" -crop "$b" +repage PNG32:"$G/el_sun.png"

# scale <name> <percent>: area-averaged downscale (alpha weighted)
scale() { magick "$G/el_$1.png" -filter Box -resize "$2%" PNG32:"$G/s_$1.png"; }
FG=36 # the boy as big as in the preview (~4 px per art pixel)
scale boy $FG; scale dog 32; scale heart 32
scale cloud1 28; scale cloud2 28; scale cloud3 28; scale sun 30
dim() { magick identify -format '%w %h\n' "$1"; }

# the owner's finished pictures (art/source/plains/ready): mountain, tree, ground, feet icon, copied
# whole, never cropped or scaled (the layers are wider than the screen for side views); one already
# in a palette is kept byte for byte, a true-colour one is compressed below
cp art/source/plains/ready/*.png "$O/"
cargo build -q --release -p tc
for f in art/source/plains/ready/*.png; do
  [ "$(magick identify -format '%[type]' "$f")" = PaletteAlpha ] || target/release/tc quant "$f" "$O/$(basename "$f")" --quality 70-88 >/dev/null
done

magick "$G/s_cloud1.png" PNG32:"$O/cloud.png"
magick "$G/s_cloud2.png" PNG32:"$O/cloud2.png"
magick "$G/s_cloud3.png" PNG32:"$O/cloud3.png"
python3 -I tools/sun_frames.py "$G/s_sun.png" "$O/sun.png" # softer glow as in the preview; 3 sparkle frames
magick "$G/s_heart.png" PNG32:"$O/love_heart.png"

# the boy: four bands (head, torso, legs, feet), five equal cells each: plain and four armour tiers,
# all plain until armour art exists (the build stores identical cells once)
read -r bw bh < <(dim "$G/s_boy.png")
SEAMS=$(python3 -I -c "h=$bh; print(0, round(h*.47), round(h*.74), round(h*.88), h)")
read -r s0 s1 s2 s3 s4 <<< "$SEAMS"
i=0
for slot in helmet chestplate leggings boots; do
  set -- $SEAMS; shift $i; y=$1; y2=$2; i=$((i + 1))
  magick "$G/s_boy.png" -crop ${bw}x$((y2 - y))+0+$y +repage "$G/band.png"
  magick "$G/band.png" "$G/band.png" "$G/band.png" "$G/band.png" "$G/band.png" +append PNG32:"$O/face_band_$slot.png"
done
magick "$G/s_dog.png" PNG32:"$O/pet_wolf_white.png"

# clock digits and colon: the owner's sheet (art/source/plains/digits.png, white with alpha), cut on
# each glyph's row (one baseline), the faint haze around them dropped, area-averaged to 39 px high
# (the clock as wide as in the preview: ~25 px from each screen edge); every digit centred in an
# equal cell
D=art/source/plains/digits.png
CH=39; S=$(python3 -c "print(100 * $CH / 244)")
glyph() { magick "$D" -crop "$1" +repage -channel A -fx 'a < 0.06 ? 0 : a' +channel -filter Box -resize "$S%" PNG32:"$G/$2.png"; }
i=0
for box in 185x244+89+83 154x244+476+83 177x244+812+83 185x244+1174+83 197x244+86+444 \
           182x244+457+444 186x244+809+444 186x244+1175+444 187x244+88+793 181x244+453+793; do
  glyph "$box" "g$i"; i=$((i + 1))
done
glyph 53x244+876+793 colon
magick "$G/colon.png" -background none -gravity north -extent x$CH PNG32:"$O/colon.png"
CW=$(for d in 0 1 2 3 4 5 6 7 8 9; do magick identify -format '%w\n' "$G/g$d.png"; done | sort -n | tail -1)
cells=()
for d in 0 1 2 3 4 5 6 7 8 9; do
  magick "$G/g$d.png" -background none -gravity north -extent ${CW}x$CH PNG32:"$G/cell$d.png"; cells+=("$G/cell$d.png")
done
magick "${cells[@]}" +append PNG32:"$O/digits.png"

# status icons: the owner's sheet (art/source/plains/status.png, alpha), ~11.6 source px per art
# pixel, area-averaged to it: food (full, half, empty bone), battery (empty frame, low, full)
ST=art/source/plains/status.png
icon() { magick "$ST" -crop "$1" +repage -filter Box -resize 8.62% PNG32:"$O/$2.png"; }
icon 207x226+148+195 food_f; icon 204x215+524+203 food_h; icon 195x201+896+212 food_e
icon 276x170+105+566 batt_e; icon 276x170+486+566 batt_l; icon 276x170+486+919 batt_f
# sky gradients, dithered for the band's 16-bit screen: day sampled from the preview, night as shown
# (no veil over the sky: blending it broke the dither)
python3 -I tools/sky_strip.py "$O/sky_day.png" 8 420 0,0066E5,0.12,0068E8,0.3,0084F7,0.45,10A2FD,0.6,3CBBFC,0.78,62CDFF,1,7AD6FF
python3 -I tools/sky_strip.py "$O/sky_night.png" 8 420 0,070B1E,0.17,0F1733,0.34,172449,0.51,21335B,0.69,2A3A6A,1,2A3A6A

# night: the owner's night pictures (art/source/plains/night, kept whole), their noisy outer haze
# (alpha under 6 %) dropped, shrunk nearest-neighbour (pixel look kept) onto the day picture's outline,
# so day and night cross-fade without anything moving: <name>_n over <name>
NS=art/source/plains/night
# outline <png>: WxH+X+Y of its opaque part (alpha >= 50 %), also when it touches the edges
outline() {
  magick "$1" -alpha extract -threshold 50% -bordercolor black -border 1 -trim -format '%w %h %X %Y' info: |
    { read -r w h x y; echo "${w}x$h+$((x - 1))+$((y - 1))"; }
}
# fit <night> <day> <out> [alpha cut]: the night picture's outline (alpha >= cut) onto the day one's;
# the night picture replaces the day one, so it reports how much their outlines differ
fit() {
  local cut=${4:-50}
  magick "$NS/$1.png" -channel A -threshold $cut% +channel "$G/n.png"
  # drawn on the day picture's own canvas: used as it is
  if [ "$(dim "$NS/$1.png")" = "$(dim "$O/$2.png")" ]; then magick "$G/n.png" PNG32:"$3"; else
    python3 -I tools/align_night.py "$G/n.png" "$O/$2.png" "$3" >/dev/null # best overlap: size and shift
  fi
  echo "day/night outline differs: $2 $(magick \( "$O/$2.png" -alpha extract -threshold 50% \) \( "$3" -alpha extract -threshold 50% \) \
    -compose difference -composite -format '%[fx:round(mean * 1000) / 10]' info:) %"
}
fit mountain mountain "$O/mountain_n.png"; fit tree tree "$O/tree_n.png"; fit ground ground "$O/ground_n.png"
fit cloud_big cloud "$O/cloud_n.png"; fit cloud_small cloud2 "$O/cloud2_n.png"; fit cloud_small cloud3 "$O/cloud3_n.png"
# moon: the owner's 3 frames (drawn at screen size: its ring of dots shimmers), set in equal cells
# around its square (squares at x 15, 87, 155)
for x in 0 72 140; do magick "$NS/moon.png" -crop 65x67+$x+0 +repage PNG32:"$G/moon$x.png"; done
magick "$G"/moon{0,72,140}.png +append PNG32:"$O/moon.png"
# stars: 6 frames of one twinkle (dot, small, small cross, medium, big cross, small again), each a
# 9 art px cell (32 source px each) around its centre
i=0
for c in 216,356 503,344 818,341 1165,339 1566,339 1947,340; do
  magick "$NS/stars.png" -channel A -threshold 50% +channel -crop 288x288+$((${c%,*} - 144))+$((${c#*,} - 144)) +repage -sample 9x9 PNG32:"$G/star$i.png"
  i=$((i + 1))
done
magick "$G"/star{0,1,2,3,4,5}.png +append PNG32:"$O/stars.png"
# the shooting star: 4 frames (down-right steep, shallow, down-left steep, shallow; its flight per step in the
# face: METEOR), each a 20 art px cell, the head in its leading corner, its trail fading back along its flight
python3 -I - "$G/meteor.txt" <<'PY'
import math, sys
px = {}
def put(x, y, a):
    if 0 <= x < 80 and 0 <= y < 20: px[x, y] = max(px.get((x, y), 0), a)
for f, (vx, vy) in enumerate(((3, 6), (6, 4), (-3, 6), (-6, 4))):
    n, hx = math.hypot(vx, vy), f * 20 + (17 if vx > 0 else 2)
    for q in range(17 * 4): # the trail: 2 art px wide by the head, thinning and fading back
        t = q / 4
        x, y, a = hx - vx / n * t, 17 - vy / n * t, (1 - t / 17) ** 1.1
        put(round(x), round(y), a)
        if t < 8: put(round(x - vy / n), round(y + vx / n), a * 0.6)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): # the head's glow
        put(hx + dx, 17 + dy, 0.75)
rows = ['# ImageMagick pixel enumeration: 80,20,255,srgba']
for y in range(20):
    for x in range(80):
        a = round(8 * px.get((x, y), 0)) / 8
        c = (255, 255, 236) if a > 0.6 else (214, 232, 255)
        rows.append(f'{x},{y}: ({c[0]},{c[1]},{c[2]},{round(255 * a)})')
open(sys.argv[1], 'w').write('\n'.join(rows) + '\n')
PY
magick "$G/meteor.txt" -sample 200% PNG32:"$O/meteor.png"
for f in "$O"/{mountain,tree,ground}_n.png "$O"/moon.png "$O"/stars.png "$O"/meteor.png "$O"/cloud*.png "$O"/sun.png "$O"/love_heart.png "$O"/face_band_*.png "$O"/pet_wolf_white.png "$O"/digits.png "$O"/colon.png "$O"/food_*.png "$O"/batt_*.png; do
  target/release/tc quant "$f" "$f" --quality 70-88 >/dev/null
done
# the sky in the sea (the ocean): the sun and the moon flipped, half as tall, and the stars, all faint
magick "$O/sun.png" -flip -filter Box -resize 100%x50% -channel A -evaluate multiply 0.35 +channel PNG32:"$O/sun_r.png"
magick "$O/moon.png" -flip -filter Box -resize 100%x50% -channel A -evaluate multiply 0.35 +channel PNG32:"$O/moon_r.png"
magick "$O/stars.png" -channel A -evaluate multiply 0.35 +channel PNG32:"$O/stars_r.png"
for n in sun_r moon_r stars_r; do target/release/tc quant "$O/$n.png" "$O/$n.png" --quality 70-88 >/dev/null; done
# the figures and the heart have no night pictures: their night look is their shape in the night
# colour (#081030 at 20 %)
for n in love_heart pet_wolf_white face_band_helmet face_band_chestplate face_band_leggings face_band_boots; do
  magick "$O/$n.png" -fill '#081030' -colorize 100 -channel A -evaluate multiply 0.2 +channel PNG32:"$O/${n}_n.png"
  target/release/tc quant "$O/${n}_n.png" "$O/${n}_n.png" --quality 70-88 >/dev/null
done
for f in "$O"/*.png; do echo "$(basename "$f" .png) $(dim "$f")"; done
