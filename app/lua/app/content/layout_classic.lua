-- Watchface layout (screen pixels, 212x520), v0.7.0: the owner's plains preview
-- (art/reference/plains-preview.png); art from art/build_plains.sh.
-- animation sequences (per step of 2 ticks): torch glow opacity; the temple's doorway lights; cave glint frames (6: none); the
-- vine's sway (0 straight, 1 right, 2 straight, 3 left; slow); a firefly's glow (long on, a short dark gap: 4); a tongue of blown sand
-- (4: none) growing as it travels right, its path, and the whirl where its head stops; the temple lamp's flicker and its softer light (the night
-- picture's doorways are lit already)
local FLICKER = { 200, 235, 180, 250, 210, 170 }
-- the night camps' pieces (layout: camps): the campfire with its x; its warm glow round the flame, pulsing
-- (over the whole camp: it lights the sleepers too); a lantern's glow, pulsing like a candle's (violet: the crystal lantern's); the snore over a sleeper (z, zZ, zZZ, none) at x and its bottom
local FLAME = { 200, 230, 185, 245, 215, 170, 225, 195, 250, 180, 210, 160, 235, 205 }
local function FIRE(x) return { 'sleep_fire', 4, x, 4, seq = { 0, 0, 1, 1, 2, 2, 3, 3 } } end
local function GLOW(x) return { 'sleep_glow', 1, x + 32 - 60, 29, opa = FLAME, every = 2 } end
local function LAMP_GLOW(x, violet) return { violet and 'sleep_glow_v' or 'sleep_glow', 1, x + 20 - 60, 35, opa = FLAME, every = 2 } end
local function SNORE(x, dy)
  return { 'sleep_z', 4, x, dy, seq = { 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3 } }
end
local CANDLE = { 255, 230, 255, 205, 245, 220, 255, 235 }
local SPARK = { 6, 6, 6, 6, 6, 0, 1, 2, 3, 4, 5 }
local SWAY = { 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3 }
local PULSE = { 3, 0, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 0, 3, 4, 4, 4 }
local EMBER = { 190, 160, 210, 150, 200, 170 }
local TONGUE = { 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4 }
local TONGUE_X = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 13, 20, 26, 32, 39, 46, 52, 58, 65, 72, 78, 84, 91, 98, 104, 110, 117, 124, 130, 136, 143, 150, 150, 150, 150, 150, 150, 150, 150, 150, 150, 150, 150, 150 }
local WHIRL = { 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 1, 2, 2, 1, 2, 2, 3, 3, 4, 4, 4 }
local FISH = { 0, 0, 1, 1, 2, 2, 3, 3 }
local BUBBLE = { 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4 }
local BUBBLE_Y = { 0, -3, -6, -9, -12, -15, -18, -21, -24, -27, -30, -33, -36, -39, -42, -45, -48, -51, -54, -57, -60, -63, -66, -69, -72, -75, -78, -81, -84, -87, -90, -93, -96, -99, -102, -105, -108, -111, -114, -117, -120, -123, -126, -129, -132, -135, -138, -141, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
-- a petal let go by the blossom (x, y: on the tree's crown when the scene is centred; from = the tree's layer,
-- so it leaves the crown wherever that is): tumbling it falls 2 px a step, sways and drifts <drift> px aside,
-- lies on the grass a while, then the next one falls; the wind carries them apart (gust: some at once)
local function petal(x, y, drift, at, gust)
  local land, seq, xs, ys = 400 + x % 7 - y, {}, {}, {}
  local fall = (gust and 3 or 2) * land // 4 -- the steps it falls (2 px a step; carried: longer)
  for i = 0, fall + 50 do
    local t = math.min(i, fall) / fall
    seq[i + 1] = i < fall and i % 4 or i < fall + 45 and 0 or 4
    -- a gust: swept aside at the crown's height at once, then it floats down
    local d, h = gust and 1 - (1 - t) ^ 4 or t, gust and t * t or t
    xs[i + 1], ys[i + 1] = math.floor(10 * math.sin(t * fall * 0.15) + drift * d + 0.5), math.floor(land * h + 0.5)
  end
  return { 'petal', 4, x, y, layer = 0, from = 3, seq = seq, xs = xs, ys = ys, at = at }
end
-- the lava's glow: pulsing, never quite out (it stays bright at night: no night look)
local LAVA = { 110, 130, 150, 170, 190, 210, 230, 250, 255, 250, 230, 210, 190, 170, 150, 130 }
local HALO = { 40, 70, 100, 130, 160, 190, 220, 255, 255, 220, 190, 160, 130, 100, 70, 40 } -- the veins' light on the rock
-- a big picture's pulse at half the steps (every = 2: the band redraws its whole box at each change), as fast
local function half(t) local r = {} for i = 1, #t, 2 do r[#r + 1] = t[i] end return r end
local LAVA2, HALO2 = half(LAVA), half(HALO)
local SURF_X = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 8, 7, 6, 5, 4, 3, 2, 1, 0, 0 }
-- light through leaves in the wind: the shaft dims and brightens unevenly, now and then a deeper flicker
local LEAFLIGHT = { 255, 240, 225, 235, 250, 230, 200, 185, 210, 240, 255, 245, 220, 230, 250, 215, 175, 195, 235, 250 }
local GLINT = { 0, 1, 1, 2, 2, 2, 3, 3, 4, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6 } -- a wave crest flashes in the sun, then rests
local GLINT_X = { 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3 } -- rolling a little on
local LAMP = { 0, 1, 2, 1, 3, 0, 2, 1 }
-- the aurora: its 3 wave frames fade into each other (each this, a third of the way on: at 0, 5, 10 of its
-- half steps), never out: each at least 80, so the sky always keeps its aurora
local AURORA = { 80, 98, 115, 133, 150, 168, 185, 203, 220, 238, 255, 238, 220, 203, 185, 168, 150, 133, 115, 98, 80, 80, 80, 80, 80, 80, 80, 80, 80, 80 }
local AURORA2 = half(AURORA)
-- a glowing flower's soft glow (frame k in endless_bloom, round x, y of the middle picture) lights up and fades,
-- then rests: each another rest, so they pulse out of step
local function bloom(k, x, y, rest)
  local opa = { 40, 90, 140, 185, 225, 255, 255, 235, 210, 180, 150, 120, 90, 60, 30 }
  for _ = 1, rest do opa[#opa + 1] = 0 end
  return { 'endless_bloom', 9, x - 20, y - 20, layer = 4, seq = { k }, opa = opa, at = 7 * k }
end
-- a crystal's tip sparkles (on the front picture, or on layer ly)
local function spark(x, y, ly) return { 'sparkle', 6, x - 13, y - 7, layer = ly, seq = SPARK } end
return {
  -- stars { x, y, cross }: dots twinkle between the owner's two smallest frames, crosses run through all 6;
  -- none on or touching the steps, the clock or the date (4 px clear of their widest boxes)
  stars = {
    { 28, 2 }, { 103, 18 }, { 151, 31 }, { 44, 36, true }, { 180, 35, true }, { 11, 46 }, { 198, 66 },
    { 3, 76, true }, { 198, 92, true }, { 12, 58 }, { 8, 104 }, { 194, 110, true }, { 172, 145, true },
    { 100, 148, true }, { 19, 125 }, { 180, 126 }, { 69, 146 }, { 36, 150 }, { 148, 159 }, { 111, 162 },
    { 195, 177, true }, { 89, 181 }, { 26, 189 }, { 149, 205 }, { 113, 216 }, { 167, 230 }, { 89, 231 },
    { 7, 238 }, { 121, 247 }, { 40, 252 }, { 154, 256 }, { 201, 259 }, { 129, 274 }, { 20, 276 },
    { 104, 283 }, { 197, 287 } },
  sky_arc = { 106, 92, 310, 178 }, -- sun and moon: centre x, x radius, horizon y (behind the mountain), peak y
  clouds = { { 6, 140, 'cloud', 0.20 }, { 140, 168, 'cloud2', 0.14 }, { 40, 214, 'cloud3', 0.10 }, { 170, 136, 'cloud3', 0.17 } },
  cloud_band = { 134, 250 }, -- a cloud leaving on the right comes back at a random height in this band
  -- the worlds' scenes (the world chosen in the game; any other shows the plains): layers { image,
  -- left, top, wrist-tilt shift x (px, total; negative = against the lean), pan x (px to each side) };
  -- the owner's pictures are whole and wider than the screen: the front one pans 220 px, the farther
  -- ones less (parallax); sink: the figures' feet this far below the last (front) picture's floor; sky: under
  -- the shared sky (its shooting star at night); seen: the stretch of the sky arc (0..1) where the sun and
  -- moon are seen past the pictures (python3 -I tools/sky_window.py measures it; they hurry across the rest); meteor: a world's own sky's shooting star, over this layer;
  -- anims: { image, frames, left, top on its layer (layer: index; 0 a box as wide as the front picture,
  -- panning with it but in front of it and of the figures, all the screen high; none the front picture),
  -- seq: frame per step (one past the strip: none), opa: opacity per step, night: only at night,
  -- fly: wanders this far around, xs, ys: x, y offset per step, at: its phase (default: by its place) }, each at its own phase, a step every 2 ticks
  scenes = { -- (builders: content/scenes keeps only the shown world's, owner 2026-12-18: memory)
    plains = function() return { sky = true, seen = { 0.34, 0.85 }, sink = 8,
      layers = { { 'mountain', -58, 250, -40, 36 }, { 'tree', -51, 185, -22, 120 }, { 'ground', -220, 374, 0, 220 } } } end,
    -- the cherry grove: the plains (their mountain; the ground's grass at theirs) with a blossoming tree, a grove of small
    -- cherry trees on hills between the mountain and the tree, the ground in spring, petals falling from the tree
    cherry = function() return { sky = true, seen = { 0.33, 0.85 }, sink = 8, layers = { { 'mountain', -58, 250, -40, 36 }, { 'cherry_grove', -94, 296, -30, 70 },
      { 'cherry_tree', -51, 185, -22, 120 }, { 'cherry_ground', -220, 321, 0, 220 } },
      anims = {
        petal(305, 271, -90, 0),
        petal(238, 223, 120, 9),
        petal(347, 223, -150, 18, true),
        petal(214, 257, 70, 27),
        petal(267, 218, 200, 36, true),
        petal(230, 279, -180, 45, true),
        petal(199, 224, 150, 54, true),
        petal(251, 276, -60, 63),
        petal(273, 256, 110, 72),
        petal(322, 229, -210, 81, true),
        petal(255, 240, 80, 90),
        petal(263, 203, -120, 99),
        petal(207, 272, 210, 108, true),
        petal(288, 208, 60, 117),
        petal(193, 252, -140, 126),
        petal(238, 257, 170, 135, true) } } end,
    -- the fiery cave (Never): the far cave with the lava fall, the middle (the crimson fungus tree, rock
    -- steps, the further stalactites), the front (the near stalactites, the ground with lava veins in
    -- its cut); the centred view is the reference's (art/reference/never-preview.png). The lava glows
    -- (its pixels on each picture, pulsing, bright at night too; the ground's veins light the rock round them),
    -- the far lava bubbles and glows round it faintly, the fall's lava flows
    never = function() return { sink = 6, layers = { { 'never_far', -62, 0, -40, 36 }, { 'never_mid', -134, 0, -22, 120 },
      { 'never_front', -222, 0, 0, 222 } },
      anims = { { 'never_far_glow', 1, 0, 0, layer = 1, opa = LAVA2, every = 3, at = 0 }, { 'never_far_halo', 1, 0, 0, layer = 1, opa = HALO2, every = 3, at = 0 }, { 'lava_bubble', 4, 96, 145, layer = 1, seq = { 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3 } },
        { 'lava_fall', 4, 235, 150, layer = 1, seq = { 0, 1, 2, 3 } },
        { 'never_mid_glow', 1, 0, 0, layer = 2, opa = LAVA2, every = 3, at = 0 },
        { 'never_front_glow_a', 1, 0, 0, layer = 3, opa = LAVA2, every = 3, at = 0 },
        { 'never_front_glow_b', 1, 0, 0, layer = 3, opa = LAVA2, every = 3, at = 0 },
        { 'never_front_glow_c', 1, 0, 0, layer = 3, opa = LAVA2, every = 3, at = 0 },
        { 'never_halo', 1, 0, 340, layer = 3, opa = HALO2, every = 3, at = 0 } } } end,
    -- the starfall isles: its own sky (and night sky) with the waving aurora; the floating islands farther than
    -- the trees (they pan slower); the flowers pulse with a soft glow, the crystals sparkle; a shooting star at night
    endless = function() return { sink = 5, meteor = 1, layers = { { 'endless_sky', -62, 0, -40, 16 }, { 'endless_far', -62, 0, -40, 36 },
      { 'endless_isles', -134, 20, -30, 70 }, { 'endless_mid', -134, 20, -22, 120 }, { 'endless_front', -222, 0, 0, 222 } },
      anims = { { 'endless_aurora', 3, 46, 0, layer = 1, seq = { 0 }, opa = AURORA2, every = 3, at = 0 },
        { 'endless_aurora', 3, 46, 0, layer = 1, seq = { 1 }, opa = AURORA2, every = 3, at = 5 },
        { 'endless_aurora', 3, 46, 0, layer = 1, seq = { 2 }, opa = AURORA2, every = 3, at = 10 },
        bloom(0, 151, 185, 11), bloom(1, 186, 210, 23), bloom(2, 134, 240, 17), bloom(3, 84, 278, 29), bloom(4, 66, 295, 13),
        bloom(5, 104, 293, 31), bloom(6, 375, 252, 19), bloom(7, 348, 280, 37), bloom(8, 395, 275, 15),
        spark(310, 159, 3), spark(23, 294, 4), spark(311, 247, 4), spark(462, 277, 4),
        spark(31, 388), spark(88, 418), spark(200, 401), spark(260, 415), spark(395, 399), spark(464, 406), spark(564, 421), spark(619, 391) } } end,
    -- the snowy taiga: the plains redrawn for winter (the same sky, layout and panning)
    snow = function() return { sky = true, seen = { 0.31, 0.85 }, sink = 8, layers = { { 'snow_mountain', -58, 250, -40, 36 }, { 'snow_tree', -51, 185, -22, 120 },
      { 'snow_ground', -220, 374, 0, 220 } } } end,
    -- the jungle: the far jungle with the temple (taller than the plains' mountain), the big tree with
    -- its plants, the ground with vines and ferns, all a bit lower than the reference (more sky);
    -- two vines sway under the crown, at night fireflies wander and the temple's doorway lamps flicker
    jungle = function() return { sky = true, seen = { 0.44, 0.81 }, sink = 0, layers = { { 'jungle_far', -92, 180, -40, 36 }, { 'jungle_tree', -91, 160, -22, 120 },
      { 'jungle_ground', -220, 327, 0, 220 } },
      anims = { { 'temple_lamp', 4, 267, 97, layer = 1, night = true, seq = LAMP, opa = EMBER },
        { 'temple_lamp', 4, 214, 130, layer = 1, night = true, seq = LAMP, opa = EMBER },
        { 'vine', 4, 173, 74, layer = 2, seq = SWAY }, { 'vine', 4, 194, 74, layer = 2, seq = SWAY },
        { 'firefly', 4, 380, 300, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 406, 350, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 242, 335, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 412, 420, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 236, 445, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 338, 470, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 60, 320, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 140, 405, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 520, 330, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 600, 415, layer = 0, night = true, seq = PULSE, fly = 16 } } } end,
    -- the desert: the sand behind (dune and terraces), the cacti growing from behind a row of sandstone
    -- blocks, the ground; the dry bush by the boy stands behind him (on the ground), the one by the dog
    -- just in front of it (the wind over them) (wide flat sand, dry bushes,
    -- sandstone bricks); its night is a
    -- navy veil over the day pictures (veil: a layer's night is a veil in its shape, not its own picture); now and then a gust drags sand along the sand in front of
    -- the figures' feet and whirls it up beside them (where nothing hides it)
    desert = function() return { sky = true, seen = { 0.27, 0.69 }, sink = 6, layers = { { 'desert_far', -92, 180, -40, 36, veil = true },
      { 'desert_mid', -156, 195, -22, 85, veil = true },
      { 'desert_ground', -220, 298, 0, 220, veil = true } },
      anims = { { 'bush', 2, 232, 28, layer = 3, seq = { 0 } }, { 'bush', 2, 384, 342, layer = 0, seq = { 1 } },
        { 'tongue', 4, 200, 370, layer = 0, seq = TONGUE, xs = TONGUE_X, at = 0 },
        { 'gust', 4, 406, 328, layer = 0, seq = WHIRL, at = 0 },
        { 'tongue', 4, 330, 370, layer = 0, seq = TONGUE, xs = TONGUE_X, at = 16 },
        { 'gust', 4, 536, 328, layer = 0, seq = WHIRL, at = 16 },
        { 'tongue', 4, 20, 370, layer = 0, seq = TONGUE, xs = TONGUE_X, at = 32 },
        { 'gust', 4, 226, 328, layer = 0, seq = WHIRL, at = 32 } } } end,
    -- the ocean (the horizon below the sun; the clouds keep above it): the island far out, the open sea (the island's base in it), the front: the
    -- beach (the figures' floor), the surf rocking with the waves (the open sea's crests flash
    -- in the light here and there: glint; the sky mirrored in it: mirror), the sea below where the seaweed
    -- sways, fish swim by behind it (from the right edge to the left one, run: px, then again) and
    -- bubbles rise; the island mirrored in the sea (reflect) over the sky's reflection
    ocean = function() return { sky = true, seen = { 0.27, 0.73 }, horizon = 218, sink = 6, layers = { { 'ocean_island', 160, 184, -40, 20, veil = true, reflect = 'ocean_island_r' },
      { 'ocean_water', -126, 218, -40, 60, veil = true, mirror = true }, { 'ocean_front', -222, 184, 0, 222, veil = true } },
      anims = { { 'surf', 1, -4, 138, layer = 3, xs = SURF_X },
        { 'fish', 4, 656, 181, layer = 3, seq = FISH, run = 690, at = 0 },
        { 'fish', 4, 656, 211, layer = 3, seq = FISH, run = 690, at = 115 },
        { 'fish', 4, 656, 196, layer = 3, seq = FISH, run = 690, at = 230 },
        { 'fish', 4, 656, 186, layer = 3, seq = FISH, run = 690, at = 345 },
        { 'fish', 4, 656, 205, layer = 3, seq = FISH, run = 690, at = 460 },
        { 'fish', 4, 656, 214, layer = 3, seq = FISH, run = 690, at = 575 },
        { 'seaweed', 4, 232, 190, layer = 3, seq = SWAY },
        { 'seaweed', 4, 280, 200, layer = 3, seq = SWAY, at = 6 },
        { 'seaweed', 4, 40, 195, layer = 3, seq = SWAY, at = 3 },
        { 'seaweed', 4, 120, 200, layer = 3, seq = SWAY, at = 9 },
        { 'seaweed', 4, 470, 198, layer = 3, seq = SWAY, at = 12 },
        { 'seaweed', 4, 570, 195, layer = 3, seq = SWAY, at = 5 },
        { 'bubble', 4, 292, 316, layer = 3, seq = BUBBLE, ys = BUBBLE_Y, at = 0 },
        { 'bubble', 4, 317, 300, layer = 3, seq = BUBBLE, ys = BUBBLE_Y, at = 20 },
        { 'bubble', 4, 362, 316, layer = 3, seq = BUBBLE, ys = BUBBLE_Y, at = 35 },
        { 'bubble', 4, 392, 306, layer = 3, seq = BUBBLE, ys = BUBBLE_Y, at = 50 },
        { 'glint', 6, 217, 24, layer = 2, seq = GLINT, xs = GLINT_X, at = 0 },
        { 'glint', 6, 254, 11, layer = 2, seq = GLINT, xs = GLINT_X, at = 7 },
        { 'glint', 6, 89, 73, layer = 2, seq = GLINT, xs = GLINT_X, at = 14 },
        { 'glint', 6, 100, 51, layer = 2, seq = GLINT, xs = GLINT_X, at = 21 },
        { 'glint', 6, 350, 12, layer = 2, seq = GLINT, xs = GLINT_X, at = 4 },
        { 'glint', 6, 311, 32, layer = 2, seq = GLINT, xs = GLINT_X, at = 11 },
        { 'glint', 6, 71, 16, layer = 2, seq = GLINT, xs = GLINT_X, at = 18 },
        { 'glint', 6, 274, 58, layer = 2, seq = GLINT, xs = GLINT_X, at = 1 },
        { 'glint', 6, 87, 35, layer = 2, seq = GLINT, xs = GLINT_X, at = 8 },
        { 'glint', 6, 166, 12, layer = 2, seq = GLINT, xs = GLINT_X, at = 15 },
        { 'glint', 6, 347, 55, layer = 2, seq = GLINT, xs = GLINT_X, at = 22 },
        { 'glint', 6, 266, 23, layer = 2, seq = GLINT, xs = GLINT_X, at = 5 },
        { 'glint', 6, 344, 44, layer = 2, seq = GLINT, xs = GLINT_X, at = 12 },
        { 'glint', 6, 368, 31, layer = 2, seq = GLINT, xs = GLINT_X, at = 19 } } } end,
    -- the cave (Stone Caverns): its rocks (holes where the far cave shows) pan like the plains'
    -- ground, the far cave less; in the rocks: the torch flame (on its holder) in its flickering
    -- glow and the glints (on the crystal and the ores); the rocks' floor is the ledge's lit edge,
    -- the feet on its top
    -- the forest (art/reference/forest-preview.png): the sky's own, the distant forest with its bushes, the big trees,
    -- the front (grass, ferns, mushrooms, stump); under the crowns the sun's (moon's) light shaft, turned to where
    -- it shines from (beam: its 13 frames -42..42 degrees); three clouds sway slowly: one above the steps (in the screen's
    -- rounded top), one left and one right of the date (never over it)
    forest = function() return { sky = true, seen = { 0.38, 0.69 }, sink = 8, arc = { 106, 92, 300, 156 }, clouds = { { 'cloud3', 6, { 64, 104 } }, { 'cloud3', 112, -1 }, { 'cloud2', 114, 1 } },
      layers = { { 'forest_far', -222, 232, -40, 100 }, { 'forest_mid', -222, 158, -30, 160 }, { 'forest_front', -222, 318, 0, 222 } },
      anims = { { 'forest_beam', 13, 228, 44, layer = 1, beam = true, opa = LEAFLIGHT, every = 3 },
        -- wildflowers at the bottom of the window between the trees, a square wild hive under the right crown, bees about them (by day)
        { 'forest_flowers', 1, 278, 118, layer = 1 }, { 'forest_flowers2', 1, 380, 124, layer = 1 },
        { 'forest_hive', 1, 352, 78, layer = 2 }, -- the bees on the trees' layer: behind the boy, the dog and the heart
        { 'forest_bee', 2, 318, 186, layer = 2, day = true, seq = { 0, 1 }, fly = 22 },
        { 'forest_bee', 2, 296, 156, layer = 2, day = true, seq = { 1, 0 }, fly = 18 },
        { 'forest_bee', 2, 376, 126, layer = 2, day = true, seq = { 0, 1 }, fly = 14 },
        { 'firefly', 4, 250, 300, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 300, 250, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 410, 280, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 372, 330, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 130, 300, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 540, 290, layer = 0, night = true, seq = PULSE, fly = 16 } } } end,
    -- the lush cave (art/reference/lush-preview.png): the far cave with the daylight opening, the middle (the pool
    -- with the waterfall, the mossy ledges), the front (the ceiling with its vines, the side walls, the ground);
    -- the waterfall flows, the pool's surface glints, a few vines sway, fireflies at night
    lush = function() return { sink = 8, layers = { { 'lush_far', -222, 0, -40, 100 }, { 'lush_mid', -222, 140, -30, 160 },
      { 'lush_front', -222, 0, 0, 222 } },
      anims = { { 'lush_fall', 4, 364, 58, layer = 2, seq = { 0, 1, 2, 3 } },
        { 'lush_drops', 4, 340, 106, layer = 2, seq = { 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3 } },
        { 'lush_vine', 4, 226, 2, layer = 3, seq = SWAY }, { 'lush_vine', 4, 404, 0, layer = 3, seq = SWAY, at = 7 },
        { 'lush_vine_s', 4, 376, 0, layer = 3, seq = SWAY, at = 3 },
        { 'lush_glint', 6, 300, 160, layer = 2, seq = GLINT, xs = GLINT_X, at = 0 },
        { 'lush_glint', 6, 332, 176, layer = 2, seq = GLINT, xs = GLINT_X, at = 7 },
        { 'lush_glint', 6, 410, 168, layer = 2, seq = GLINT, xs = GLINT_X, at = 14 },
        { 'lush_glint', 6, 440, 186, layer = 2, seq = GLINT, xs = GLINT_X, at = 21 },
        { 'lush_glint', 6, 290, 200, layer = 2, seq = GLINT, xs = GLINT_X, at = 4 },
        { 'lush_glint', 6, 356, 212, layer = 2, seq = GLINT, xs = GLINT_X, at = 11 },
        { 'lush_glint', 6, 420, 208, layer = 2, seq = GLINT, xs = GLINT_X, at = 18 },
        { 'lush_glint', 6, 276, 152, layer = 2, seq = GLINT, xs = GLINT_X, at = 2 },
        { 'lush_glint', 6, 318, 190, layer = 2, seq = GLINT, xs = GLINT_X, at = 9 },
        { 'lush_glint', 6, 372, 226, layer = 2, seq = GLINT, xs = GLINT_X, at = 16 },
        { 'lush_glint', 6, 452, 154, layer = 2, seq = GLINT, xs = GLINT_X, at = 23 },
        { 'lush_glint', 6, 398, 238, layer = 2, seq = GLINT, xs = GLINT_X, at = 6 },
        { 'lush_glint', 6, 345, 164, layer = 2, seq = GLINT, xs = GLINT_X, at = 13 },
        { 'lush_glint', 6, 468, 224, layer = 2, seq = GLINT, xs = GLINT_X, at = 20 },
        { 'firefly', 4, 250, 250, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 300, 220, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 410, 240, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 380, 300, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 130, 280, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 540, 260, layer = 0, night = true, seq = PULSE, fly = 16 },
        { 'firefly', 4, 600, 320, layer = 0, night = true, seq = PULSE, fly = 16 } } } end,
    mine = function() return { sink = 28, layers = { { 'cave_far', -222, 0, -40, 120 }, { 'cave', -222, 0, 0, 222 } },
      anims = { { 'torch_glow', 1, 223, 152, opa = FLICKER, every = 2 }, { 'torch', 4, 254, 175, seq = { 0, 1, 2, 3 } },
        { 'sparkle', 6, 392, 246, seq = SPARK }, { 'sparkle', 6, 402, 266, seq = SPARK },
        { 'sparkle', 6, 243, 423, seq = SPARK }, { 'sparkle', 6, 383, 451, seq = SPARK },
        { 'sparkle', 6, 47, 439, seq = SPARK }, { 'sparkle', 6, 571, 471, seq = SPARK } } } end,
  },
  -- each world's night camp: { image ('pet': the pet's sleeping picture), frames, left, its bottom this far
  -- below the feet line (the figures' place: panning with the front picture, on its floor), seq, opa,
  -- at }, back to front
  camps = {
    -- the tent whole on the screen, the boy in its doorway, the dog by its side, the fire in front
    plains = { { 'sleep_tent', 1, 4, 0 }, { 'pet', 1, 8, 4 }, { 'sleep_sit', 1, 76, 0 }, FIRE(142), GLOW(142), SNORE(112, -82) },
    -- the boy under the petal blanket: his head again over its end (the lying boy's left half: 2 'frames');
    -- the dog close in front of the blanket's end
    cherry = { { 'sleep_lie', 1, 15, 0 }, { 'sleep_blanket', 1, 47, 2 }, { 'sleep_head', 1, 15, 0 }, { 'pet', 1, 131, 4 }, SNORE(41, -56) },
    -- the awning whole on the screen, both its poles seen
    desert = { { 'sleep_awning', 1, -2, 0 }, { 'sleep_sit', 1, 17, 0 }, FIRE(71), { 'pet', 1, 137, 4 }, GLOW(71), SNORE(53, -82) },
    -- the boy lying inside the igloo, his head in its doorway
    snow = { { 'sleep_igloo_in', 1, 77, -8 }, { 'sleep_lie_in', 1, 77, -7 }, { 'sleep_igloo', 1, 5, -6 }, { 'pet', 1, 140, 8 }, SNORE(103, -52) },
    -- the boy in the hammock: the hammock again over him
    jungle = { { 'sleep_hammock', 1, 4, 0 }, { 'sleep_lie', 1, 34, -17 }, { 'sleep_hammock', 1, 4, 0 }, { 'pet', 1, 142, 4 },
      SNORE(56, -64) },
    -- the boy's feet behind the lantern
    ocean = { { 'sleep_mat', 1, 14, 0 }, { 'sleep_lie', 1, 20, -6 }, { 'sleep_lantern', 1, 101, 0 }, { 'pet', 1, 137, 4 }, LAMP_GLOW(101), SNORE(46, -62) },
    never = { { 'sleep_lie', 1, 6, 0 }, { 'sleep_lantern', 1, 104, 0 }, { 'pet', 1, 140, 4 }, LAMP_GLOW(104), SNORE(32, -56) },
    endless = { { 'sleep_sit', 1, 18, 0 }, { 'sleep_lantern_v', 1, 80, 0 }, { 'pet', 1, 128, 4 }, LAMP_GLOW(80, true), SNORE(54, -82) },
    -- the small leaf shelter on the grass (its shadow under it), the boy lying in it (his thick outline a little below
    -- its floor, as in the other camps; its front again over him: his head under its lantern, his legs inside), the dog
    -- curled by it
    forest = { { 'sleep_shadow', 1, 10, 5 }, { 'sleep_shelter', 1, 14, -1 }, { 'sleep_lie', 1, 48, 1 }, { 'sleep_shelter_front', 1, 14, -1 },
      { 'pet', 1, 140, 2 }, { 'sleep_glow', 1, 14 + 54 - 60, 7, opa = FLAME, every = 2 }, SNORE(88, -62) },
    lush = { { 'sleep_sit', 1, 18, 0 }, { 'sleep_lantern', 1, 80, 0 }, { 'pet', 1, 128, 4 }, LAMP_GLOW(80), SNORE(54, -82) },
    mine = { { 'sleep_sit', 1, 18, 0 }, { 'sleep_lantern', 1, 80, 0 }, { 'pet', 1, 128, 4 }, LAMP_GLOW(80), SNORE(54, -82) },
  },
  camp_sink = 5, -- the camps this far below the figures' feet line: lying and sitting in the ground, not on its edge
  feet = 408, -- the figures' feet line as built (the plains'; each world moves them onto its floor)
  edge_w = 40, -- the edge tap strips' width (they pan the scene; between them PLAY)
  tilt_full = 3, -- m/s^2 change (about 18 degrees) for the full shift
  tilt_dead = 0.06, -- deadzone: a change under ~1 degree leaves the layers still (sensor wobble)
  tilt_settle = 0.02, -- baseline follow rate per reading (~7 s): a still wrist drifts back to centre
  hero_x = 28, pet_x = 124,
  figure = { bands = 'app.content.face_bands', prefix = 'face' },
  love = { 100, 58 }, -- the heart: x, bottom above the feet line
  hop = { 0, -4, -8, -11, -12, -11, -8, -4, 0 },
  steps_cy = 44, steps_gap = 7, -- steps at the top: feet icon and number centred on this line, gap between
  -- clock and date as in the preview: the clock ~25 px from each screen edge, the date caps ~15 px (Cantarell 20 pt)
  clock_y = 67, clock_gap = { 5, 7 }, -- gaps between the digits, around the colon
  date_cy = 126,
  food = 5, food_y = 452, batt_y = 486, -- food strip and battery at the bottom, on dark backings
  batt_fill = { 5, 13 }, -- the full battery's bar: first column, width (batt_f)
}
