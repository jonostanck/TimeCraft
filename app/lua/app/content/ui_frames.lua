-- UI kit frames (v0.6.12, owner: the reference boards' look): drawn by tools/ui_kit.py at build time
-- at exactly these sizes. name = { kind, w, h, corner cut, rim width }. Only names the code uses are
-- packaged (tools/asset_lint.py fails on unused ones).
local F = {
  -- hub tiles (two columns) and the wide one under them
  f_tile = { 'tile', 92, 80, 4, 2 }, f_tile_on = { 'on', 92, 80, 4, 2 },
  f_wide = { 'tile', 188, 56, 4, 2 },
  -- item slots and the gold ring of the chosen one
  f_slot = { 'slot', 44, 44, 3, 1 }, f_sel = { 'gold', 50, 50, 5, 2 },
  -- list rows and the gold ring of the current one
  f_row = { 'row', 188, 52, 4, 2 }, f_row_sel = { 'gold', 188, 52, 4, 2 },
  -- tabs, pager buttons
  f_tab = { 'tile', 76, 34, 4, 2 }, f_tab_on = { 'on', 76, 34, 4, 2 },
  f_pg = { 'tile', 40, 32, 4, 2 },
  -- button glyphs
  g_left = { 'glyph_left', 19, 15 }, g_play = { 'glyph_play', 14, 17 },
  g_chev = { 'glyph_chevron', 9, 14 }, g_tri_l = { 'glyph_tri_l', 11, 14 }, g_tri_r = { 'glyph_tri_r', 11, 14 },
}
-- buttons (K.button picks the narrowest width class of 96/120/150/188 that fits; only the classes
-- the screens use are drawn: a missing one fails the build's renders, an unused one the asset lint)
F.f_btn_back_120 = { 'secondary', 120, 40, 4, 2 } -- BACK (fitted to the word, owner v0.6.19)
F.f_btn_main_150 = { 'play', 150, 40, 4, 2 } -- MAKE
F.f_btn_main_188 = { 'play', 188, 40, 4, 2 } -- REPAIR
return F
