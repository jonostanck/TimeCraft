#!/usr/bin/env bash
# Build the face and open the browser simulator (one self-contained HTML file, works offline).
set -euo pipefail
cd "$(dirname "$0")/.."
app/build.sh classic >/dev/null
xdg-open tmp/app_build_classic/simulator.html >/dev/null 2>&1 &
echo "tmp/app_build_classic/simulator.html"
