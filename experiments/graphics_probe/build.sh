#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH="$PWD/tools/bin:$PATH"
B=tmp/graphics_probe
mkdir -p "$B/lua" dist
cargo build -q --release -p tc
cp experiments/graphics_probe/main.lua "$B/lua/main.lua"
# Same 80x48 graphic for the reference BIN and the two transparent PNG variants.
# Left quarter: transparent; middle quarters: opaque red and 50% red; right: opaque cyan.
magick -size 80x48 xc:none +antialias -fill '#ed483a' -draw 'rectangle 20,0 39,47' \
  -fill 'rgba(237,72,58,0.5)' -draw 'rectangle 40,0 59,47' \
  -fill '#3ddbd9' -draw 'rectangle 60,0 79,47' PNG32:"$B/lua/rgba.png"
magick "$B/lua/rgba.png" -filter point -resize 50% PNG32:"$B/lua/small.png"
python3 -I experiments/graphics_probe/palette_png.py "$B/lua/rgba.png" "$B/lua/palette.png"
magick -size 80x48 xc:'#3ddbd9' +antialias -fill '#ed483a' -draw 'rectangle 0,0 39,47' PNG24:"$B/lua/rgb.png"
magick "$B/lua/rgb.png" -quality 85 "$B/lua/photo.jpg"
target/release/tc img "$B/lua/rgba.png" "$B/lua/control.bin" --i8 >/dev/null
# A simple full-screen preview with the original, proven raw-preview packaging.
magick -size 212x520 xc:'#10141b' -fill white -font art/font/ttf/Jersey20-Regular.ttf \
  -pointsize 25 -gravity center -annotate +0+0 'IMAGE TEST' PNG32:"$B/preview.png"
lua5.4 tests/graphics_probe_smoke.lua "$B/lua/main.lua"
target/release/tc pack "$B/lua" "$B/preview.png" "dist/TimeCraft_Image_Test_0.1.face" --id 726310991 --title 'TC IMAGE TEST'
target/release/tc inspect "dist/TimeCraft_Image_Test_0.1.face" > "$B/package.txt"
