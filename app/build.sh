#!/usr/bin/env bash
# Build the TimeCraft watchface. Art is native resolution (no texel upscaling), see ADR 0002.
# usage: app/build.sh [classic] [--sprites]
# The committed art/sprites are the source of the build; --sprites first re-cuts the AI sheets
# (art/build_sprites.sh), which does not reproduce later hand-made sprites (worlds, v08 fx)
# Output: dist/TimeCraft_<ver>.face (+ .bin); desktop renders tmp/app_build_<variant>/render_*.png
# Previews (e.g. the v0.7 art pilot): TC_SPRITES=<sprites dir> TC_BUILD=<build dir> TC_DIST=<face dir>
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/tools/bin:$PATH" # magick without PNG date chunks: builds never change committed files
VARIANT=${1:-classic}
VER=$(grep -oP "VERSION = '\K[^']+" app/lua/main.lua)
if [ "${2:-}" = "--sprites" ]; then art/build_sprites.sh >/dev/null; fi
cargo build -q --release -p tc
T=target/release/tc
B=${TC_BUILD:-tmp/app_build_$VARIANT}; PNG=$B/png; OUT=$B/lua; GEN=$B/gen
rm -rf $B && mkdir -p $PNG $OUT $GEN
SP=${TC_SPRITES:-art/sprites}
DIST=${TC_DIST:-dist}
x1() { magick "$1" PNG32:"$PNG/$2.png"; }
# xi: the same as an indexed image (hard alpha, at most 255 colours: the encoder then picks I8,
# a quarter of ARGB8888; ADR 0008) for pixel art with no soft edges
xi() { magick "$1" -channel A -threshold 50% +channel +dither -colors 255 PNG32:"$PNG/$2.png"; }
# hstretch <png> <name> <width> <left> <right>: widen a frame by stretching only its middle columns
hstretch() { local w h; read -r w h < <(magick identify -format '%w %h\n' "$1")
  magick \( "$1" -crop ${4}x${h}+0+0 +repage \) \( "$1" -crop $((w-$4-$5))x${h}+$4+0 +repage -filter point -resize $(($3-$4-$5))x${h}! \) \
    \( "$1" -crop ${5}x${h}+$((w-$5))+0 +repage \) +append PNG32:"$PNG/$2.png"; }
x2() { magick "$1" -filter point -resize 200% PNG32:"$PNG/$2.png"; } # soft glows only
# frames in one strip: common frame size, each frame bottom-centred
strip() { local out=$1; shift; local w=0 h=0
  for f in "$@"; do read fw fh < <(magick identify -format '%w %h\n' "$f"); ((fw > w)) && w=$fw; ((fh > h)) && h=$fh; done
  local i=0; for f in "$@"; do magick "$f" -background none -gravity south -extent ${w}x${h} PNG32:$GEN/fr_$i.png; i=$((i+1)); done
  magick $(for ((k=0; k<i; k++)); do echo $GEN/fr_$k.png; done) -background none +append PNG32:"$PNG/$out.png"; }
NAME=TimeCraft; ID=726310010; TITLE="TimeCraft"
# ground (v0.6.14, owner: the stacked meadow and underground strips looked glued): one picture per
# world from grass to below the screen's bottom (tools/cut_ground.py), drawn as two layers that meet
# exactly: the meadow part (ground line at screen 386, carries the home) down to screen 438, the
# rest as the underground. Neither moves with the wrist, so they always meet.
# ground <picture> <out name prefix> <out suffix> <ground row> -> <prefix>_mea_<s>, <prefix>_und_<s>
ground() { local R=$((52 + $4)) H; H=$(magick identify -format '%h' "$1")
  magick "$1" -crop x$R+0+0 +repage PNG32:"$PNG/${2}_mea_$3.png"
  magick "$1" -crop x$((H - R > 82 ? 82 : H - R))+0+$R +repage PNG32:"$PNG/${2}_und_$3.png" # (no rows below the screen)
  local UH=$((H - R)); if [ $UH -lt 82 ]; then # a row or three short at the rounded bottom: its last row repeated
    magick "$PNG/${2}_und_$3.png" \( +clone -gravity south -crop x1+0+0 +repage -scale 100%x$((82 - UH))00% \) -append +repage PNG32:"$PNG/${2}_und_$3.png"; fi; }
