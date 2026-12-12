-- The worlds the hero can live in (v0.6.10): the watchface backdrop follows the chosen one.
-- GDD 09: Plains, Forest and Stone Caverns (our Mine) are open from the start. The other worlds
-- open with the hero's level (provisional until the Traveller module; ADR 0010). Ids match the
-- art (art/sprites/worlds/<id>, w_<id>_* images) and the locale keys world_<id>; badge = icon.
return {
  { id = 'plains', level = 1, badge = 'badge_plains' },
  { id = 'forest', level = 1, badge = 'badge_forest' },
  { id = 'mine', level = 1, badge = 'badge_mine' },
  { id = 'lush', level = 2, badge = 'badge_lush' },
  { id = 'snow', level = 3, badge = 'badge_snow' },
  { id = 'jungle', level = 4, badge = 'badge_jungle' },
  { id = 'desert', level = 5, badge = 'badge_desert' },
  { id = 'ocean', level = 6, badge = 'badge_ocean' },
  { id = 'cherry', level = 7, badge = 'badge_cherry' },
  { id = 'never', level = 8, badge = 'badge_never' },
  { id = 'endless', level = 9, badge = 'badge_endless' },
}
