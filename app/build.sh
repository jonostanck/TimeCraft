#!/usr/bin/env bash
# Independent placeholder build based on TimeCraft v0.6.24.
set -euo pipefail
cd "$(dirname "$0")/.."
PY=python3; [ -x .venv/bin/python ] && PY=.venv/bin/python # .venv: zopfli for the lossless PNG packing (pip install zopfli)
export PATH="$PWD/tools/bin:$PATH"
VARIANT=${1:-classic}
if [ "$VARIANT" != classic ] || [ "$#" -gt 1 ]; then echo 'Usage: app/build.sh [classic]' >&2; exit 1; fi
VER=$(grep -oP "VERSION = '\K[^']+" app/lua/main.lua)
cargo build -q --release -p tc
T=target/release/tc
B=${TC_BUILD:-tmp/app_build_$VARIANT}; PNG=$B/png; OUT=$B/lua; GEN=$B/gen
# Build outputs are disposable, but a custom directory must be under tmp/.
python3 -I - "$B" <<'PYCODE'
import pathlib, sys
root = pathlib.Path('tmp').resolve()
build = pathlib.Path(sys.argv[1]).resolve()
if root not in build.parents:
    sys.exit('TC_BUILD must be a directory inside tmp/')
PYCODE
rm -rf -- "$B"
mkdir -p "$PNG" "$OUT" "$GEN"
DIST=${TC_DIST:-dist}
ASSET_FORMAT=${TC_ASSETS:-png}
case "$ASSET_FORMAT" in
  bin) NAME=TimeCraft_TabulaRasa; ID=726310010; SAVE_PREFIX=timecraft; TITLE=TimeCraft ;;
  png) NAME=TimeCraft_PNG_Test; ID=726310992; SAVE_PREFIX=timecraft_png_test; TITLE='TC PNG TEST' ;;
  *) echo 'TC_ASSETS must be bin or png' >&2; exit 1 ;;
esac
PREVIEW_MODE=${TC_PREVIEW:-}
if [ -z "$PREVIEW_MODE" ]; then
  if [ "$ASSET_FORMAT" = png ]; then PREVIEW_MODE=small; else PREVIEW_MODE=raw; fi
fi
if [ "$ASSET_FORMAT" = png ] && [ "$PREVIEW_MODE" = small ]; then
  NAME=TimeCraft_PNG_Compact; ID=726310998; TITLE='TC PNG COMPACT'
