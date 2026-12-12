-- What the watchface shows of the player's world: chosen pet, hero outfit, clock skins, home and
-- the HUD values (GAME_DESIGN 04/10/11, ADR 0002). Pure data, no LVGL.
-- Home: nil = the default cabin. Kit-built homes (painted parts: walls, roof, door, windows,
-- chimney, porch, floor, tower) will be described here once the Home module exists.
local M = {}

M.DEFAULT = {
  pet = 'wolf_white',          -- catalog pet id; sprite strip pet_<id>
  outfit = 'default',          -- hero sprite set hero_<outfit>_idle; armor/cosmetics add more
  digits_h = 'stone', digits_m = 'wood', digits_m_night = 'glow',
  home = nil,
  biome = 'plains',
  armor = {},                  -- slot -> tier of the worn armour piece (0 = none), from the game            -- watchface backdrop: a discovered world (app.content.worlds order)
  emeralds = 0, hearts = 5,
}

function M.merge(over)
  local a = {}
  for k, v in pairs(M.DEFAULT) do a[k] = v end
  for k, v in pairs(over or {}) do a[k] = v end
  return a
end

return M
