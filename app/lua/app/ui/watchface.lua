-- TimeCraft watchface scene (owner pick: proposal 6; native-resolution art since v0.3).
-- Top bar (battery, steps) · two-row block clock (stone hours, wood minutes; glowing minutes and
-- lanterns at night) · date plaque · home scene (home slot, hero outfit, chosen pet) on parallax
-- layers · PLAY button with an emerald badge · hearts strip · crystal cave band in the rounded bottom.
-- Layout in screen pixels (212x520); sprites are drawn 1:1 (no texel upscaling).
local clock = require('app.domain.clock')
local appearance = require('app.domain.appearance')
local WORLDS = require('app.content.worlds')
local Figure = require('app.ui.hero_figure')
local WF = require('app.content.wf_bands')

local M = {}
local EMPTY = {}
local GLINT = { 0, 1, 2, 1, 0 } -- glint strip frame per step of its flash (nil: dark)

-- sky bands (top -> bottom), posterized like the art bible's dusk/day boards
local SKY = {
  day = { 0x2F7FD0, 0x3486D1, 0x398ED3, 0x3F96D4, 0x449DD5, 0x4AA5D6, 0x4FACD7, 0x55B4D8, 0x5CBBD8, 0x6AC3DB, 0x7DCCDF, 0x93D6E3, 0xA8E0E8 },
  night = { 0x070B1E, 0x0A0F25, 0x0C132C, 0x0F1733, 0x111B3A, 0x141F45, 0x172449, 0x1A294F, 0x1E2E55, 0x21335B, 0x253760, 0x283C65, 0x2A3A6A },
}
local GROUND = { day = 0x342521, night = 0x14121E }
-- night veil (v0.6.21): colour and strength (% at full night) of the dark blue veil over the land;
-- under water its own colour and strength
local VEIL_C, VEIL_PCT, SEA_C, SEA_PCT = 0x001464, 58, 0x040C26, 60
-- on land the veil starts at a sky band edge just above the mountains' highest reach (layer top 236
-- less the tilt): the stars and the moon above it stay bright, those lower sit behind the mountains
local VEIL_TOP = 216
-- the night sky bands below VEIL_TOP as painted under the veil, so that with it they show SKY.night
local function unveil(c)
  local a, o = VEIL_PCT / 100, 0
  for sh = 16, 0, -8 do
    local v = (((c >> sh) & 255) - ((VEIL_C >> sh) & 255) * a) / (1 - a)
    o = o | (math.max(0, math.min(255, math.floor(v + 0.5))) << sh)
  end
  return o
end
local BAND_H = 24
local STAR_XY = { { 14, 18 }, { 40, 8 }, { 70, 30 }, { 104, 16 }, { 136, 28 }, { 170, 12 }, { 196, 34 },
  { 8, 150 }, { 26, 200 }, { 198, 140 }, { 18, 110 }, { 190, 196 }, { 120, 250 }, { 60, 246 }, { 160, 236 }, { 30, 262 } }