fi
echo "return { image_extension = '.$ASSET_FORMAT', save_prefix = '$SAVE_PREFIX'}" > "$GEN/build_variant.lua"
cp app/placeholders/swing.lua "$GEN/"
python3 -I tools/placeholders.py app/placeholders/assets.lua "$PNG"
# AKADEMIA art (GPT package v6, art/source/academy): strips, frames, the clock hands, the lexicon
python3 -I tools/academy_art.py art/source/academy "$PNG" "$GEN/academy_index.lua" "$GEN/academy_words.lua"
# date: only the characters it can show (the PL and EN short weekday and month names, digits, ", ")
DATE_CHARS=$(lua5.4 -e "local s = {} for _, l in ipairs { 'pl', 'en' } do local t = dofile('app/lua/app/content/locale_' .. l .. '.lua')
  for _, k in ipairs { 'weekday_short', 'month_short' } do for _, w in ipairs(t[k]) do for _, c in utf8.codes(w) do s[utf8.char(c)] = true end end end end
  for c in ('0123456789, '):gmatch('.') do s[c] = true end local o = {} for c in pairs(s) do o[#o + 1] = c end table.sort(o) io.write(table.concat(o))")
python3 -I tools/ttf2sprites.py --aa --chars="$DATE_CHARS" art/font/ttf/Cantarell-Medium.otf 20 1 font_date "$GEN" FFFFFF >/dev/null
$T quant "$GEN/font_date.png" "$GEN/font_date.png" --quality 70-88 >/dev/null # smooth edges: lossy like the art
# steps: Jersey 20 at 3/4 of its grid (caps 16 px, as tall as the feet icon), plain white, no shadow (owner v0.7.0)
python3 -I tools/ttf2sprites.py --chars=0123456789 art/font/ttf/Jersey20-Regular.ttf 25.5 1 font_steps "$GEN" FFFFFF none >/dev/null
cp "$GEN"/font{_date,_steps}.png "$PNG/"
ICONS=$(lua5.4 -e "package.path='app/lua/?.lua;'..package.path for _, id in ipairs(require('app.content.mine_blocks').icons) do print(id) end")
python3 -I tools/item_names.py "$GEN" $ICONS
# the Jersey fonts carry every capital the package's texts show (locale, cities, item names): a new language's
# letters come in by themselves
TEXT_CHARS=$(lua5.4 tools/text_strings.lua app/lua/app/content/locale_pl.lua app/lua/app/content/places.lua app/lua/app/content/money.lua "$GEN/names_pl.lua" app/lua/app/content/academy_pl.lua "$GEN/academy_words.lua" |
  python3 -I tools/font_chars.py art/font/ttf/Jersey10-Regular.ttf "$GEN/upper.lua")
python3 -I tools/ttf2sprites.py --chars="$TEXT_CHARS" art/font/ttf/Jersey10-Regular.ttf 18.6667 1 font "$GEN" FFF8EC 1A1410 >/dev/null
# small letters only where LITERY shows them: the letter asked (34) and the answers (22) (owner 2026-12-19:
# a capital and its small letter, not the same letter twice)
LOWER="abcdefghijklmnopqrstuvwxyząćęłńóśźż"
python3 -I tools/ttf2sprites.py --chars="$TEXT_CHARS$LOWER" art/font/ttf/Jersey20-Regular.ttf 34 1 font_big "$GEN" FFF8EC 1A1410 >/dev/null
cp "$GEN"/font{,_big}.png "$PNG/"
# AKADEMIA: Jersey 20 at the package boards' sizes (labels 19, questions and answers 22, titles and level
# numbers 27; DALEJ and padlock numbers gold 16)
for s in 19 22 27; do
  python3 -I tools/ttf2sprites.py --chars="$TEXT_CHARS$([ $s = 22 ] && echo "$LOWER")" art/font/ttf/Jersey20-Regular.ttf $s 1 a_font$s "$GEN" FFF8EC 1A1410 >/dev/null
done
python3 -I tools/ttf2sprites.py --track=1 --chars="DALEJ0123456789" art/font/ttf/Jersey20-Regular.ttf 16 1 a_font16g "$GEN" F9D985 1A1410 >/dev/null
# (small white: the calendar card, the games' counters; gold 18 / 27: the part of the day, the skill games'
# goals and end; light green: the end's numbers;
# brown: the coins' values; dark brown: the clock's 1-12 in Jersey 20)
CAPS="ABCDEFGHIJKLMNOPQRSTUVWXYZĄĆĘŁŃÓŚŹŻ0123456789 +-:/!?."
python3 -I tools/ttf2sprites.py --track=1 --chars="$CAPS" art/font/ttf/Jersey20-Regular.ttf 16 1 a_font16 "$GEN" FFF8EC 1A1410 >/dev/null
python3 -I tools/ttf2sprites.py --track=1 --chars="$CAPS" art/font/ttf/Jersey20-Regular.ttf 18 1 a_font18g "$GEN" F9D985 1A1410 >/dev/null
python3 -I tools/ttf2sprites.py --chars="$CAPS" art/font/ttf/Jersey20-Regular.ttf 27 1 a_font27g "$GEN" F9D985 1A1410 >/dev/null
python3 -I tools/ttf2sprites.py --chars="0123456789+ MXPS" art/font/ttf/Jersey20-Regular.ttf 22 1 a_font22v "$GEN" D3EAA4 1A1410 >/dev/null
python3 -I tools/ttf2sprites.py --chars="0123456789" art/font/ttf/Jersey20-Regular.ttf 19 1 a_font19b "$GEN" 815522 none >/dev/null
python3 -I tools/ttf2sprites.py --chars="0123456789" art/font/ttf/Jersey20-Regular.ttf 16 1 a_clk "$GEN" 583A2B none >/dev/null
cp "$GEN"/a_font*.png "$GEN"/a_clk.png "$PNG/"
python3 -I tools/compact_placeholder_strips.py "$PNG" "$GEN/compact_strips.lua" "$GEN/compact_dimensions.txt"
LAYERS=$(lua5.4 -e "package.path='app/lua/?.lua;'..package.path for _, f in pairs(require('app.content.layout_$VARIANT').scenes) do
  for _, l in ipairs(f().layers) do print(l[1]) if l.reflect then print(l.reflect) end end end")
python3 -I tools/trim_layers.py "$PNG" "$GEN/trim.lua" "$GEN/compact_dimensions.txt" $LAYERS
declare -A ORIGINAL_WIDTH ORIGINAL_HEIGHT
while read -r n w h; do ORIGINAL_WIDTH[$n]=$w; ORIGINAL_HEIGHT[$n]=$h; done < "$GEN/compact_dimensions.txt"
# packaged images + size table for the Lua layout
{
  echo "-- GENERATED by app/build.sh: packaged image sizes (pixels)"
  echo "return {"
  for f in $PNG/*.png; do
    n=$(basename "$f" .png)
    # LVGL encoding needs a <=255-color palette; direct PNG keeps full source RGBA.
    if [ "$ASSET_FORMAT" = bin ]; then magick "$f" -dither None -colors 255 PNG32:"$f"; fi
    # badge parts: plain I8 (the RLE badge was not drawn on the band in v0.3.3-0.3.5, cause unknown);
    # mine strips are drawn up to 24 times through clips, plain I8 avoids re-decoding RLE per cell
    # (v0.6.17 made the icon strip RLE; on the band the pixel-font letters then broke up: back to plain)
    # otherwise the smaller of RLE and plain (ADR 0008)
    # pixel fonts: plain I8 (v0.6.21: as I4 RLE their letters broke up on the band; I4 packs two
    # pixels a byte and the glyph windows start at odd atlas columns)
    if [ "$ASSET_FORMAT" = png ]; then
      magick "$f" -strip -define png:compression-level=9 PNG32:"$OUT/$n.png"
    else
      case $n in font|font_big|font_date|font_steps|a_font*|a_clk) $T img "$f" "$OUT/$n.bin" --i8 >/dev/null ;; *) $T img "$f" "$OUT/$n.bin" >/dev/null ;; esac
      case $n in badge_l|badge_m|badge_r|icons|crack|font|font_big|font_date|font_steps|a_font*|a_clk) ;; *)
        $T img "$f" "$OUT/$n.rle" --rle >/dev/null
        if [ $(stat -c%s "$OUT/$n.rle") -lt $(stat -c%s "$OUT/$n.bin") ]; then mv "$OUT/$n.rle" "$OUT/$n.bin"; else rm "$OUT/$n.rle"; fi ;;
      esac
    fi
    ox=$(sed -n "s/^  $n = { [0-9]*, [0-9]*\(\(, [0-9]*\)\{1,2\}\) },$/\1/p" app/placeholders/assets.lua) # columns (and rows) cut off its left (and top)
    if [ -n "${ORIGINAL_WIDTH[$n]:-}" ]; then
      echo "  $n = { ${ORIGINAL_WIDTH[$n]}, ${ORIGINAL_HEIGHT[$n]}$ox },"
    else
      echo "  $n = { $(magick identify -format '%w, %h' "$f")$ox },"
    fi
  done
  echo "}"
} > $GEN/assets.lua
if [ "$ASSET_FORMAT" = png ]; then $PY -I tools/optimize_png_lossless.py "$OUT"; fi
python3 -I tools/deduplicate_assets.py "$OUT" "$GEN/asset_aliases.lua" ".$ASSET_FORMAT"
M=app/lua/app
lua5.4 tools/bundle.lua $OUT/main.lua app/lua/main.lua \
  app.platform=$M/platform.lua app.domain.clock=$M/domain/clock.lua \
  app.content.locale_pl=$M/content/locale_pl.lua app.content.asset_aliases=$GEN/asset_aliases.lua app.content.compact_strips=$GEN/compact_strips.lua app.content.build_variant=$GEN/build_variant.lua \
  app.domain.appearance=$M/domain/appearance.lua app.content.assets=$GEN/assets.lua app.content.layout=$M/content/layout_$VARIANT.lua \
  app.content.font=$GEN/font.lua app.content.font_big=$GEN/font_big.lua app.content.hero_bands=art/sprites/hero/hero_bands.lua app.content.font_date=$GEN/font_date.lua app.content.font_steps=$GEN/font_steps.lua app.content.names_pl=$GEN/names_pl.lua app.content.upper=$GEN/upper.lua app.content.trim=$GEN/trim.lua app.content.academy_index=$GEN/academy_index.lua app.content.academy_words=$GEN/academy_words.lua app.content.a_font19=$GEN/a_font19.lua app.content.a_font22=$GEN/a_font22.lua app.content.a_font27=$GEN/a_font27.lua app.content.a_font16g=$GEN/a_font16g.lua app.content.a_font16=$GEN/a_font16.lua app.content.a_font18g=$GEN/a_font18g.lua app.content.a_font19b=$GEN/a_font19b.lua app.content.a_font27g=$GEN/a_font27g.lua app.content.a_font22v=$GEN/a_font22v.lua app.ui.arcade=$M/ui/arcade.lua app.domain.arcade=$M/domain/arcade.lua app.content.a_clk=$GEN/a_clk.lua app.content.academy_pl=$M/content/academy_pl.lua app.domain.academy=$M/domain/academy.lua app.ui.academy=$M/ui/academy.lua app.content.rules=$M/content/rules.lua app.content.places=$M/content/places.lua app.content.money=$M/content/money.lua app.content.wf_bands=art/sprites/hero/wf_bands.lua app.content.face_bands=art/sprites/hero/face_bands.lua app.content.swing=$GEN/swing.lua \
  app.ui.pixeltext=$M/ui/pixeltext.lua app.ui.watchface=$M/ui/watchface.lua \
  app.content.mine_blocks=$M/content/mine_blocks.lua app.domain.mine=$M/domain/mine.lua app.domain.gate=$M/domain/gate.lua \
  app.domain.save=$M/domain/save.lua app.domain.game=$M/domain/game.lua app.domain.workshop=$M/domain/workshop.lua app.ui.widgets=$M/ui/widgets.lua app.ui.workshop=$M/ui/workshop.lua \
  app.ui.hero=$M/ui/hero.lua app.ui.hero_figure=$M/ui/hero_figure.lua app.ui.worlds=$M/ui/worlds.lua app.ui.parent=$M/ui/parent.lua app.domain.parent=$M/domain/parent.lua app.ui.game=$M/ui/game.lua
# the package carries only what it must (ADR 0008): comments and indentation out of the bundle
# (tests, renders and the simulator run this stripped bundle), and no image the code never names
python3 -I tools/strip_lua.py $OUT/main.lua
# luavgl calls that crash the whole band process (luavgl issues #90-#93; docs/research/band10-platform.md)
if grep -nE 'repeat_count|:Anim[({]|lvgl\.Anim|get_parent|get_screen' $OUT/main.lua; then
  echo 'luavgl calls that crash the band: see docs/research/band10-platform.md' >&2; exit 1
fi
python3 -I tools/asset_lint.py $OUT
lua5.4 tests/clock_test.lua
lua5.4 tests/appearance_test.lua
lua5.4 tests/game_test.lua
lua5.4 tests/face_smoke.lua $OUT/main.lua
lua5.4 tests/sim_smoke.lua $OUT/main.lua
lua5.4 tests/academy_smoke.lua $OUT/main.lua
lua5.4 tests/int32_lint.lua $OUT/main.lua
for r in "day 12 48 320" "dusk 15 36 320" "night 21 37 320" "morning 9 10 320" "hub 12 48 10 hub" "hub2 12 48 10 hub2" "hub3 12 48 10 hub3" "hublock 12 48 10 hublock" "hublock2 12 48 10 hublock2" "mine 12 48 10 mine" "bag 12 48 10 bag" "rest 12 48 10 rest" "restpause 12 48 10 restpause" "restpause2 12 48 10 restpause2" "sum 12 48 10 sum" "workshop 12 48 10 workshop" "craft 12 48 10 craft" "repair 12 48 10 repair" "hero 12 48 10 hero" "picker 12 48 10 picker" "bag2 12 48 10 bag2" "facerest 12 48 320 facerest" "worlds 12 48 10 worlds" "worlds2 12 48 10 worlds2" "daysleep 12 48 320 daysleep" "nightawake 21 37 320 nightawake" "p_pin 12 48 10 p_pin" "p_panel 12 48 10 p_panel" "p_time 12 48 10 p_time" "p_sleep 12 48 10 p_sleep" "p_pause 12 48 10 p_pause" "p_content 12 48 10 p_content" "p_content2 12 48 10 p_content2" "p_progress 12 48 10 p_progress" "p_progress2 12 48 10 p_progress2" "p_account 12 48 10 p_account" "p_continents 12 48 10 p_continents" "p_continents2 12 48 10 p_continents2" "p_agames 12 48 10 p_agames" "ac_list 12 48 10 ac_list" "ac_levels 12 48 10 ac_levels" "ac_count 12 48 10 ac_count_1" "ac_clock 12 48 10 ac_clock_2" "ac_letters 12 48 10 ac_letters_2" "ac_feelings 12 48 10 ac_feelings_1" "ac_memory 12 48 10 ac_memory_2" "ac_logic 12 48 10 ac_logic_2" "ac_nature 12 48 10 ac_nature_1" "ac_done 12 48 10 ac_done"; do
  set -- $r
  lua5.4 tests/face_render.lua $OUT/main.lua $B/$1.txt $2 $3 $4 ${5:--} ${6:-}
  $T render $B/$1.txt $PNG $B/render_$1.png
done
for r in "cave_day 12 48 mine" "cave_night 21 37 mine" "snow_day 12 48 snow" "snow_night 21 37 snow" "jungle_day 12 48 jungle" \
         "jungle_night 21 37 jungle" "desert_day 12 48 desert" "desert_night 21 37 desert" "ocean_day 12 48 ocean" "ocean_night 21 37 ocean" "cherry_day 12 48 cherry" "cherry_night 21 37 cherry" "never_day 12 48 never" "never_night 21 37 never" "endless_day 12 48 endless" "endless_night 21 37 endless" "forest_day 12 48 forest" "forest_night 21 37 forest" "lush_day 12 48 lush" "lush_night 21 37 lush"; do # other worlds
  set -- $r
  TC_BIOME=$4 lua5.4 tests/face_render.lua $OUT/main.lua $B/$1.txt $2 $3 320 -
  $T render $B/$1.txt $PNG $B/render_$1.png
done
# the band's drawing per world (estimate; fails on a big picture that changes while shown)
lua5.4 tests/redraw_cost.lua $B/lua/main.lua > $B/redraw_cost.txt || { cat $B/redraw_cost.txt; exit 1; }
# nothing of the game's screens in the band screen's rounded-off corners (owner 2026-12-17)
python3 -I tools/screen_shape.py $GEN/assets.lua $B/{hub,hub2,hub3,hublock,hublock2,mine,bag,bag2,workshop,craft,repair,hero,picker,worlds,worlds2,rest,restpause,restpause2,p_pause,p_pin,p_panel,p_time,p_sleep,p_content,p_content2,p_progress,p_progress2,p_account,p_continents,p_continents2}.txt
python3 -I sim/web/build_sim.py $B >/dev/null
mkdir -p $DIST
PREVIEW_FLAG=--compressed-preview
PREVIEW="$GEN/preview.png"
case "$PREVIEW_MODE" in
  compressed) magick "$B/render_day.png" +dither -colors 256 PNG32:"$PREVIEW" ;;
  raw) PREVIEW_FLAG=; PREVIEW="$B/render_day.png" ;;
  small) PREVIEW_FLAG=; PREVIEW="$B/render_day.png" ;;
  *) echo 'TC_PREVIEW must be small, compressed or raw' >&2; exit 1 ;;
esac
# the package carries Lua 5.4.0 bytecode, debug info stripped (owner 2026-12-18; RedBand-GB: ~10x faster to
# load, less memory, no compiling on the band); the tests above ran the same bundle as source
PKG=$B/pkg; rm -rf $PKG; cp -r $OUT $PKG
LUAC=$(tools/lua540.sh)
$LUAC -s -o $PKG/main.lua $OUT/main.lua
${LUAC%luac}lua tests/face_smoke.lua $PKG/main.lua >/dev/null # (the bytecode runs on 5.4.0)
$T pack "$PKG" "$PREVIEW" "$DIST/${NAME}_${VER}.face" --id "$ID" --title "$TITLE" $PREVIEW_FLAG >/dev/null
if [ "$PREVIEW_MODE" = small ]; then
  python3 -I tools/resize_raw_preview.py "$DIST/${NAME}_${VER}.face" 106 260
  $T inspect "$DIST/${NAME}_${VER}.face" >/dev/null
fi
cp "$DIST/${NAME}_${VER}.face" "$DIST/${NAME}_${VER}.bin"
echo "$DIST/${NAME}_${VER}.face $(stat -c %s $DIST/${NAME}_${VER}.face) bytes"
# size budget (ADR 0007): the whole face must stay under 3.5 MB
python3 -I tools/size_budget.py "$DIST/${NAME}_${VER}.face" $PKG $OUT
