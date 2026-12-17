#!/usr/bin/env bash
# Backup probe: a test face and a test quick app for docs/research/phone-backup-routes.md.
# Node is unpacked in tmp/node (nodejs.org LTS) and aiot-toolkit is installed in tmp/qa_build.
set -euo pipefail
cd "$(dirname "$0")/../.."
B=tmp/backup_probe; Q=tmp/qa_build
rm -rf "$B"; mkdir -p "$B/lua" dist
cargo build -q --release -p tc
cp experiments/backup_probe/main.lua "$B/lua/main.lua"
echo 'RESTORE-FROM-PACKAGE-OK' > "$B/lua/restore.txt"
magick -size 212x520 xc:'#1D1828' -fill white -font art/font/ttf/Jersey20-Regular.ttf \
  -pointsize 25 -gravity center -annotate +0+0 'BACKUP TEST' PNG32:"$B/preview.png"
target/release/tc pack "$B/lua" "$B/preview.png" dist/TimeCraft_Backup_Test_0.1.face --id 726310990 --title 'TC BACKUP TEST'
rm -rf "$Q/src"; cp -r experiments/backup_probe/quickapp/src "$Q/"
(cd "$Q" && PATH="$PWD/../node/bin:$PATH" npx aiot build >/dev/null)
cp "$Q"/dist/com.timecraft.backupprobe.debug.*.rpk dist/TimeCraft_Backup_Test_0.1.rpk
ls -l dist/TimeCraft_Backup_Test_0.1.*