--- @param L table layout (app/lua/app/content/layout_*.lua)
--- @param text table pixel text at x2; opts.big: pixel text for PLAY; opts.look: appearance overrides
function M.new(P, L, assets, text, loc, opts)
  opts = opts or {}
  local look = appearance.merge(opts.look)
  local big = opts.big or text
  local self = { tick = 0, phase = nil, night = -1, data = {}, look = look }
  -- night by veil (v0.6.21): no night copies of the landscape packaged -> at night a dark blue
  -- veil covers the land; the home, hero and pet keep their night pictures above it
  local VEIL = not assets['l_mtn_n']
  local W = P.W
  local function size(n) local a = assets[n] return a and a[1] or 0, a and a[2] or 0 end
  -- y of a text whose capital letters are centred on `cy` (cap = { first ink row, height })
  local function capY(cy, t)
    local c = (t or text).cap or { 0, (t or text):height() }
    return cy - c[1] - c[2] // 2
  end

  local root = P.box(nil, 0, 0, W, P.H, 0x000000)
  self.root = root

  -- Day and night cross-fade: the day scene is the base, night art lies on top of it and its
  -- opacity follows clock.night_level (dusk and dawn last an hour). Night-only extras fade with it.
  local fade = {}   -- night overlays: { o, kind = 'img'|'box', base } faded by the night level
  local dayOnly = {} -- day extras faded out at night
  -- ramp: { from, to } part of the night level over which the object appears (default 0..1);
  -- solid things like lanterns switch on within a short ramp instead of showing half-transparent
  local function night(o, kind, base, ramp)
    fade[#fade + 1] = { o = o, kind = kind or 'img', base = base or 255, ramp = ramp or { 0, 1 } }
    return o
  end
  local function day(o) dayOnly[#dayOnly + 1] = o return o end
  -- Big art (landscape layers, home, minute digits) is swapped at mid-dusk, not cross-faded:
  -- two sets of large RLE images at once overflow the band's image cache, re-decoding them every
  -- frame starves the UI thread and the watchdog resets the band (seen on v0.3.2).
  local under = {}
  local function base(o) under[#under + 1] = o return o end
  local SWAP = { 0.499, 0.5 }
  local function swap(o) return night(o, 'img', 255, SWAP) end

  -- sky and deep ground (night bands are boxes over the day bands)
  local function sky(ph)
    local g = P.box(root, 0, 0, W, (#SKY.day + 4) * BAND_H)
    for i, c in ipairs(SKY[ph]) do -- the last band runs down behind the layers (no gaps)
      if ph == 'night' and VEIL and (i - 1) * BAND_H >= VEIL_TOP then c = unveil(c) end
      local b = P.box(g, 0, (i - 1) * BAND_H, W, i == #SKY[ph] and 5 * BAND_H or BAND_H, c)
      if ph == 'night' then night(b, 'box', 100) end
    end
    return g
  end
  sky('day')
  self.nightSky = sky('night')
  -- World backdrop (v0.6.5-0.6.10): the plains (l_<layer>_<d|n>) or a world's set
  -- (w_<world>_<layer>_<d|n>; the second underground strip reuses the underground). A world's
  -- meadow is drawn meadow_dy higher or lower so its ground line is where the plains have it.
  -- Underground worlds and space have their own painted backdrop instead of the sky (rock with
  -- ores above the clock; space with a planet): no sun, moon or clouds, stars only in space;
  -- underground has no day and night (the day layers both times, lamps still light up) and a
  -- cave home instead of the cabin. Everything is built once; set_world() changes image sources
  -- and visibility in place (objects are never deleted on the band).
  -- backdrop slot (above the sky boxes, below everything else); its picture is set per world
  local bdImg = P.image(root, 0, 0, 'star')
  P.visible(bdImg, false)
  -- sun, moon and clouds; stars (night) in their own holder: space keeps them
  local skyThings = P.box(root, 0, 0, W, 300)
  local starHolder = P.box(root, 0, 0, W, 300)
  P.box(root, 0, L.ground_fill_y, W, P.H - L.ground_fill_y, GROUND.day)
  night(P.box(root, 0, L.ground_fill_y, W, P.H - L.ground_fill_y, GROUND.night), 'box', 100)

  -- world life (v0.6.14): moving things of each world (layout `life`), all built once; set_world
  -- shows the current world's
  local lifeBox = P.box(root, 0, 0, W, 400)
  self.life = {}
  for wname, list in pairs(L.life or {}) do
    local set = {}
    for i, sp in ipairs(list) do
      local o = P.image(lifeBox, sp[3], sp[4], sp[1])
      local ow, oh = size(sp[1])
      P.visible(o, false)
      set[i] = { o = o, kind = sp[2], x = sp[3], y = sp[4], a = sp[5], b = sp[6], c = sp[7], w = ow, h = oh, ph = i * 1.7, t = i * 37 }
    end
    self.life[wname] = set
  end
  self.lifeBox = lifeBox

  -- stars and moon (night), sun and clouds (day); sun and moon travel along a sky arc with time
  local function nightSky(holder, things)
    local starLayer = P.box(holder, 0, 0, W, 300)
    self.starLayer = starLayer
    self.stars = {}
    for i, p in ipairs(STAR_XY) do self.stars[i] = P.image(starLayer, p[1], p[2], 'star') end
    self.moonGlow = P.image(things, 0, 0, 'glow_m')
    self.moon = P.image(things, 0, 0, 'moon')
  end
  nightSky(starHolder, skyThings)
  self.sun = P.image(skyThings, 0, 0, 'sun')
  self.clouds = {}
  for i, c in ipairs(L.clouds) do
    self.clouds[i] = { o = day(P.image(skyThings, c[1], c[2], c[3])), x = c[1], y = c[2], v = c[4], extra = c[5] }
  end

  -- parallax layers (one group per layer; the meadow group also carries the home and characters);
  -- still scene on the main view (owner: no left-right pan), layers centred on the screen
  self.layers = {}
  local stage, stageW
  for _, spec in ipairs(L.layers) do
    local name, top, rx, ry = spec[1], spec[2], spec[3], spec[4] or 0
    local w, h = size('l_' .. name .. '_d')
    local extra = name == L.meadow and L.meadow_extra or 0
    local g = P.box(root, -(w - W) // 2, top - extra, w, h + extra)
    local ly = { g = g, name = name, w = w, extra = extra, x0 = -(w - W) // 2, y0 = top - extra, rx = rx, ry = ry }
    if VEIL then
      ly.d = P.image(g, 0, extra, 'l_' .. name .. '_d')
    else
      ly.d = base(P.image(g, 0, extra, 'l_' .. name .. '_d'))
      ly.n = swap(P.image(g, 0, extra, 'l_' .. name .. '_n'))
    end
    self.layers[#self.layers + 1] = ly
    if name == L.meadow then stage, stageW = g, w self.meadowLy = ly end
  end

  -- stage on the meadow (group-local coordinates)
  local GROUND_Y = L.ground_y -- feet line inside the meadow group
  local cx = (stageW - W) // 2 -- screen x -> group x
  local lw, lh = size('glow_w')
  self.lights = {}
  -- the cabin with its window lights and chimney smoke, in one group (hidden in cave worlds)
  local cabin = P.box(stage, 0, 0, stageW, GROUND_Y + L.meadow_extra)
  local function place(name, sx, bottom, parent)
    local _, h = size(name)
    return P.image(parent or cabin, sx + cx, bottom - h, name), sx + cx, bottom - h
  end
  local function light(x, y, base, parent)
    local l = { o = P.image(parent or cabin, x - lw // 2, y - lh // 2, 'glow_w'), base = base, seed = #self.lights + 1 }
    self.lights[#self.lights + 1] = l
  end

  -- home slot: the default cabin (kit-built homes from painted parts come with the Home module)
  local _, cabH = size('cabin_d')
  local homeBottom = GROUND_Y + L.home_drop
  local cabinD, cabinN = base((place('cabin_d', L.home_x, homeBottom)))
  local function nightCabin(parent)
    cabinN = swap((place('cabin_n', L.home_x, homeBottom, parent)))
    for _, wl in ipairs(L.window_lights) do light(L.home_x + cx + wl[1], homeBottom - cabH + wl[2], 120, parent) end
  end
  if not VEIL then nightCabin(cabin) end
  -- cave home slot (underground worlds): its picture is set per world
  local caveHome = P.image(stage, 0, 0, 'star')
  P.visible(caveHome, false)

  -- chimney smoke: puffs rise, drift with the wind, grow and fade (three sprite sizes per puff)
  local chX, chY = L.home_x + cx + L.chimney[1], homeBottom - cabH + L.chimney[2]
  self.smoke = {}
  for i = 1, L.smoke_puffs do
    local p = { s = {}, phase = (i - 1) * L.smoke_life // L.smoke_puffs }
    for j, n in ipairs({ 'smoke_s', 'smoke_m', 'smoke_l' }) do
      local w = size(n)
      p.s[j] = { o = P.image(cabin, chX - w // 2, chY - w // 2, n), r = w // 2 }
    end
    self.smoke[i] = p
  end
  self.chimney = { chX, chY }

  --- Show a world (an id of app.content.worlds; unknown or not packaged: the plains).
  function self:set_world(biome)
    local world = WORLDS[biome] and (assets['w_' .. biome .. '_mea_d'] or assets['w_' .. biome .. '_mea_n']) and biome or nil
    if (world or 'plains') == self.world then return end
    self.world = world or 'plains'
    local Wd = world and WORLDS[world] or {}
    local sky = Wd.sky and assets['w_' .. world .. '_sky'] and Wd.sky or nil
    if sky then
      local bw = size('w_' .. world .. '_sky')
      P.src(bdImg, 'w_' .. world .. '_sky')
      P.move(bdImg, -(bw - W) // 2, 0)
    end
    P.visible(bdImg, sky ~= nil)
    P.visible(skyThings, sky == nil)
    P.visible(starHolder, sky ~= 'cave' and sky ~= 'water')
    local function img(name, s)
      if not world then return 'l_' .. name .. '_' .. s end
      if Wd.sky == 'cave' or Wd.sky == 'water' then s = 'd' end -- no day and night down there
      if Wd.sky == 'space' then s = 'n' end -- space: always night
      return 'w_' .. world .. '_' .. name .. '_' .. s
    end
    for _, ly in ipairs(self.layers) do
      -- under water the backdrop is the whole view behind the ground (no mountains, no forest)
      local hidden = (Wd.far_off and ly.name == 'mtn') or (Wd.sky == 'water' and (ly.name == 'mtn' or ly.name == 'for'))
      P.visible(ly.g, not hidden)
      ly.ox, ly.oy = 0, 0 -- (the endless drift)
      P.move(ly.g, ly.x0 + (ly.tx or 0), ly.y0 + (ly.ty or 0))
      if ly == self.meadowLy and self.nightStage then P.move(self.nightStage, ly.x0 + (ly.tx or 0), ly.y0 + (ly.ty or 0)) end
      if not hidden then
        local _, h = size(img(ly.name, 'd'))
        local dy = (world and ly.name == L.meadow) and Wd.meadow_dy or 0
        P.guard(function() ly.g:set({ h = h + ly.extra + math.max(0, dy) }) end)
        P.src(ly.d, img(ly.name, 'd'))
        P.move(ly.d, 0, ly.extra + dy)
        if ly.n then
          P.src(ly.n, img(ly.name, 'n'))
          P.move(ly.n, 0, ly.extra + dy)
        end
      end
    end
    local home = Wd.home and assets['w_' .. world .. '_home'] and 'w_' .. world .. '_home' or nil
    P.visible(cabin, home == nil)
    if self.nightCabin then P.visible(self.nightCabin, home == nil) end
    P.visible(caveHome, home ~= nil)
    if home then
      local hw, hh = size(home)
      P.src(caveHome, home)
      P.move(caveHome, L.home_x + (152 - hw) // 2 + cx, homeBottom - hh)
    end
    self.smokeOn = home == nil
    self.noTint = Wd.sky == 'cave' or Wd.sky == 'space' or Wd.sky == 'water'
    self.sea = Wd.sky == 'water'
    -- the veil: under water always (the sea's own), on land only when the landscape has no night copies
    self.veilPct = self.sea and SEA_PCT or (VEIL and not (Wd.sky == 'cave' or Wd.sky == 'space')) and VEIL_PCT or 0
    P.fill(self.veil, self.sea and SEA_C or VEIL_C)
    local vy = self.sea and 0 or VEIL_TOP
    P.move(self.veil, 0, vy)
    P.height(self.veil, P.H - vy)
    self:veil_set()
    for _, o in ipairs(self.charN or {}) do P.visible(o, not self.noTint and (self.night or 0) > 0) end
    P.visible(cabinD, self.noTint or (self.night or 0) < 0.5)
    for wname, set in pairs(self.life) do
      for _, t in ipairs(set) do P.visible(t.o, wname == self.world and t.kind ~= 'shade') end
    end
    P.visible(self.flyLayer, not (L.no_flies or {})[self.world])
    -- the cloudier worlds show the extra clouds
    local cloudy = (L.cloudy or {})[self.world]
    for _, c in ipairs(self.clouds) do if c.extra then P.visible(c.o, cloudy and true or false) end end
    -- the glints sit on this world's crystals
    local at = world and Wd.sparkles or WORLDS.plains_sparkles
    for i, sp in ipairs(self.sparks or {}) do
      local p = at[i]
      sp.on = p ~= nil
      if not sp.on then P.visible(sp.box, false) end
      if p then P.move(sp.box, p[1] - self.sparkGW // 2, p[2] - self.sparkGH // 2) end
    end
  end
  self.world = 'plains'
  self.veilPct = VEIL and VEIL_PCT or 0 -- (the plains: set_world returns early for them)
  self.smokeOn = true

  -- pet: strip of frames (sit, wag, jump, sleep)
  local petImg = 'pet_' .. look.pet
  local petW, petH = size(petImg)
  self.petFW = petW // L.pet_frames
  self.petClip = P.box(stage, L.pet_x + cx, GROUND_Y + L.char_drop - petH, self.petFW, petH)
  self.petStrip = P.image(self.petClip, 0, 0, petImg)
  -- night: the same frames tinted (tools/night_grade.py), faded in over the day ones
  if not VEIL then self.petStripN = night(P.image(self.petClip, 0, 0, petImg .. '_n')) end
  -- in the worlds where night does not darken (caves, space; under water the sea veil darkens them
  -- instead: owner v0.6.15-16) the hero, the pet and the cabin keep their day colours: their night
  -- copies stay hidden there
  self.charN = {}
  local function charTint()
    if not self.noTint then return end
    for _, o in ipairs(self.charN) do P.visible(o, false) end
    P.visible(cabinD, true)
  end
  self.charTint = charTint

  -- hero: the same boy as in the game, wearing the armour he wears there (owner v0.6.10: what
  -- the hero wears shows everywhere, the watchface first), at his own pixels (wf_ bands)
  self.hero = Figure.new(P, stage, L.hero_x + cx, GROUND_Y + L.char_drop - WF.h, WF, 'wf', look.armor)
  -- his night copy (wfn_ bands, tinted), faded in over him; both move together
  local function nightChars(parent)
    self.heroN = Figure.new(P, parent, L.hero_x + cx, GROUND_Y + L.char_drop - WF.h, WF, 'wfn', look.armor)
    for _, o in pairs(self.heroN.imgs) do night(o) self.charN[#self.charN + 1] = o end
  end
  if not VEIL then
    nightChars(stage)
    self.charN[#self.charN + 1] = self.petStripN
    self.charN[#self.charN + 1] = cabinN
  end

  -- the night veil (v0.6.21; under water since v0.6.16): a dark blue box over the land, below the
  -- fireflies, glints and the HUD; on land from VEIL_TOP down. Above it: a copy of the meadow
  -- group with the night pictures of the cabin (lit windows), the hero and the pet
  self.veil = P.box(root, 0, VEIL_TOP, W, P.H - VEIL_TOP, VEIL_C, 0)
  P.visible(self.veil, false)
  if VEIL then
    local m = self.meadowLy
    local ns = P.box(root, m.x0, m.y0, stageW, GROUND_Y + L.meadow_extra + 40)
    self.nightStage = ns
    self.nightCabin = P.box(ns, 0, 0, stageW, GROUND_Y + L.meadow_extra)
    nightCabin(self.nightCabin)
    local pc = P.box(ns, L.pet_x + cx, GROUND_Y + L.char_drop - petH, self.petFW, petH)
    self.petStripN = night(P.image(pc, 0, 0, petImg .. '_n'))
    nightChars(ns)
    self.charN[#self.charN + 1] = self.petStripN
    self.charN[#self.charN + 1] = cabinN
  end

  -- fireflies (night) over the meadow
  local flyLayer = P.box(root, 0, 300, W, 120)
  self.flyLayer = flyLayer
  self.flies = {}
  for i, f in ipairs(L.flies) do
    self.flies[i] = { o = P.image(flyLayer, f[1], f[2] - 300, 'firefly'), x = f[1], y = f[2] - 300, ph = i * 1.3 }
  end

  -- glints over the crystals of the underground (v0.6.12, owner: every world's minerals glint):
  -- a four-point star grows and fades (strip glint: small, medium, large) in a clip, each crystal
  -- in its own moment; each world has its own crystals (set_world places them, up to six)
  self.sparks = {}
  local gw, gh = size('glint')
  gw = gw // 3
  for i = 1, 6 do
    local at = WORLDS.plains_sparkles
    local sp = at[i] or at[1]
    local box = P.box(root, sp[1] - gw // 2, sp[2] - gh // 2, gw, gh)
    self.sparks[i] = { box = box, img = P.image(box, 0, 0, 'glint'), on = at[i] ~= nil }
    P.visible(box, false)
  end
  self.sparkGW, self.sparkGH = gw, gh


  -- top bar: battery (left) and steps (right), inside the rounded top
  local BAR = L.bar_cy -- steps: feet icon + number, centred at the top
  local fw, fh = size('feet')
  self.feet = P.image(root, 0, BAR - fh // 2, 'feet')
  self.steps = text:text(root, W - L.bar_margin, capY(BAR), '')

  -- clock: two rows (HH stone, MM wood / glowing at night), x3 digit strips in clip boxes
  local dw, dh = size('dig_stone')
  local DW = dw // 10
  local rowW = 2 * DW + L.clock_gap
  local x0 = (W - rowW) // 2
  local y1 = L.clock_y
  local y2 = y1 + dh + L.clock_row_gap
  -- night: warm glow behind the minutes and two lanterns hanging from the clock blocks
  local g4w, g4h = size('glow_w40')
  self.digitGlow = {}
  for i = 1, 2 do
    local gx = x0 + (i - 1) * (DW + L.clock_gap) + DW // 2 - g4w // 2
    self.digitGlow[i] = P.image(root, gx, y2 + dh // 2 - g4h // 2, 'glow_w40')
  end
  local lanW = size('lantern_r')
  local ly = y2 + L.lantern_dy
  self.lanternGlow = {
    P.image(root, x0 - lanW + 11 - lw // 2, ly + 38 - lh // 2, 'glow_w'),
    P.image(root, x0 + rowW + lanW - 11 - lw // 2, ly + 38 - lh // 2, 'glow_w'),
  }
  night(P.image(root, x0 - lanW, ly, 'lantern_l'), 'img', 255, { 0.4, 0.55 })
  night(P.image(root, x0 + rowW, ly, 'lantern_r'), 'img', 255, { 0.4, 0.55 })
  self.digit = {}
  local slots = { { x0, y1 }, { x0 + DW + L.clock_gap, y1 }, { x0, y2 }, { x0 + DW + L.clock_gap, y2 } }
  for i, s in ipairs(slots) do
    local clip = P.box(root, s[1], s[2], DW, dh)
    if i <= 2 then
      self.digit[i] = { P.image(clip, 0, 0, 'dig_' .. look.digits_h) }
    else
      self.digit[i] = { base(P.image(clip, 0, 0, 'dig_' .. look.digits_m)),
        swap(P.image(clip, 0, 0, 'dig_' .. look.digits_m_night)) }
    end
  end
  self.digitW = DW

  -- date plaque with a calendar icon
  local plW, plH = size('plaque')
  local plY = L.plaque_y
  P.image(root, (W - plW) // 2, plY, 'plaque')
  local cw, ch = size('calendar')
  self.cal = P.image(root, 0, plY + (plH - ch) // 2, 'calendar')
  self.date = text:text(root, 0, capY(plY + plH // 2), '')

  -- PLAY button (narrower than v0.1: margins left/right); the pickaxe is part of the button art
  local btnW, btnH = size('btn')
  local btnX, btnY = (W - btnW) // 2, L.button_y
  self.play = P.box(root, btnX, btnY, btnW, btnH)
  self.playUp = P.image(self.play, 0, 0, 'btn')
  self.playDown = P.image(self.play, 0, 0, 'btn_p')
  P.visible(self.playDown, false)
  local labelL = btnW * 42 // 100 -- right of the pickaxe icon
  -- break: grey button with an hourglass and the word for break (GDD 04: static, no countdown)
  self.playRest = P.image(self.play, 0, 0, 'btn_break')
  P.visible(self.playRest, false)
  self.playText = big:text(self.play, labelL + (btnW - labelL - 8) // 2, capY(btnH // 2 - 1, big), loc.play, 'center')
  -- during the break the hourglass is followed by the static return time (GDD 05: a still clock,
  -- never a countdown); the word for break does not fit the button
  -- (v0.6.24: centred in the break button's own width, right of its hourglass: the break button is
  -- narrower than PLAY, the time ran out of it)
  local rbW = size('btn_break')
  self.restText = big:text(self.play, (44 + rbW - 10) // 2, capY(btnH // 2 - 1, big), '', 'center')
  P.visible(self.restText.holder, false)
  function self:set_rest(on, back_at)
    on = on and true or false
    if on then self.restText:set(back_at or '') end
    if on == self.resting then return end
    self.resting = on
    P.visible(self.playRest, on)
    P.visible(self.playUp, not on)
    P.visible(self.playDown, false)
    P.visible(self.playText.holder, not on)
    P.visible(self.restText.holder, on)
  end

  -- emerald badge on the top-right corner of the button
  -- three parts: its right end stays put, the middle widens to fit the number
  local blW, bgH = size('badge_l')
  local brW = size('badge_r')
  local bmMax = size('badge_m')
  local bgRight, bgY = btnX + btnW + L.badge_dx + L.badge_w, btnY + L.badge_dy
  self.badge = { right = bgRight, lw = blW, rw = brW, max = bmMax, pad = L.badge_pad }
  self.badgeL = P.image(root, 0, bgY, 'badge_l')
  self.badgeMid = P.box(root, 0, bgY, 1, bgH) -- clip window over the stretched middle
  P.image(self.badgeMid, 0, 0, 'badge_m')
  self.badgeR = P.image(root, 0, bgY, 'badge_r')
  self.emeralds = text:text(root, 0, capY(bgY + bgH // 2), '', 'center')

  -- hearts strip under the button (well-being: filled by feeding in the game, never lost)
  local hw, hh = size('heart_f')
  local stripW = L.hearts * hw + (L.hearts - 1) * 4 + 16 -- hearts strip
  local sy = btnY + btnH + L.hearts_gap
  P.box(root, (W - stripW) // 2, sy, stripW, hh + 8, 0x000000, 45, (hh + 8) // 2)
  self.hearts = {}
  for i = 1, L.hearts do
    local x, y = (W - stripW) // 2 + 8 + (i - 1) * (hw + 4), sy + 4
    self.hearts[i] = { f = P.image(root, x, y, 'heart_f'), e = P.image(root, x, y, 'heart_e') }
  end

  -- battery: icon centred under the hearts; the fill shows the level
  local bw, bh = size('batt_f')
  local bx0, by0 = (W - bw) // 2, sy + hh + 8 + L.batt_gap
  P.box(root, bx0 - 6, by0 - 3, bw + 12, bh + 6, 0x000000, 45, (bh + 6) // 2) -- same backing as the hearts
  self.battF = P.image(root, bx0, by0, 'batt_f')
  self.battL = P.image(root, bx0, by0, 'batt_l')
  P.visible(self.battL, false)
  -- level: a dark cover slides over the green fill from the right (fill area inside the icon)
  self.battFill = { x = bx0 + 3, w = bw - 8 }
  self.battCover = P.box(root, bx0 + 3, by0 + 4, 1, bh - 8, 0x1E2A1E)

  -- tilt sensor: opened while the screen is on (closed on pause to save battery)
  function self:tilt_on() if not self.tilt or self.tilt.dead then self.tilt = P.tilt_open() end end
  function self:tilt_off() P.tilt_close(self.tilt) self.tilt = nil end
  self:tilt_on()

  -- day/night level 0..1: overlay opacities; extras hidden when fully faded (less to draw)
  --- the night veil's strength for the night level and the world
  function self:veil_set()
    local a = (self.veilPct or 0) * math.max(0, self.night or 0)
    P.visible(self.veil, a > 0)
    P.bg_opa(self.veil, a)
  end

  function self:set_night(nl)
    nl = math.floor(nl * 32 + 0.5) / 32 -- quantized: no restyling for tiny changes
    if nl == self.night then return end
    self.night = nl
    self.phase = nl >= 0.5 and 'night' or 'day'
    for _, f in ipairs(fade) do
      local a = math.max(0, math.min(1, (nl - f.ramp[1]) / (f.ramp[2] - f.ramp[1])))
      P.visible(f.o, a > 0)
      if f.kind == 'box' then P.bg_opa(f.o, f.base * a) else P.opa(f.o, f.base * a) end
    end
    self.lit = math.max(0, math.min(1, (nl - 0.4) / 0.15)) -- lamps and lantern glows switch on at dusk
    for _, o in ipairs(under) do P.visible(o, nl < SWAP[2]) end
    if self.charTint then self.charTint() end
    self:veil_set()
    for _, o in ipairs(dayOnly) do P.visible(o, nl < 1) P.opa(o, 255 * (1 - nl)) end
    for _, o in ipairs({ self.starLayer, self.flyLayer, self.moon, self.moonGlow }) do P.visible(o, nl > 0) end
    for _, o in ipairs(self.lanternGlow) do P.visible(o, nl > 0) end
    for _, o in ipairs(self.digitGlow) do P.visible(o, nl > 0) end
    for _, l in ipairs(self.lights) do P.visible(l.o, nl > 0) end
    P.visible(self.sun, nl < 1)
    P.opa(self.sun, 255 * (1 - nl))
    P.opa(self.moon, 255 * nl)
  end

  -- sun / moon position on the sky arc (centre of the sprite)
  function self:set_sky(body, f)
    local x, y = clock.arc(f, L.sky_arc[1], L.sky_arc[2], L.sky_arc[3], L.sky_arc[4])
    local o = body == 'sun' and self.sun or self.moon
    local w, h = size(body)
    P.move(o, x - w // 2, y - h // 2)
    if body == 'moon' then
      local gw2, gh2 = size('glow_m')
      P.move(self.moonGlow, x - gw2 // 2, y - gh2 // 2)
    end
    -- the other body stays below the horizon
    local other = body == 'sun' and self.moon or self.sun
    P.move(other, -100, -100)
    if body == 'sun' then P.move(self.moonGlow, -200, -200) end
  end

  local function put(t, x, s) t.x = x; t.str = nil; t:set(s) end

  function self:update(d)
    for k, v in pairs(d) do self.data[k] = v end
    local t = self.data
    if t.hour and t.min then
      local a, b, c, e = clock.digits(t.hour, t.min)
      for i, v in ipairs({ a, b, c, e }) do
        for _, img in ipairs(self.digit[i]) do P.move(img, -v * self.digitW) end
      end
      local month = t.month or 6
      self:set_night(clock.night_level(t.hour, t.min, month))
      self:set_sky(clock.sky(t.hour, t.min, month))
    end
    if t.day and t.month then
      local wd = clock.weekday(t.year or P.year(), t.month, t.day)
      -- the full date in the small font; the short form only if the full one would not fit
      -- (e.g. PONIEDZIAŁEK, 30 PAŹ when PAŹDZIERNIKA would not fit)
      local room = plW - 2 * L.plaque_pad
      local s = clock.date_long(loc, wd, t.day, t.month)
      if text:width(s) > room then s = clock.date_long(loc, wd, t.day, t.month, true) end
      if text:width(s) > room then s = clock.date_text(loc, wd, t.day, t.month) end
      -- the calendar icon shows only when it fits beside the date inside the plaque frame
      local tw = text:width(s)
      local withIcon = cw + 6 + tw <= plW - 2 * L.plaque_pad
      P.visible(self.cal, withIcon)
      local left = (W - (withIcon and (cw + 6 + tw) or tw)) // 2
      P.move(self.cal, left)
      put(self.date, withIcon and (left + cw + 6) or left, s)
    end
    if t.steps then
      local s = clock.group(t.steps)
      local tx = (W - (fw + 5 + text:width(s))) // 2 + fw + 5
      put(self.steps, tx, s)
      P.move(self.feet, tx - 5 - fw)
    end
    if t.batt then
      local low = t.batt <= 20
      local f = self.battFill
      local lit = math.max(1, f.w * math.min(100, t.batt) // 100)
      P.visible(self.battF, not low)
      P.visible(self.battL, low)
      P.visible(self.battCover, not low and lit < f.w)
      P.guard(function() self.battCover:set({ x = f.x + lit, w = math.max(1, f.w - lit) }) end)
    end
    local es = tostring(t.emeralds or look.emeralds)
    if es ~= self.emeralds.str then
      local B = self.badge
      local mid = math.max(B.pad * 2, math.min(B.max, text:width(es) + 2 * B.pad))
      local x = B.right - B.rw - mid - B.lw
      P.move(self.badgeL, x)
      P.guard(function() self.badgeMid:set({ x = x + B.lw, w = mid }) end)
      P.move(self.badgeR, x + B.lw + mid)
      self.emeralds.x = x + B.lw + mid // 2 - 2
      self.emeralds.str = nil
      self.emeralds:set(es)
    end
    local hearts = t.hearts or look.hearts
    for i, h in ipairs(self.hearts) do
      P.visible(h.f, i <= hearts)
      P.visible(h.e, i > hearts)
    end
  end

  -- animation step (~15 fps)
  function self:step()
    self.tick = self.tick + 1
    local k = self.tick
    -- hero: idle breathing + a happy hop every ~10 s
    local hp = k % 150 -- a hop every ~10 s
    local dy = L.hop[hp + 1] or 0
    for _, h in ipairs({ self.hero, self.heroN }) do
      h:breathe(dy == 0 and (k // 8) % 2 == 1)
      h:hop(dy)
    end
    -- pet: sleeps at night, happy while the hero hops, ears perk up every 3 s
    local df
    if self.phase == 'night' then df = 3
    elseif dy ~= 0 then df = 2
    elseif k % 45 < 8 then df = 1
    else df = 0 end
    P.move(self.petStrip, -df * self.petFW)
    if self.petStripN then P.move(self.petStripN, -df * self.petFW) end
    -- wrist tilt parallax (every 2nd frame), depth around the meadow: the meadow leans a little
    -- toward the lower side, forest and mountains swing the other way (more the farther they are).
    -- A slow baseline follows how the wrist is usually held, so changes of tilt show, and a still
    -- wrist drifts back to the centre.
    if self.tilt and k % 2 == 1 then
      local ax, ay = P.tilt_read(self.tilt)
      if ax then
        ay = ay or 0
        local f, b = self.tf, self.tb
        if not f then f = { ax, ay } b = { ax, ay } self.tf, self.tb = f, b end
        f[1] = f[1] + (ax - f[1]) * 0.35; f[2] = f[2] + (ay - f[2]) * 0.35
        b[1] = b[1] + (f[1] - b[1]) * L.tilt_settle; b[2] = b[2] + (f[2] - b[2]) * L.tilt_settle
        -- screen-space lean: right side down = +tx, top edge down (wrist toward you) = +ty
        local tx = math.max(-1, math.min(1, -(f[1] - b[1]) / L.tilt_full))
        local ty = math.max(-1, math.min(1, (f[2] - b[2]) / L.tilt_full))
        for _, ly in ipairs(self.layers) do
          ly.tx, ly.ty = math.floor(tx * ly.rx / 2 + 0.5), math.floor(ty * ly.ry / 2 + 0.5)
          P.move(ly.g, ly.x0 + ly.tx + (ly.ox or 0), ly.y0 + ly.ty + (ly.oy or 0))
        end
      end
    end
    -- chimney smoke (every 2nd frame)
    local life = L.smoke_life
    for _, p in ipairs(k % 2 == 0 and self.smokeOn and self.smoke or EMPTY) do
      local a = ((k + p.phase) % life) / life -- 0..1 age
      local size_i = a < 0.25 and 1 or (a < 0.6 and 2 or 3)
      local x = self.chimney[1] + math.floor(L.smoke_drift * a + 2 * math.sin(a * 9 + p.phase))
      local y = self.chimney[2] - math.floor(L.smoke_rise * a)
      local opa = (a < 0.6 and 210 or 210 * (1 - (a - 0.6) / 0.4)) * (1 - 0.35 * math.max(0, self.night))
      for j, sp in ipairs(p.s) do
        P.visible(sp.o, j == size_i)
        if j == size_i then
          P.move(sp.o, x - sp.r, y - sp.r)
          P.opa(sp.o, opa)
        end
      end
    end
    -- ore sparkles
    -- glints: every ~2.4 s each crystal flashes small, medium, large, medium, small (2 frames each)
    for i, sp in ipairs(k % 2 == 0 and self.sparks or EMPTY) do
      local t = ((k + i * 13) % 36) // 2
      local f = GLINT[t + 1]
      P.visible(sp.box, sp.on and f ~= nil)
      if sp.on and f then P.move(sp.img, -f * self.sparkGW, 0) end
    end
    local nl = math.max(0, self.night)
    if k % 2 == 0 then self:live(k, nl) end
    local nl = math.max(0, self.night)
    if nl > 0 and k % 3 == 0 then
      for i, s in ipairs(self.stars) do P.opa(s, nl * (120 + 135 * (((k + i * 7) // 5 + i) % 4) / 3)) end
      local lit = self.lit or 0
      for _, l in ipairs(self.lights) do P.opa(l.o, lit * (l.base + ((k * 37 + l.seed * 11) % 7) * 8)) end
      for i, g in ipairs(self.lanternGlow) do P.opa(g, lit * (170 + ((k * 29 + i * 5) % 7) * 10)) end
      for i, g in ipairs(self.digitGlow) do P.opa(g, nl * (150 + ((k * 23 + i * 3) % 5) * 12)) end
      P.opa(self.moonGlow, nl * 255)
      for _, f in ipairs(self.flies) do
        P.move(f.o, f.x + math.floor(8 * math.sin(k / 23 + f.ph)), f.y + math.floor(6 * math.sin(k / 17 + f.ph * 2)))
        P.opa(f.o, nl * (140 + 115 * (0.5 + 0.5 * math.sin(k / 9 + f.ph))))
      end
    end
    if nl < 1 then
      for _, c in ipairs(self.clouds) do
        c.x = c.x + c.v
        if c.x > W then c.x = -70 end
        P.move(c.o, math.floor(c.x))
      end
    end
  end

  --- the current world's moving things (every 2nd frame)
  function self:live(k, nl)
    local set = self.life[self.world]
    if not set then return end
    local dark = nl > 0.5 or self.world == 'endless'
    for _, t in ipairs(set) do
      local kind = t.kind
      if kind == 'drift' then
        local p = 40 + t.c * 7
        P.move(t.o, t.x + math.floor(t.a * math.sin(k / p + t.ph) + 0.5), t.y + math.floor(t.b * math.sin(k / (p * 1.3) + t.ph * 2) + 0.5))
      elseif kind == 'pass' or kind == 'swim' or kind == 'shade' then
        if kind == 'shade' then P.visible(t.o, dark) end
        t.cx = (t.cx or t.x) + t.a * 2
        if t.cx > W + 40 then t.cx = -t.w - 120 - (k % 7) * 30 end
        P.move(t.o, math.floor(t.cx), t.y + math.floor(t.b * math.sin(k / 19 + t.ph) + 0.5))
        if kind == 'shade' then P.opa(t.o, 150) end
        if kind == 'pass' then P.opa(t.o, 110) end
      elseif kind == 'rise' then
        t.cy = (t.cy or t.y) - t.a * 2
        if t.cy < -t.h then t.cy = 390 end
        P.move(t.o, t.x + math.floor(4 * math.sin(k / 15 + t.ph) + 0.5), math.floor(t.cy))
      elseif kind == 'drop' then
        -- waits, then falls faster and faster to y1; a short glow where it lands
        local cyc = (k + t.t) % 90
        local fall = cyc - 50
        if fall < 0 then P.visible(t.o, false)
        else
          local y = t.y + fall * fall // 3
          P.visible(t.o, y < t.a)
          P.move(t.o, t.x, math.min(y, t.a))
        end
      elseif kind == 'swing' then
        P.move(t.o, t.x + math.floor(t.a * math.sin(k / 23 + t.ph) + 0.5), t.y)
      elseif kind == 'fly' then
        P.move(t.o, t.x + math.floor(9 * math.sin(k / 21 + t.ph)), t.y + math.floor(7 * math.sin(k / 16 + t.ph * 2)))
        P.opa(t.o, 120 + math.floor(135 * (0.5 + 0.5 * math.sin(k / 8 + t.ph))))
      end
    end
    -- the endless: its islands (far and near layers) drift too, each its own way
    if self.world == 'endless' then
      for i, ly in ipairs(self.layers) do
        if ly.name == 'mtn' or ly.name == 'for' then
          ly.ox = math.floor((i == 1 and 6 or -4) * math.sin(k / (60 + i * 17)) + 0.5)
          ly.oy = math.floor((i == 1 and 3 or 5) * math.sin(k / (50 + i * 23) + i) + 0.5)
          P.move(ly.g, ly.x0 + (ly.tx or 0) + ly.ox, ly.y0 + (ly.ty or 0) + ly.oy)
        end
      end
    end
  end

  --- What the game changed (world, worn armour, pet): applied in place after playing.
  function self:set_look(over)
    for k, v in pairs(over or {}) do self.look[k] = v end
    self:set_world(self.look.biome)
    self.hero:set(self.look.armor)
    if self.heroN then self.heroN:set(self.look.armor) end
  end
  self:set_world(look.biome)

  return self
end

return M
