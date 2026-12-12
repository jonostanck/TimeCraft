#!/usr/bin/env bash
# Build the hardware probe watchface: dist/TimeCraft_Probe_<ver>.face (+ .bin copy for installers).
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/tools/bin:$PATH" # magick without PNG date chunks: builds never change committed files
VER=$(grep -oP "VERSION = '\K[^']+" probe/app/main.lua)
cargo build -q --release -p tc
TC=target/release/tc
OUT=tmp/probe_build/lua
rm -rf tmp/probe_build && mkdir -p "$OUT"
cp probe/app/main.lua "$OUT/"
S=probe/src
$TC img $S/grass.png "$OUT/grass_i4.bin" --i4
$TC img $S/grass.png "$OUT/grass_x3_i4.bin" --i4 --scale 3
$TC img $S/grass.png "$OUT/grass_x3_rle.bin" --i4 --rle --scale 3
$TC img $S/grass.png "$OUT/grass_x3_i8.bin" --i8 --scale 3
$TC img $S/emerald_strip.png "$OUT/emerald_strip.bin" --scale 3
$TC img $S/glow.png "$OUT/glow.bin" --i8 --rle
$TC img $S/torch.png "$OUT/torch_x1.bin"
$TC img $S/sky.png "$OUT/sky.bin" --rle
$TC img $S/mountains_far.png "$OUT/mountains_far.bin" --rle
$TC img $S/trees_near.png "$OUT/trees_near.bin" --rle
lua5.4 tests/probe_smoke.lua
# preview: night sky with the TimeCraft-green label strip
magick probe/src/sky.png -fill '#478B37' -draw 'rectangle 36,440 176,492' PNG32:tmp/probe_build/preview.png
$TC pack "$OUT" tmp/probe_build/preview.png "dist/TimeCraft_Probe_${VER}.face" --id 726310001 --title "TC PROBE $VER"
cp "dist/TimeCraft_Probe_${VER}.face" "dist/TimeCraft_Probe_${VER}.bin"
$TC inspect "dist/TimeCraft_Probe_${VER}.face"
