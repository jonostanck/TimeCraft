-- The game's rules and numbers (docs/GAME_RULES.md, ADR 0009): fixed, changed only on the owner's word.
-- Each part of the plan adds its numbers here when it is built.
return {
  -- experience per action (GAME_RULES 5): gathering well below learning (an Academy round 10);
  -- blocks mined, logs chopped and fish caught give `gather` for every `gather_every` of them
  xp = { gather = 1, gather_every = 10, find = 3, depth = 3, craft = 1, repair = 0 },
  -- level L -> L+1 needs xp_per_level * L (level 2 = 35, 5 = 350, 10 = 1 575, 20 = 6 650)
  xp_per_level = 35,
  -- the worlds by the level that opens them, each with its mob (open one level later) and its badge
  -- icon; ids match the art (art/sprites/worlds/<id>, w_<id>_*) and the locale keys world_<id>
  worlds = {
    { id = 'plains', level = 1, mob = 'zombie', badge = 'badge_plains' },
    { id = 'forest', level = 3, mob = 'spider', badge = 'badge_forest' },
    { id = 'mine', level = 5, mob = 'skeleton', badge = 'badge_mine' },
    { id = 'lush', level = 7, mob = 'slimey', badge = 'badge_lush' },
    { id = 'snow', level = 9, mob = 'frostray', badge = 'badge_snow' },
    { id = 'jungle', level = 11, mob = 'creepy', badge = 'badge_jungle' },
    { id = 'desert', level = 13, mob = 'sandman', badge = 'badge_desert' },
    { id = 'ocean', level = 15, mob = 'sunken', badge = 'badge_ocean' },
    { id = 'cherry', level = 17, mob = 'zephyr', badge = 'badge_cherry' },
    { id = 'never', level = 20, mob = 'ember', badge = 'badge_never' },
    { id = 'endless', level = 24, mob = 'wanderman', badge = 'badge_endless' },
  },
  -- AKADEMIA (owner 2026-12-18): a round of 5 tasks gives round_xp, the first finish of a level level_xp more
  academy = { round_xp = 10, level_xp = 20 },
  -- the skill games (WAGONIK, RÓWNOWAGA, KOMPAS): xp a finished game; the cart's gold coins, this many an
  -- emerald (owner 2026-12-18), the rest kept for the next ride
  arcade = { xp = 5, coins = 10 },
  mob_after = 1, -- a world's mob opens this many levels after its world
  -- the main menu's tiles in order (6 a page) and the level that opens each (GAME_RULES 3)
  menu = {
    { id = 'academy', level = 1 }, { id = 'mine', level = 1 }, { id = 'chop', level = 1 },
    { id = 'fishing', level = 2 }, { id = 'farm', level = 3 }, { id = 'walk', level = 1 },
    { id = 'workshop', level = 1 }, { id = 'backpack', level = 1 }, { id = 'pets', level = 2 },
    { id = 'home', level = 1 }, { id = 'hero', level = 1 }, { id = 'worlds', level = 1 },
    { id = 'chest', level = 1 }, { id = 'quests', level = 2 }, { id = 'trophies', level = 2 },
    { id = 'market', level = 2 }, { id = 'encyclopedia', level = 1 }, { id = 'settings', level = 1 },
  },
}
