#!/usr/bin/env bash
# v0.7 art pilot: the generated sheets (tmp/gen/v07), recovered to native pixels (tools/degrid.py),
# placed over a copy of art/sprites at the paths app/build.sh reads. Preview only.
set -euo pipefail
cd "$(dirname "$0")/../.."  # repo root
N=tmp/pilot/cut; D=tmp/pilot/sprites
rm -rf $D && cp -r art/sprites $D
z() { magick "$1" -filter point -resize $3 PNG32:"$2"; }   # nearest-neighbour integer zoom
# items (44 px cells): x3
for id in grass_block dirt stone cobblestone gravel oak_log coal copper_ore iron_ore gold_ore diamond emerald_ore lapis_lazuli redstone crystal_star old_coin; do z $N/nat_blocks/$id.png $D/mine/$id.png 300%; done
for id in oak_planks stick iron_ingot; do z $N/nat_blocks/$id.png $D/workshop/$id.png 300%; done
z $N/nat_blocks/wallet.png $D/workshop/gem.png 300%
for k in pickaxe shovel axe; do
  z $N/nat_gear/wooden_$k.png $D/mine/tool_wooden_$k.png 300%
  for t in stone iron diamond; do z $N/nat_gear/${t}_$k.png $D/workshop/${t}_$k.png 300%; done
done
z $N/nat_gear/hand.png $D/mine/tool_hand.png 300%
for k in helmet chestplate leggings boots; do for t in wooden stone iron diamond; do z $N/nat_gear/${t}_$k.png $D/hero/${t}_$k.png 300%; done; done
# ingredient icons (22 px cells): native size, centred, in the icon strip order
ICONS=$(lua5.4 -e "package.path='app/lua/?.lua;'..package.path for _, id in ipairs(require('app.content.mine_blocks').icons) do print(id) end")
cells=()
for id in $ICONS; do
  src=""
  for c in $N/nat_blocks/$id.png $N/nat_gear/$id.png; do [ -f $c ] && { src=$c; break; }; done
  [ $id = wallet ] && src=$N/nat_blocks/wallet.png
  [ -n "$src" ] || { echo "no pilot icon: $id" >&2; exit 1; }
  magick $src -background none -gravity center -extent 22x22 PNG32:tmp/pilot/s_$id.png; cells+=(tmp/pilot/s_$id.png)
done
magick "${cells[@]}" -background none +append PNG32:$D/icons_s.png; rm -f tmp/pilot/s_*.png
# menu tiles x2, headers and tabs x1
I=$D/v06/icons
z $N/nat_ui/pickaxe.png $I/ui.pickaxe.png 200%; z $N/nat_ui/anvil.png $I/ui.workshop.png 200%
z $N/nat_ui/chest.png $I/ui.chest.png 200%; z $N/nat_ui/head.png $I/face.default.png 200%
for p in home:home pickaxe:pickaxe workshop:anvil chest:chest face:head; do cp $N/nat_ui/${p##*:}.png $I/hdr.${p%%:*}.png; done
cp $N/nat_ui/lock.png $I/ui.lock.png
cp $N/nat_ui/repair.png $D/hdr/hdr_repair.png
z $N/nat_ui/moon.png $D/mine/icon_rest.png 300%
# hero: 16x24, bottom-centred, x5, four bands (head 0-13, torso 14-17, legs 18-20, feet 21-23), frames plain + 4 tiers
for i in 0 1 2 3 4; do magick $N/nat_hero/hero$i.png -background none -gravity south -extent 16x24 -filter point -resize 500% PNG32:tmp/pilot/hb$i.png; done
for b in helmet:0:70 chestplate:70:20 leggings:90:15 boots:105:15; do
  IFS=: read n y h <<< "$b"
  magick $(for i in 0 1 2 3 4; do echo "( tmp/pilot/hb$i.png -crop 80x$h+0+$y +repage )"; done) +append PNG32:$D/hero/hero_band_$n.png
done
rm -f tmp/pilot/hb*.png
cat > $D/hero/hero_bands.lua <<'LUA'
-- v0.7 art pilot: the generated hero (16x24, x5), cut into the four armour bands
return {
  w = 80, h = 120,
  helmet = { 0, 70 },
  chestplate = { 70, 20 },
  leggings = { 90, 15 },
  boots = { 105, 15 },
}
LUA
# world badges x2 (world list rows, the WORLD tile)
for b in plains forest mine lush snow jungle desert ocean cherry nether end; do z $N/nat_badges/$b.png $I/badge.$b.png 200%; done
echo "pilot sprites ready: $D"
