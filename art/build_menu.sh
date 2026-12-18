#!/usr/bin/env bash
# Main menu art (owner's GPT package v7, art/source/menu: manifest.json, README.md): tile icons, tile states,
# padlock and dot at their art pixels, drawn 2x; the TIME [watch] CRAFT brand at 1x (its own fine pixels);
# the pager and BACK buttons cut from the package's screen board (menu_pl_1.png, 1x), their contents removed.
# Called by art/build_plains.sh (only when this script or its sources changed).
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/menu O=art/new
x2() { magick "$1" -sample 200% PNG32:"$2"; }
for f in "$C"/icons/[0-9]*_*.png; do n=$(basename "$f" .png); n=${n#*_}; [ "$n" = woods ] && n=chop; x2 "$f" "$O/m_$n.png"; done # (LAS became DRWAL: id chop)
x2 "$C/icons/padlock.png" "$O/m_lock.png"
x2 "$C/icons/notification_dot.png" "$O/m_dot.png"
x2 "$C/tile_normal_1x.png" "$O/f_tile.png"
x2 "$C/tile_pressed_1x.png" "$O/f_tile_on.png"
x2 "$C/tile_locked_1x.png" "$O/f_tile_off.png"
# the brand 80 % (owner: the screen's rounded top cut its ends): the words smaller (smooth type), the watch
# keeps its pixels
T=tmp/menu_art; mkdir -p "$T"
magick "$C/brand_header.png" -crop 176x36+18+24 +repage "$T/b.png"
magick "$T/b.png" -crop 64x36+0+0 +repage -trim +repage -filter Lanczos -resize 80% "$T/time.png"
magick "$T/b.png" -crop 27x36+65+0 +repage -trim +repage "$T/watch.png"
magick "$T/b.png" -crop 84x36+92+0 +repage -trim +repage -filter Lanczos -resize 80% "$T/craft.png"
magick -background none "$T/time.png" -size 3x1 xc:none "$T/watch.png" -size 3x1 xc:none "$T/craft.png" -gravity center +append +repage PNG32:"$O/m_brand.png"
B="$C/menu_pl_1.png"
BG=$(magick "$B" -format '%[pixel:p{2,2}]' info:) # the screen around the buttons: clear
# a button's frame: its left and right ends, the clean column between them repeated (the arrow, caret
# and word gone)
frame() { # x y w h left right out [width]
  local ow=${8:-$3}
  magick "$B" -crop "$3x$4+$1+$2" +repage \( -clone 0 -crop "$5x$4+0+0" \) \( -clone 0 -crop "1x$4+$(($5 - 1))+0" -scale "$((ow - $5 - $6))x$4!" \) \
    \( -clone 0 -crop "$6x$4+$(($3 - $6))+0" \) -delete 0 +append +repage -fuzz 1% -transparent "$BG" PNG32:"$7"
}
frame 134 372 30 30 9 11 "$O/f_pg.png"
# pressed: the frame in the menu tile's pressed greens (art/source/menu tile_pressed), colour for colour
green() { magick "$O/$1.png" -fill '#407C1E' -opaque '#443B55' -fill '#B1DF78' -opaque '#B2A1C0' -fill '#315C1C' \
  -opaque '#51445E' -fill '#68A632' -opaque '#847490' PNG32:"$O/$1_on.png"; }
green f_pg
frame 18 440 176 46 12 12 "$O/f_btn_back_120.png" 120 # narrower than the board: clear of the rounded bottom
green f_btn_back_120 # (pressed: green, as the pager; owner 2026-12-18)
# the glyphs: what differs from the button's fill
glyph() { # x y w h fill out
  magick "$B" -crop "$3x$4+$1+$2" +repage -fuzz 2% -transparent "$5" -trim +repage PNG32:"$6"
}
FILL_PG=$(magick "$B" -format '%[pixel:p{136,386}]' info:)
FILL_BK=$(magick "$B" -format '%[pixel:p{26,463}]' info:)
glyph 144 380 8 14 "$FILL_PG" "$O/g_tri_r.png"
magick "$O/g_tri_r.png" -flop PNG32:"$O/g_tri_l.png"
glyph 34 454 20 20 "$FILL_BK" "$O/g_left.png"
# the loader (owner 2026-12-17): the brand's watch alone, 3x, its hands turning: the watch with its hands
# wiped (the dial colour round the centre, the hour dots kept), and 8 frames of the hands (the minute hand
# a step of 45 degrees a frame, the hour hand still), drawn at the watch's own pixels
magick "$T/b.png" -crop 27x36+65+0 +repage -trim +repage "$T/w.png"
magick "$T/w.png" -fill '#183A43' -draw 'circle 13,17 13,20.6' -sample 300% PNG32:"$O/load_watch.png"
fr=()
for k in 0 1 2 3 4 5 6 7; do
  read -r mx my < <(awk -v k=$k 'BEGIN { a = k * 3.14159265 / 4; printf "%d %d\n", 5 + int(4 * sin(a) + (sin(a) < 0 ? -0.5 : 0.5)), 6 - int(4 * cos(a) + (cos(a) < 0 ? -0.5 : 0.5)) }')
  magick -size 10x13 xc:none +antialias -stroke '#FCF3B7' -strokewidth 1 -draw "line 5,6 3,4" -draw "line 5,6 $mx,$my" \
    -fill '#FCF3B7' -draw 'point 5,6' "$T/h$k.png"
  fr+=("$T/h$k.png")
done
magick "${fr[@]}" +append +repage -sample 300% PNG32:"$O/load_hands.png"