gr() { python3 -I -c "import json;print(json.load(open('art/sprites/worlds/$1/meta.json'))['ground_row'])"; }
# scene layers (the plains): its ground lands at the layout's ground line as drawn (no offset):
# rows added above or cut so its ground row is the plains' 14
PG=$(gr plains)
# night (v0.6.21, owner): by default no night copies of the landscape, the face lays a dark blue
# veil over it at night (the home, hero and pet keep their night pictures); TC_NIGHT=images builds
# the landscape's night copies as before (tools/night_grade.py)
NIGHT=${TC_NIGHT:-veil}
PHASES="day:d night:n"; [ $NIGHT = veil ] && PHASES="day:d"
for t in $PHASES; do
  d=${t%%:*}; s=${t##*:}
  for l in mountains:mtn forest:for; do
    if [ $s = n ]; then python3 -I tools/night_grade.py $SP/bg_day/${l%%:*}.png $GEN/ng.png far; xi $GEN/ng.png l_${l##*:}_$s
    else x1 $SP/bg_$d/${l%%:*}.png l_${l##*:}_$s; fi; done
  # mountains: keep the top 150 px (reaches well below the forest's gaps; the rest is hidden anyway)
  M=$PNG/l_mtn_$s.png; magick $M -crop x150+0+0 +repage PNG32:$M
  magick art/sprites/worlds/plains/ground_$s.png -background none -gravity north -splice 0x$((14 - PG > 0 ? 14 - PG : 0)) -crop x+0+$((PG - 14 > 0 ? PG - 14 : 0)) +repage PNG32:$GEN/plains_ground_$s.png
  ground $GEN/plains_ground_$s.png l $s 14
done
# the home at night: the same drawing tinted, windows and lantern lit (tools/night_grade.py)
x1 $SP/chars/cabin_d.png cabin_d
python3 -I tools/night_grade.py $SP/chars/cabin_d.png $PNG/cabin_n.png home; xi $PNG/cabin_n.png cabin_n
# world backdrops (art/sprites/worlds, cut by tools/cut_worlds.py): w_<world>_<layer>_<d|n>, the same four
# layers as the plains; the second underground strip reuses the world's underground (no flipped copy:
# saves ~20 KB a world, ADR 0007); worlds.lua: order + ground-line offset of each meadow
WORLDS="forest mine lush snow jungle desert ocean cherry never endless"
{ echo "return { order = { 'plains',"; for w in $WORLDS; do echo "  '$w',"; done; echo "  },"
  echo "  plains_sparkles = $(python3 -I -c "
import json
m = json.load(open('art/sprites/worlds/plains/meta.json'))
print('{ ' + ', '.join('{ %d, %d }' % (x - 11, 372 + y + max(0, 14 - m['ground_row']) - max(0, m['ground_row'] - 14)) for x, y in m['ground_gems']) + ' }')"),"
  for w in $WORLDS; do
    # underground (a cave backdrop) has no night: day layers only
    # (under water likewise; space is always night: night layers only)
    SKYK=$(python3 -I -c "import json;print(json.load(open('art/sprites/worlds/$w/meta.json')).get('sky'))")
    NS="d n"; [ $NIGHT = veil ] && NS=d; case $SKYK in cave|water) NS=d;; space) NS=n;; esac
    # lossless size cut (ADR 0007): only the rows of the mountains and of the backdrop that some
    # wrist tilt can reveal between the bands (tools/world_crop.py)
    FAR=$(python3 -I -c "import json;print(1 if json.load(open('art/sprites/worlds/$w/meta.json')).get('far_off') else 0)")
    # (under water: no mountains or forest, the backdrop shows down to the ground)
    if [ -f art/sprites/worlds/$w/mountains_d.png ]; then read MH BH < <(python3 -I tools/world_crop.py art/sprites/worlds/$w $FAR); else MH=0 BH=390; fi
    for s in $NS; do
      ground art/sprites/worlds/$w/ground_$s.png w_$w $s $(gr $w)
      [ $MH -gt 0 ] || continue
      # night = the day drawing tinted (v0.6.14: nothing jumps between day and night); space has
      # only its own night drawing
      for l in mountains:mtn forest:for; do
        if [ $s = n ] && [ -f art/sprites/worlds/$w/${l%%:*}_d.png ]; then python3 -I tools/night_grade.py art/sprites/worlds/$w/${l%%:*}_d.png $GEN/ng.png far; xi $GEN/ng.png w_${w}_${l##*:}_$s
        else x1 art/sprites/worlds/$w/${l%%:*}_$s.png w_${w}_${l##*:}_$s; fi; done
      M=$PNG/w_${w}_mtn_$s.png; magick $M -crop x$MH+0+0 +repage PNG32:$M
    done
    # own backdrop instead of the sky (underground rock, space; still: screen width) and own home
    [ -f art/sprites/worlds/$w/sky.png ] && magick art/sprites/worlds/$w/sky.png -gravity north -crop 212x$BH+0+0 +repage PNG32:$PNG/w_${w}_sky.png
    [ -f art/sprites/worlds/$w/home.png ] && x1 art/sprites/worlds/$w/home.png w_${w}_home
    echo "  $w = $(python3 -I -c "
import json, os
m = json.load(open('art/sprites/worlds/$w/meta.json'))
d = 'art/sprites/worlds/$w'
f = ['meadow_dy = %d' % (14 - m['ground_row'])]
if os.path.exists(d + '/sky.png'): f.append('sky = %r' % m['sky'])
if os.path.exists(d + '/home.png'): f.append('home = true')
if m.get('far_off'): f.append('far_off = true')
# glints on the ground picture's minerals, to screen coordinates (picture top at 372 + meadow_dy)
f.append('sparkles = { ' + ', '.join('{ %d, %d }' % (x - 11, 386 - m['ground_row'] + y) for x, y in m.get('ground_gems', [])) + ' }')
print('{ ' + ', '.join(f) + ' }')"),"
  done; echo "}"; } > $GEN/worlds.lua
# appearance slots: hero_<outfit>_idle (idle, idle, hop), pet_<catalog pet id> (sit, wag, jump, sleep)
# the watchface hero (v0.6.10): the game's hero in his armour, at his own pixels (wf_ bands)
for n in helmet chestplate leggings boots; do x1 $SP/hero/wf_band_$n.png wf_band_$n
  python3 -I tools/night_grade.py $SP/hero/wf_band_$n.png $PNG/wfn_band_$n.png char; xi $PNG/wfn_band_$n.png wfn_band_$n; done # his night tint
# world life (v0.6.14): moving things of the worlds (art/sprites/v08/fx, from art/source/v08/fx.png)
for n in isle_s isle_m isle_l dragon planet_blue planet_moon lava_drop liana_l liana_m liana_s shade fish_a fish_b squid bubble bubble_s; do
  xi art/sprites/v08/fx/$n.png $n; done
# world badges (world screen, hub tile): from the full-set icons
for b in plains:plains forest:forest mine:mine lush:lush snow:snow jungle:jungle desert:desert ocean:ocean cherry:cherry never:nether endless:end; do
  x1 $SP/v06/icons/badge.${b##*:}.png badge_${b%%:*}; done
strip pet_wolf_white $SP/chars/dog_sit.png $SP/chars/dog_wag.png $SP/chars/dog_jump.png $SP/chars/dog_sleep.png
python3 -I tools/night_grade.py $PNG/pet_wolf_white.png $PNG/pet_wolf_white_n.png char; xi $PNG/pet_wolf_white_n.png pet_wolf_white_n
# clock digits: fixed cells, bottom-centred; night minutes = wood digits lit warmer
cell() { magick "$1" -background none -gravity south -extent 50x64 PNG32:"$2"; }
for d in 0 1 2 3 4 5 6 7 8 9; do
  cell $SP/digits/stone_$d.png $GEN/s$d.png; cell $SP/digits/wood_$d.png $GEN/w$d.png
  magick $GEN/w$d.png -modulate 116,118,103 PNG32:$GEN/g$d.png
done
for k in s:stone w:wood g:glow; do magick $GEN/${k%%:*}{0,1,2,3,4,5,6,7,8,9}.png -background none +append PNG32:$PNG/dig_${k##*:}.png; done
# UI
hstretch $SP/ui/plaque.png plaque 200 24 24; # emerald badge in three parts (left with the gem, stretchable middle, right end): its width follows the number
magick $SP/ui/badge.png -crop 31x+0+0 +repage PNG32:$PNG/badge_l.png
magick $SP/ui/badge.png -gravity east -crop 14x+0+0 +repage PNG32:$PNG/badge_r.png
BW=$(magick identify -format %w $SP/ui/badge.png)
magick $SP/ui/badge.png -crop $((BW-45))x+31+0 +repage -filter point -resize 120x\! PNG32:$PNG/badge_m.png
# game icons: one strip of 44 px cells in app/lua/app/content/mine_blocks.lua `icons` order
# (blocks, workshop items, the emerald, hand, tools by tier); crack frames; hub icons
ICONS=$(lua5.4 -e "package.path='app/lua/?.lua;'..package.path for _, id in ipairs(require('app.content.mine_blocks').icons) do print(id) end")
for id in $ICONS; do
  src=""
  for c in $SP/mine/$id.png $SP/mine/tool_$id.png $SP/workshop/$id.png $SP/hero/$id.png; do [ -f $c ] && { src=$c; break; }; done
  [ $id = wallet ] && src=$SP/workshop/gem.png
  [ -n "$src" ] || { echo "missing icon: $id" >&2; exit 1; }
  # hand and tools smaller, smoothly downscaled (owner v0.6.14: "as if shrunk in Photoshop"):
  # at most 32 px, so they sit inside the cell above the durability bar
  case $id in hand|*_pickaxe|*_axe|*_shovel|*_sword|*_hoe) magick $src -filter Mitchell -resize '32x32>' -background none -gravity center -extent 44x44 PNG32:$GEN/ic_$id.png ;;
  *) magick $src -background none -gravity center -extent 44x44 PNG32:$GEN/ic_$id.png ;; esac
done
magick $(for id in $ICONS; do echo $GEN/ic_$id.png; done) -background none +append PNG32:$PNG/icons.png
# the digging scene (owner v0.6.17): the hero's torso without the front arm, the arm and every
# tool turned for each swing pose (tools/swing_frames.py; poses and pivots in $GEN/swing.lua)
SWT=$(for id in $ICONS; do case $id in *_pickaxe|*_shovel|*_axe) echo $id;; esac; done)
python3 -I tools/swing_frames.py $SP/hero/wf_band_chestplate.png $GEN $GEN/sw $GEN/swing.lua $SWT
xi $GEN/sw/dg_band_chestplate.png dg_band_chestplate
for p in rest mid up hit; do xi $GEN/sw/dg_arm_$p.png dg_arm_$p; x1 $GEN/sw/dg_tool_$p.png dg_tool_$p; done
# the same strip at half size (22 px cells: a recipe's ingredients in the workshop list)
if [ -f $SP/icons_s.png ]; then x1 $SP/icons_s.png icons_s; else magick $PNG/icons.png -filter box -resize 50% PNG32:$PNG/icons_s.png; fi
# player names of the icons (workshop list), PL as the face's locale
python3 -I tools/item_names.py $GEN $ICONS
x1 $SP/fx/crack.png crack
x1 $SP/mine/icon_rest.png icon_rest
# hero screen: XP orb, big hero + armour layer strips; the repair tab icon; the repair arrow
x1 $SP/hero/xp_orb.png xp_orb; for n in helmet chestplate leggings boots; do x1 $SP/hero/hero_band_$n.png hero_band_$n; done
x1 $SP/hdr/hdr_repair.png hdr_repair
magick $SP/fx/arrow_l.png -flop PNG32:$PNG/arrow_r.png
for n in btn btn_p btn_break calendar batt_f batt_l feet heart_f heart_e sun moon star; do x1 $SP/ui/$n.png $n; done
x1 $SP/ui/cloud_a.png cloud; x1 $SP/ui/cloud_b.png cloud2
x1 $SP/ui/lantern_on.png lantern_r; magick $SP/ui/lantern_on.png -flop PNG32:$PNG/lantern_l.png
x2 $SP/fx/glow_warm_24.png glow_w; x2 $SP/fx/glow_warm_40.png glow_w40; x2 $SP/fx/glow_moon_48.png glow_m
# crystal glint (v0.6.12): the full-set sparkle, small, medium, large in one strip
magick $SP/v06/fx/sparkle_2.png $SP/v06/fx/sparkle_0.png $SP/v06/fx/sparkle_1.png -background none +append PNG32:$PNG/glint.png; for n in smoke_s smoke_m smoke_l; do x1 $SP/fx/$n.png $n; done; x1 $SP/fx/firefly.png firefly
# two font sizes (owner pick B, OFL, art/font/ttf), each at its pixel grid: small Jersey 10 18.67 pt x1 (caps 10 px:
# counts, messages, watchface date/steps), big Jersey 20 34 pt x1 (caps 20 px: GRAJ, titles, buttons, menu)
F=art/font/ttf/Jersey20-Regular.ttf
python3 -I tools/ttf2sprites.py art/font/ttf/Jersey10-Regular.ttf 18.6667 1 font $GEN FFF8EC 1A1410 >/dev/null; x1 $GEN/font.png font
python3 -I tools/ttf2sprites.py $F 34 1 font_big $GEN FFF8EC 1A1410 >/dev/null; x1 $GEN/font_big.png font_big # near-black shadow like the menu text (owner v0.6.19)
# the small, narrow font for longer fine texts (v0.6.12, owner): Geist Pixel Square (OFL,
# art/font/ttf) at its own grid, one font pixel = one screen pixel, next to the two Jersey sets
python3 -I tools/pango2atlas.py 'Geist Pixel Square' 17.142857 font_xs $GEN >/dev/null; x1 $GEN/font_xs.png font_xs
# UI kit frames and glyphs, drawn at their final sizes (tools/ui_kit.py, app/content/ui_frames.lua)
python3 -I tools/ui_kit.py $PNG --lua app/lua/app/content/ui_frames.lua
# UI icons from the full-set sheet (ui.* at the AI's own pixels)
# (hub tiles: ui_*; section headers and tabs: h_*, from hdr.<n>.png when the sprite set has a
# header-size drawing, else the same icon)
# hub tiles (owner v0.6.14: bigger icons; v0.6.15: doubled was too big): small drawings at
# 1.5x, made as nearest-neighbour 3x then a smooth (Mitchell) half, like a photo editor would
xtile() { local w; w=$(magick identify -format '%w' "$1"); if [ $w -lt 34 ]; then magick "$1" -filter point -resize 300% -filter Mitchell -resize 50% +dither -colors 255 PNG32:"$PNG/$2.png"; else x1 "$1" "$2"; fi; }
for n in pickaxe workshop chest; do xtile $SP/v06/icons/ui.$n.png ui_$n; done
x1 $SP/v06/icons/ui.lock.png ui_lock
xtile $SP/v06/icons/face.default.png ui_face
for n in home pickaxe workshop chest face; do
  f=$SP/v06/icons/hdr.$n.png; [ -f $f ] || f=$SP/v06/icons/ui.$n.png; [ $n = face ] && [ ! -f $SP/v06/icons/hdr.face.png ] && f=$SP/v06/icons/face.default.png
  x1 $f h_$n
done
# lossless width cut (ADR 0008): a layer shifts at most half its tilt value each way, so only
# screen width + |tilt| columns (centred, as the watchface centres the layer) can ever show
lua5.4 -e "for _, l in ipairs(dofile('app/lua/app/content/layout_classic.lua').layers) do print(l[1], 212 + math.abs(l[3])) end" |
while read key need; do
  for f in $PNG/l_${key}_?.png $PNG/w_*_${key}_?.png; do
    [ -f "$f" ] || continue
    w=$(magick identify -format %w "$f")
    [ $w -gt $need ] || continue
    # left cut = what the face's centring (Lua floor division) hid before minus what it hides now
    left=$(( (w - 212 + 1) / 2 - (need - 212 + 1) / 2 ))
    magick "$f" -crop ${need}x+${left}+0 +repage PNG32:"$f"
  done
done
# packaged images + size table for the Lua layout
{
  echo "-- GENERATED by app/build.sh: packaged image sizes (pixels)"
  echo "return {"
  for f in $PNG/*.png; do
    n=$(basename "$f" .png)
    magick "$f" -dither None -colors 255 PNG32:"$f" # I8 palette: the format verified on the band
    # badge parts: plain I8 (the RLE badge was not drawn on the band in v0.3.3-0.3.5, cause unknown);
    # mine strips are drawn up to 24 times through clips, plain I8 avoids re-decoding RLE per cell
    # (v0.6.17 made the icon strip RLE; on the band the pixel-font letters then broke up: back to plain)
    # otherwise the smaller of RLE and plain (ADR 0008)
    # pixel fonts: plain I8 (v0.6.21: as I4 RLE their letters broke up on the band; I4 packs two
    # pixels a byte and the glyph windows start at odd atlas columns)
    case $n in font|font_big|font_xs) $T img "$f" "$OUT/$n.bin" --i8 >/dev/null ;; *) $T img "$f" "$OUT/$n.bin" >/dev/null ;; esac
    case $n in badge_l|badge_m|badge_r|icons|crack|font|font_big|font_xs) ;; *)
      $T img "$f" "$OUT/$n.rle" --rle >/dev/null
      if [ $(stat -c%s "$OUT/$n.rle") -lt $(stat -c%s "$OUT/$n.bin") ]; then mv "$OUT/$n.rle" "$OUT/$n.bin"; else rm "$OUT/$n.rle"; fi ;;
    esac
    echo "  $n = { $(magick identify -format '%w, %h' "$f") },"
  done
  echo "}"
} > $GEN/assets.lua
M=app/lua/app
lua5.4 tools/bundle.lua $OUT/main.lua app/lua/main.lua \
  app.platform=$M/platform.lua app.domain.clock=$M/domain/clock.lua \
  app.content.locale_pl=$M/content/locale_pl.lua app.content.locale_en=$M/content/locale_en.lua \
  app.domain.appearance=$M/domain/appearance.lua app.content.assets=$GEN/assets.lua app.content.layout=$M/content/layout_$VARIANT.lua \
  app.content.font=$GEN/font.lua app.content.font_big=$GEN/font_big.lua app.content.hero_bands=$SP/hero/hero_bands.lua app.content.worlds=$GEN/worlds.lua app.content.font_xs=$GEN/font_xs.lua app.content.ui_frames=app/lua/app/content/ui_frames.lua app.content.names_pl=$GEN/names_pl.lua app.content.world_list=$M/content/world_list.lua app.content.wf_bands=$SP/hero/wf_bands.lua app.content.swing=$GEN/swing.lua \
  app.ui.pixeltext=$M/ui/pixeltext.lua app.ui.watchface=$M/ui/watchface.lua \
  app.content.mine_blocks=$M/content/mine_blocks.lua app.domain.mine=$M/domain/mine.lua app.domain.gate=$M/domain/gate.lua \
  app.domain.save=$M/domain/save.lua app.domain.game=$M/domain/game.lua app.domain.workshop=$M/domain/workshop.lua app.ui.widgets=$M/ui/widgets.lua app.ui.workshop=$M/ui/workshop.lua \
  app.ui.hero=$M/ui/hero.lua app.ui.hero_figure=$M/ui/hero_figure.lua app.ui.worlds=$M/ui/worlds.lua app.ui.game=$M/ui/game.lua
# the package carries only what it must (ADR 0008): comments and indentation out of the bundle
# (tests, renders and the simulator run this stripped bundle), and no image the code never names
python3 -I tools/strip_lua.py $OUT/main.lua
python3 -I tools/asset_lint.py $OUT
lua5.4 tests/clock_test.lua
lua5.4 tests/appearance_test.lua
lua5.4 tests/game_test.lua
lua5.4 tests/face_smoke.lua $OUT/main.lua
lua5.4 tests/sim_smoke.lua $OUT/main.lua
lua5.4 tests/int32_lint.lua $OUT/main.lua
for r in "day 12 48 320" "dusk 15 36 320" "night 21 37 320" "morning 9 10 320" "hub 12 48 10 hub" "mine 12 48 10 mine" "bag 12 48 10 bag" "rest 12 48 10 rest" "sum 12 48 10 sum" "workshop 12 48 10 workshop" "craft 12 48 10 craft" "repair 12 48 10 repair" "hero 12 48 10 hero" "picker 12 48 10 picker" "bag2 12 48 10 bag2" "facerest 12 48 320 facerest" "worlds 12 48 10 worlds"; do
  set -- $r
  lua5.4 tests/face_render.lua $OUT/main.lua $B/$1.txt $2 $3 $4 ${5:--} ${6:-}
  $T render $B/$1.txt $PNG $B/render_$1.png
done
python3 -I sim/web/build_sim.py $B >/dev/null
mkdir -p $DIST
$T pack $OUT $B/render_day.png "$DIST/${NAME}_${VER}.face" --id $ID --title "$TITLE" >/dev/null
cp "$DIST/${NAME}_${VER}.face" "$DIST/${NAME}_${VER}.bin"
echo "$DIST/${NAME}_${VER}.face $(stat -c %s $DIST/${NAME}_${VER}.face) bytes"
# size budget (ADR 0007): the whole face must stay under 3.5 MB
python3 -I tools/size_budget.py "$DIST/${NAME}_${VER}.face" $OUT
