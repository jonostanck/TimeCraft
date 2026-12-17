#!/usr/bin/env bash
# Section screens art (owner's GPT package v3, art/source/sections: manifest.json, README.md,
# parent-panel-v3.md): the parts each screen uses, at their art pixels, drawn 2x (nearest).
# Called by art/build_plains.sh (only when this script or its sources changed).
set -euo pipefail
cd "$(dirname "$0")/.."
C=art/source/sections/art O=art/new
x2() { magick "$C/$1.png" -sample 200% PNG32:"$O/$2.png"; }
# ŚWIATY: the world badges, the rows (open, current, locked), the window (a locked world or menu tile)
# with its XP bar (the fill a column repeated to its length)
for w in plains forest mine lush snow jungle desert ocean cherry never endless; do x2 badge_$w badge_$w; done
x2 f_row_56 f_row_56; x2 f_row_56_gold f_row_56_gold; x2 f_row_56_locked f_row_56_locked
x2 f_modal f_modal; x2 xp_bar xp_bar; x2 xp_fill_column xp_fill; x2 f_ok f_ok
# the locked thing's window: the same frame 28 art px taller (its flat middle row repeated), so the OK
# button has as much room below it as beside it (owner 2026-12-18)
magick "$C/f_modal.png" \( -clone 0 -crop 94x52+0+0 \) \( -clone 0 -crop 94x1+0+52 -scale 94x29! \) \
  \( -clone 0 -crop 94x52+0+53 \) -delete 0 +repage -append -sample 200% PNG32:"$O/f_window.png"
# the bar's fill: its column repeated across the bar's inside (78 art px), shown through a window as long as the XP
magick "$C/xp_fill_column.png" -scale 78x5! -sample 200% PNG32:"$O/xp_fill.png"
# PRZERWA: the header's hourglass, the rest scene, the time box and its small hourglass
x2 icon_break icon_break; x2 break_scene break_scene; x2 break_box break_box; x2 hourglass_small hourglass_s
# PANEL RODZICA (parent-panel-v3.md): PIN (padlock, keys, dots, ⌫ ✓), the panel's row icons and the section
# headers, rows 64/48/42/38, switches, − + › glyphs, the 17 sections' small icons (TREŚCI, POSTĘPY)
x2 icon_pin icon_pin; x2 f_key f_key; x2 f_key_on f_key_on; x2 pin_dot pin_dot; x2 pin_dot_on pin_dot_on
x2 g_del g_del; x2 g_ok g_ok; x2 g_minus g_minus; x2 g_plus g_plus; x2 g_more g_more
x2 switch_on switch_on; x2 switch_off switch_off
for r in 64 48 48_gold 42 38; do x2 f_row_$r f_row_$r; done
# pressed: the frame in the menu tile's pressed greens (art/source/menu tile_pressed), colour for colour
green() { magick "$O/$1.png" -fill '#407C1E' -opaque '#443B55' -fill '#B1DF78' -opaque '#B2A1C0' -fill '#315C1C' \
  -opaque '#51445E' -fill '#68A632' -opaque '#847490' PNG32:"$O/$1_on.png"; }
for r in 64 56 48 42 38; do green f_row_$r; done # (every tile turns green while held: owner 2026-12-18)
for p in time content progress account; do x2 p_$p p_$p; x2 p_${p}_header p_${p}_h; done
for f in "$C"/mini_*.png; do n=$(basename "$f" .png); m=${n#mini_??_}; [ "$m" = woods ] && m=chop; x2 "$n" "mini_$m"; done # (LAS: DRWAL, id chop)
