#!/usr/bin/env bash
# Rebuild all runtime sprites from the AI sheets in art/source/v03 (one style, reference mockup 6).
# Sprites are cut at native screen resolution (no texel upscaling): tools/cutsheet.py.
# Output: art/sprites/<group>/<name>.png (RGBA) + procedural fx in art/sprites/fx.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/tools/bin:$PATH" # magick without PNG date chunks: builds never change committed files
cargo build -q --release -p tc
S=art/source/v03
O=art/sprites
rm -rf "$O" && mkdir -p "$O"
cut() { python3 -I tools/cutsheet.py "$@" >/dev/null; }
cut $S/chars.png $O/chars 0.36 hero_idle_0,hero_idle_1,hero_hop,hero_wave,dog_sit,dog_wag,dog_jump,dog_sleep,cabin_d,cabin_n,post_d,post_n \
  --scale-of cabin_d=0.32,cabin_n=0.32,post_d=0.32,post_n=0.32
cut $S/digits.png $O/digits 0.40 \
  $(for r in stone wood glowsrc; do for d in 0 1 2 3 4 5 6 7 8 9; do printf '%s_%s,' $r $d; done; done | sed 's/,$//') --dilate 4
cut $S/ui.png $O/ui 0.31 btn,btn_p,btn_break,badge,plaque,calendar,batt_f,batt_l,feet,emerald,heart_f,heart_e,lantern_off,lantern_on,sun,moon,cloud_a,cloud_b,star \
  --scale-of badge=0.28,plaque=0.33,calendar=0.2,batt_f=0.2,batt_l=0.2,feet=0.19,emerald=0.2,heart_f=0.16,heart_e=0.16,lantern_off=0.25,lantern_on=0.25,sun=0.25,moon=0.27,cloud_a=0.3,cloud_b=0.3,star=0.16
for t in day night; do
  cut $S/bg_$t.png $O/bg_$t 0.236 mountains,forest,meadow,underground --dilate 2 --min-area 20000 --scale-of mountains=0.29,forest=0.34
  # taller mountains (v0.3.10): the same range with foothills and distant forest below, so no edge shows
  # between the trees; replaces the short mountains band of the sheet
  cut $S/mtn_tall_$t.png $O/bg_$t 0.29 mountains --dilate 2 --min-area 20000
done
python3 -I art/fx/gen_fx.py >/dev/null
ls $O
# mine slice (v0.4): 16 blocks (~44 px), 4 tools, 3 hub icons
cut $S/mine.png $O/mine 0.232 grass_block,dirt,gravel,stone,cobblestone,oak_log,coal,copper_ore,iron_ore,lapis_lazuli,gold_ore,redstone,diamond,emerald_ore,old_coin,crystal_star,tool_hand,tool_wooden_pickaxe,tool_wooden_shovel,tool_wooden_axe,icon_mine,icon_bag,icon_rest \
  --dilate 8 --scale-of tool_hand=0.24,tool_wooden_pickaxe=0.24,tool_wooden_shovel=0.24,tool_wooden_axe=0.24,icon_mine=0.18,icon_bag=0.2,icon_rest=0.2
# workshop slice (v0.5): stone/iron/diamond tools, planks, stick, iron ingot, workbench, gem
cut $S/workshop.png $O/workshop 0.22 stone_pickaxe,stone_shovel,stone_axe,oak_planks,iron_pickaxe,iron_shovel,iron_axe,stick,diamond_pickaxe,diamond_shovel,diamond_axe,iron_ingot,icon_workshop,icon_repair,icon_up,gem \
  --dilate 8 --scale-of stone_pickaxe=0.21,stone_shovel=0.21,stone_axe=0.21,iron_pickaxe=0.21,iron_shovel=0.21,iron_axe=0.21,diamond_pickaxe=0.21,diamond_shovel=0.21,diamond_axe=0.21,icon_workshop=0.2,gem=0.2
# hero slice (v0.6): armour icons (wood/stone/iron/diamond x helmet/chestplate/leggings/boots), hero portrait,
# XP orb, armour stand; the logo; small header icons recut from the v0.4/v0.5 sheets; a large hero for the hero screen
AR=$(for t in wooden stone iron diamond; do for p in helmet chestplate leggings boots; do printf '%s_%s,' $t $p; done; done)
cut $S/gen_hero_0.png $O/hero 0.2 ${AR}icon_hero,xp_orb,armor_stand --dilate 22 --scale-of icon_hero=0.17,xp_orb=0.12,armor_stand=0.2
cut $S/gen_hero_0.png $O/hdr 0.1 $(printf -- '-,%.0s' $(seq 16))hdr_hero,-,- --dilate 22
cut $S/gen_logo_0.png $O/ui 0.132 logo --dilate 40
cut $S/mine.png $O/hdr 0.1 $(printf -- '-,%.0s' $(seq 20))hdr_mine,hdr_bag,- --dilate 8 --scale-of hdr_bag=0.11
cut $S/workshop.png $O/hdr 0.13 $(printf -- '-,%.0s' $(seq 12))hdr_workshop,hdr_repair,-,- --dilate 8 --scale-of hdr_repair=0.17
cut $S/chars.png $O/hero 0.6 hero_big,$(printf -- '-,%.0s' $(seq 11) | sed 's/,$//')
# the hero in every armour tier, drawn on him (v0.6.4, ADR 0009)
python3 -I art/fx/hero_armor.py art/source/v06/gen_hero_armor_0.png $O/hero >/dev/null
# ... and the same hero at his own pixels for the watchface (v0.6.10: armour shows there too)
python3 -I art/fx/hero_armor.py art/source/v06/gen_hero_armor_0.png $O/hero 70 1 wf >/dev/null
# hub tile icons (v0.6): at most 44 px wide, so the longest tile name fits beside them
cut $S/mine.png $O/hub 0.135 $(printf -- '-,%.0s' $(seq 20))hub_mine,hub_bag,- --dilate 8 --scale-of hub_bag=0.16
cut $S/workshop.png $O/hub 0.175 $(printf -- '-,%.0s' $(seq 12))hub_workshop,-,-,- --dilate 8
# v0.6.5 full set: world backdrops (4 parallax layers a world, day + night; the farthest layer from
# the taller bg_tall_<world> drawings) and the grid sheets at their native pixel grid
python3 -I tools/cut_worlds.py >/dev/null
python3 -I tools/cut_grid.py >/dev/null 2>&1
