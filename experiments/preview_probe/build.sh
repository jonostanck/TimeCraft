#!/usr/bin/env bash
# Three identical PNG-asset faces with distinct experimental package-preview encodings.
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH="$PWD/tools/bin:$PATH"
B=tmp/app_build_png_optimized
TC_ASSETS=png TC_BUILD="$B" TC_DIST=tmp/png_optimized_dist app/build.sh classic
PREVIEW="$B/gen/preview_palette.png"
magick "$B/render_day.png" +dither -colors 256 PNG32:"$PREVIEW"
T=target/release/tc
$T pack "$B/lua" "$PREVIEW" dist/TimeCraft_Preview_A.face --id 726310993 --title 'TC PREVIEW A' --preview-indexed
$T pack "$B/lua" "$PREVIEW" dist/TimeCraft_Preview_B.face --id 726310994 --title 'TC PREVIEW B' --preview-rle-bgra
$T pack "$B/lua" "$PREVIEW" dist/TimeCraft_Preview_C.face --id 726310995 --title 'TC PREVIEW C' --compressed-preview
