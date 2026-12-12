-- Watchface layout (screen pixels, 212x520), v0.3: native-resolution art, owner pick proposal 6.
return {
  -- layers: { image, top, wrist-tilt shift x, shift y (px, total; negative = against the lean) };
  -- the meadow group carries home and characters; meadow and underground are the two parts of one
  -- ground picture (v0.6.14), so neither moves with the wrist (they always meet)
  layers = { { 'mtn', 236, -40, -16 }, { 'for', 254, -22, -8 }, { 'mea', 372, 0, 0 }, { 'und', 438, 0 } },
  tilt_full = 3, -- m/s^2 change (about 18 degrees) for the full shift
  tilt_settle = 0.02, -- baseline follow rate per reading (~7 s): a still wrist drifts back to centre
  meadow = 'mea', meadow_extra = 150, ground_y = 164, -- feet line inside the meadow group (screen 386)
  ground_fill_y = 400,
  -- sun and moon arc: centre x, x radius, horizon y (behind the mountains), peak y
  sky_arc = { 106, 92, 262, 70 },
  -- clouds over the whole sky (owner v0.6.13: also up by the clock, here and there, not too many):
  -- { x, y, image, drift px/frame, only in the cloudier worlds }
  clouds = { { 4, 238, 'cloud', 0.25 }, { 130, 214, 'cloud2', 0.15 }, { 150, 18, 'cloud', 0.10 },
    { -30, 92, 'cloud2', 0.18 }, { 118, 150, 'cloud', 0.13 }, { 40, 180, 'cloud2', 0.21 },
    { 70, 40, 'cloud2', 0.16, true }, { 96, 104, 'cloud', 0.12, true }, { -24, 24, 'cloud', 0.23, true } },
  cloudy = { plains = true, forest = true, cherry = true, snow = true },
  -- home slot (default cabin; kit-built homes later), characters
  home_x = 76, home_drop = 2, char_drop = 1, hero_x = 10, pet_x = 50,
  chimney = { 122, 9 }, smoke_puffs = 4, smoke_life = 64, smoke_rise = 44, smoke_drift = 14,
  window_lights = { { 93, 67 }, { 126, 68 }, { 31, 72 } }, -- (v0.6.22: the porch lantern's glow on the lantern)
  flies = { { 30, 342 }, { 80, 330 }, { 150, 350 }, { 186, 322 }, { 110, 312 } },
  -- HUD (v0.6.13: steps, clock and date plaque higher, owner)
  bar_cy = 33, bar_margin = 22,
  clock_y = 52, clock_gap = 4, clock_row_gap = 4, lantern_dy = 4,
  plaque_y = 188, plaque_pad = 12,
  button_y = 394, badge_dx = -76, badge_w = 100, badge_dy = -17, badge_pad = 7, -- badge right end = btn right + dx + w
  hearts = 5, hearts_gap = 6, batt_gap = 4,
  sparkles = { { 20, 454 }, { 192, 460 }, { 40, 500 }, { 172, 498 }, { 106, 506 } },
  pet_frames = 4,
  -- world life (v0.6.14, owner): { image, kind, x, y, ... } per world, behind the layers and the HUD
  --   drift: floats around x, y (amplitudes ax, ay, own pace p);  pass: crosses the sky slowly
  --   (speed v, gentle wave); shade: flits across at night (speed v, wave); drop: lava drips from
  --   the top to y1 and splashes; swing: hangs from the top and sways (amplitude a);
  --   swim: crosses the water (speed v, bob); rise: drifts up (speed v); fly: a firefly always lit
  life = {
    endless = {
      { 'planet_blue', 'drift', 14, 12, 12, 5, 1 }, { 'planet_moon', 'drift', 168, 104, 9, 8, 2 },
      { 'dragon', 'pass', -80, 58, 0.25, 4 },
      { 'isle_l', 'drift', 10, 150, 8, 4, 3 }, { 'isle_m', 'drift', 158, 168, 6, 7, 4 },
      { 'isle_s', 'drift', 96, 196, 7, 5, 5 },
      { 'shade', 'shade', -60, 226, 1.1, 10 },
    },
    never = {
      { 'lava_drop', 'drop', 34, 0, 330 }, { 'lava_drop', 'drop', 118, 0, 300 }, { 'lava_drop', 'drop', 176, 0, 320 },
      { 'shade', 'shade', -60, 196, 1.3, 12 },
    },
    mine = { { 'shade', 'shade', -60, 200, 1.0, 10 }, { 'shade', 'shade', -260, 136, 0.8, 8 } },
    jungle = { { 'liana_l', 'swing', 4, -6, 3 }, { 'liana_s', 'swing', 34, -4, 2 }, { 'liana_m', 'swing', 182, -6, 3 },
      { 'liana_s', 'swing', 160, -8, 2 } },
    ocean = { { 'fish_a', 'swim', -40, 150, 0.45, 3 }, { 'fish_b', 'swim', -160, 262, 0.35, 4 },
      { 'squid', 'rise', 168, 300, 0.25 }, { 'bubble', 'rise', 26, 340, 0.6 }, { 'bubble_s', 'rise', 120, 360, 0.5 } },
    lush = { { 'firefly', 'fly', 20, 24 }, { 'firefly', 'fly', 70, 12 }, { 'firefly', 'fly', 150, 20 },
      { 'firefly', 'fly', 196, 40 }, { 'firefly', 'fly', 40, 70 }, { 'firefly', 'fly', 110, 60 },
      { 'firefly', 'fly', 176, 88 }, { 'firefly', 'fly', 14, 120 }, { 'firefly', 'fly', 96, 112 },
      { 'firefly', 'fly', 190, 140 }, { 'firefly', 'fly', 54, 160 }, { 'firefly', 'fly', 140, 176 },
      { 'firefly', 'fly', 24, 210 }, { 'firefly', 'fly', 100, 220 }, { 'firefly', 'fly', 180, 236 },
      { 'firefly', 'fly', 66, 262 } },
  },
  -- worlds without fireflies (under ground, space and water)
  no_flies = { mine = true, never = true, endless = true, ocean = true },
  hop = { 0, -4, -8, -11, -12, -11, -8, -4, 0 },
}
