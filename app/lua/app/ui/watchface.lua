-- The watchface (v0.7.0, owner's preview art/reference/plains-preview.png): sky with drifting clouds
-- and the sun or moon on an arc, mountain and tree on wrist-tilt parallax, the ground, the boy (in
-- the armour he wears in the game), his dog and a floating heart, the clock on one line and the date,
-- steps at the top, food and battery at the bottom. At night every scene picture gets its dark shade and the sky its night gradient;
-- the clock, the date, steps, food and battery stay above it.
-- A tap on the lower scene opens the game. Layout: app/lua/app/content/layout_classic.lua.
local clock = require('app.domain.clock')
local Places = {}
Places.list = require('app.content.places')
for _, c in ipairs(Places.list) do for _, p in ipairs(c[4]) do Places[p[1]] = p end end
local appearance = require('app.domain.appearance')
local trim = require('app.content.trim') -- scene layers cut to their ink: where each lies in its full picture
local Figure = require('app.ui.hero_figure')
local SPARKLE = { 0, 1, 0, 2 } -- sun frame per step of its sparkle (the ring of dots)
local SHIMMER = { 0, 1, 2, 1 } -- moon frame per step (its ring of dots shimmers)
local TWINKLE = { -- star frames per step: a dot blinks, a cross flares up to its big frame
  dot = { 1, 1, 1, 1, 0, 0 }, cross = { 1, 1, 2, 3, 4, 3, 5, 1 } }
-- the shooting star's flight per step, by its frame (art/build_plains_core.sh): down-right steep, shallow,
-- down-left steep, shallow
local METEOR = { { 3, 6 }, { 6, 4 }, { -3, 6 }, { -6, 4 } }
local M = {}

function M.new(P, L, assets, text, loc, opts)
  opts = opts or {}
  local W, H = P.W, P.H
  local dateFont, stepsFont = opts.date or text, opts.steps or text
  if not getmetatable(L.scenes) then -- a world's scene is made when it is shown; only the shown one is kept
    local build = L.scenes -- (owner 2026-12-18: memory; the cherry grove's petal paths alone are 171 KB)
    L.scenes = setmetatable({}, { __index = function(t, k)
      if not build[k] then return nil end
      for j in pairs(t) do t[j] = nil end
      local sc = build[k]()
      rawset(t, k, sc)
      return sc
    end })
  end
  local self = { tick = 0, night = -1, asleep = 0, data = {}, look = appearance.merge(opts.look) }
  local function size(n) local a = assets[n] return a[1], a[2] end
  local function capY(cy, t) local c = t.cap or { 0, t:height() } return cy - c[1] - c[2] // 2 end

  local root = P.box(nil, 0, 0, W, H, 0x000000)
  self.root = root

  -- every picture in front of the sky has its night look <name>_n over it, faded in at night: the
  -- owner's night picture replaces the day one (first it fades in over the whole day picture, then
  -- the day one fades out under it: no sky shows through); the figures get their shape in the night
  -- colour over them (the sky has its own night gradient)
  -- (into the face's own lists, or while a world's scene is built into the scene's: it goes with it)
  self.shades, self.days, self.nights = {}, {}, {}
  local lists = self
  local function pic(x, y, name, parent, replaced)
    local w, h = size(name)
    local g = P.box(parent or root, x, y, w, h)
    -- a layer cut to its ink, maybe in two pieces (tools/trim_layers.py): the band decodes less
    local t = trim[name] or { 0, 0 }
    local day, night = P.image(g, t[1], t[2], name), P.image(g, t[1], t[2], name .. '_n')
    local pieces = { { day, night } }
    if t[3] then pieces[2] = { P.image(g, t[3], t[4], name .. '_b'), P.image(g, t[3], t[4], name .. '_b_n') } end
    for _, d in ipairs(pieces) do
      if replaced then
        lists.days[#lists.days + 1], lists.nights[#lists.nights + 1] = d[1], d[2]
      else
        lists.shades[#lists.shades + 1] = d[2]
      end
    end
    return g, day, night
  end
  -- animations: a strip of equal frames seen through a window one frame wide; a strip with night
  -- frames (<name>_n) has them replace the day ones like a picture's, or on a veiled layer laid over
  -- them as its veil
  local function put(o, f) P.src(o, f) P.move(o, assets[f][3] or 0, assets[f][4] or 0) end -- a frame file at its place
  -- (a big strip comes as one file a frame, <name>_f<i> and <name>_n_f<i>, each cut to what it draws
  -- (its x, y in the frame: assets [3], [4]): the band decodes a picture whole, only the frame shown)
  local function strip(parent, x, y, name, frames, veil)
    local files = assets[name .. '_f0'] and name
    local first = files and name .. '_f0' or name
    local w, h = size(first)
    if files then -- the box holds every frame
      w, h = 0, 0
      for i = 0, frames - 1 do
        local a = assets[name .. '_f' .. i]
        w, h = math.max(w, (a[3] or 0) + a[1]), math.max(h, (a[4] or 0) + a[2])
      end
    else
      x, y = x + (assets[name][3] or 0), y + (assets[name][4] or 0) -- the columns and rows cut off (build)
      w = w // frames
    end
    local s = { w = w, veil = veil, x = x, y = y, files = files }
    s.g = P.box(parent, x, y, s.w, h)
    s.img = P.image(s.g, 0, 0, first)
    if files then put(s.img, first) end
    if assets[name .. '_n'] or assets[name .. '_n_f0'] then
      s.nimg = P.image(s.g, 0, 0, files and name .. '_n_f0' or name .. '_n')
      if files then put(s.nimg, name .. '_n_f0') end
      if veil then
        lists.shades[#lists.shades + 1] = s.nimg
      else
        lists.days[#lists.days + 1], lists.nights[#lists.nights + 1] = s.img, s.nimg
      end
    end
    return s
  end
  local function frame(s, n)
    if s.files then
      put(s.img, s.files .. '_f' .. n)
      if s.nimg then put(s.nimg, s.files .. '_n_f' .. n) end
      return
    end
    P.move(s.img, -n * s.w)
    if s.nimg then P.move(s.nimg, -n * s.w) end
  end

  -- the sky (plains): the day gradient, the night one fading in over it (strips repeated across the
  -- screen, dithered for the 16-bit screen by art/build_plains.sh), stars, sun, moon and clouds
  local function sky(parent)
    local function grad(name)
      local g, imgs = P.box(parent, 0, 0, W, H), {}
      for x = 0, W - 1, size(name) do imgs[#imgs + 1] = P.image(g, x, 0, name) end
      return g, imgs
    end
    grad('sky_day')
    self.nightSky, self.nightImgs = grad('sky_night')
    local things = P.box(parent, 0, 0, W, H)
    self.stars = {}
    for i, p in ipairs(L.stars) do
      self.stars[i] = strip(things, p[1], p[2], 'stars', 6)
      self.stars[i].frames = p[3] and TWINKLE.cross or TWINKLE.dot
      frame(self.stars[i], 1)
    end
    self.sun, self.moon = strip(things, 0, 0, 'sun', 3), strip(things, 0, 0, 'moon', 3)
    self.meteor = strip(things, 0, 0, 'meteor', 4)
    P.visible(self.meteor.g, false)
    self.clouds = {}
    for i, c in ipairs(L.clouds) do
      self.clouds[i] = { o = pic(c[1], c[2], c[3], things, true), x = c[1], y = c[2], v = c[4], v0 = c[4], w = size(c[3]),
        h = select(2, size(c[3])) }
    end
  end

  -- the chosen world's scene (only it is built: a switch deletes the old world's first, owner
  -- 2026-12-17 — the band restarted on some switches): layers { image, left, top, tilt shift x, pan x },
  -- the figures' feet on the last (front) picture's floor; the scene's animations (layout: anims) on
  -- their layers; built into holders made here, so it stays under the figures (near: over them)
  local bands = require(L.figure.bands)
  local feet = L.feet
  self.skyG = P.box(root, 0, 0, W, H) -- one sky under the worlds that have one (plains, snow)
  sky(self.skyG)
  local sceneHolder = P.box(root, 0, 0, W, H)
  -- the figures stand on the front picture and pan with it; built on the plains' feet line, they move
  -- up or down to the chosen world's floor
  -- (both boxes reach E px past each screen edge: what stands there, the night camps' tents, is seen
  -- when panned, not cut at the screen's edge; their contents are placed E px further right)
  local E = 240
  self.E = E
  local front = P.box(root, -E, 0, W + 2 * E, H)
  self.front = { g = front }
  local figs = P.box(front, 0, 0, W + 2 * E, H)
  self.figs = figs

  -- the boy, the dog and the heart on the feet line
  self.figures = {} -- the boy and his night look
  for i, suffix in ipairs({ '', '_n' }) do
    self.figures[i] = Figure.new(P, figs, E + L.hero_x, feet - bands.h, bands, L.figure.prefix, self.look.armor, suffix)
  end
  for _, o in pairs(self.figures[2].imgs) do self.shades[#self.shades + 1] = o end
  local pet = 'pet_' .. self.look.pet
  local petG = pic(E + L.pet_x, feet - select(2, size(pet)), pet, figs)
  local love = pic(E + L.love[1], 0, 'love_heart', figs)
  self.love = { o = love, y = feet - L.love[2] - select(2, size('love_heart')) }
  -- awake: the figures and the heart (darkening with the dusk like the scene), gone at once when the night
  -- camp comes (and back at once at dawn)
  self.awake = { petG, love, self.figures[1].box, self.figures[2].box }
  local campHolder = P.box(figs, 0, 0, W + 2 * E, H)
  local nearHolder = P.box(root, 0, 0, W, H)

  local function build(id)
    local sc = L.scenes[id]
    local s = { g = P.box(sceneHolder, 0, 0, W, H), sc = sc, layers = {}, clouds = {}, days = {}, nights = {}, shades = {} }
    lists = s
    self.mirror = nil
    for i, c in ipairs(sc.clouds or {}) do -- its own clouds (in place of the drifting ones): beside the date, swaying
      s.clouds[i] = { o = pic(0, c[2], c[1], s.g, true), y = c[2], side = c[3], w = size(c[1]) }
    end
    local fs = sc.layers[#sc.layers]
    s.feet = fs[3] + bands.floor[fs[1]] + sc.sink
    for li, spec in ipairs(sc.layers) do
      local ly = { x0 = spec[2], y0 = spec[3], rx = spec[4], pan = spec[5], w = size(spec[1]), reflect = spec.reflect }
      ly.veil = spec.veil
      ly.ox = assets[spec[1]][3] or 0 -- the columns cut off its left (never seen: art/build_*.sh)
      ly.g = pic(ly.x0 + ly.ox, ly.y0, spec[1], s.g, not spec.veil) -- night: its own picture, or a veil over it
      if spec.mirror then -- the sky in the sea, from its horizon (its top) down, on it and still
        local m = { hy = ly.y0, g = P.box(s.g, 0, ly.y0, W, H - ly.y0), stars = {} }
        m.sun, m.moon = strip(m.g, -300, 0, 'sun_r', 3), strip(m.g, -300, 0, 'moon_r', 3)
        for i, p in ipairs(L.stars) do -- the stars up to 100 px above the horizon
          if p[2] < m.hy and p[2] > m.hy - 100 then
            m.stars[#m.stars + 1] = strip(m.g, p[1], m.hy - p[2] - 9, 'stars_r', 6)
            m.stars[#m.stars].i = i
          end
        end
        self.mirror = m
        for _, l in ipairs(s.layers) do -- a layer standing on the horizon mirrored in it, over the sky's
          if l.reflect then l.r = pic(l.x0, m.hy, l.reflect, s.g, false) end
        end
      end
      s.layers[#s.layers + 1] = ly
      if sc.meteor == li then -- a world's own sky: its own shooting star, over this layer
        s.meteor = strip(s.g, 0, 0, 'meteor', 4)
        P.visible(s.meteor.g, false)
      end
    end
    s.anims = {}
    for i, a in ipairs(sc.anims or {}) do -- on its layer (none: the front picture; 0: see below)
      local ly = s.layers[a.layer or #s.layers]
      if a.layer ~= 0 then s.anims[i] = strip(ly.g, a[3] - ly.ox, a[4], a[1], a[2], ly.veil) end
      if a.beam then s.beam = { s = s.anims[i], x = ly.x0 + a[3] + s.anims[i].w // 2, y = ly.y0 + a[4], n = a[2] } end
    end
    -- its near box: in front of the figures, as wide as its front picture, panning with it; its anims
    -- (layer 0) pass in front of the boy and the dog
    local fl = s.layers[#s.layers]
    s.near = P.box(nearHolder, fl.x0, 0, fl.w, H)
    for i, a in ipairs(sc.anims or {}) do
      if a.layer == 0 then s.anims[i] = strip(s.near, a[3], a[4], a[1], a[2], fl.veil) end
      s.anims[i].a = a
    end
    -- its night camp (layout: camps): the boy and his pet asleep by what they sleep by, on the feet line,
    -- in with the night's second half of dusk
    local c = { g = P.box(campHolder, 0, 0, W + 2 * E, H), anims = {}, imgs = {} }
    for i, a in ipairs(L.camps[id] or {}) do
      local name = a[1] == 'pet' and 'sleep_' .. self.look.pet or a[1]
      local an = strip(c.g, E + a[3], feet + L.camp_sink + (a[4] or 0) - select(2, size(name)), name, a[2])
      an.a = a
      c.anims[i] = an
      c.imgs[i] = an.img
    end
    s.camp = c
    lists = self
    return s
  end

  -- clock "HH:MM" on one line: four windows onto the digit strip (equal cells) and the colon
  local dw, dh = size('digits')
  local DW, cw, g = dw // 10, size('colon'), L.clock_gap
  local x = (W - 4 * DW - 2 * g[1] - cw - 2 * g[2]) // 2
  local colonX = x + 2 * DW + g[1] + g[2]
  local right = colonX + cw + g[2]
  self.digitW, self.digits = DW, {}
  for i, dx in ipairs({ x, x + DW + g[1], right, right + DW + g[1] }) do
    self.digits[i] = P.image(P.box(root, dx, L.clock_y, DW, dh), 0, 0, 'digits')
  end
  P.image(root, colonX, L.clock_y, 'colon')
  self.date = dateFont:text(root, W // 2, capY(L.date_cy, dateFont), '', 'center')

  -- steps at the top; food and battery at the bottom on dark backings
  local fw, fh = size('feet')
  self.feet = P.image(root, 0, L.steps_cy - fh // 2, 'feet')
  self.steps = stepsFont:text(root, 0, capY(L.steps_cy, stepsFont), '')
  -- food: a full drumstick, a bitten one (a half) or a bone, each centred in an equal slot
  local iw, ih = size('food_f')
  local stripW = L.food * (iw + 4) + 12
  local sx = (W - stripW) // 2
  P.box(root, sx, L.food_y, stripW, ih + 8, 0x000000, 45, (ih + 8) // 2)
  self.food = {}
  for i = 1, L.food do
    local x, y = sx + 8 + (i - 1) * (iw + 4), L.food_y + 4
    self.food[i] = {}
    for j, name in ipairs({ 'food_f', 'food_h', 'food_e' }) do
      local w, h = size(name)
      self.food[i][j] = P.image(root, x + (iw - w) // 2, y + (ih - h) // 2, name)
    end
  end
  -- battery: the empty one, and over it a window onto the full one as wide as the level (low: red)
  local bw, bh = size('batt_e')
  local bx, by = (W - bw) // 2, L.batt_y
  P.box(root, bx - 6, by - 3, bw + 12, bh + 6, 0x000000, 45, (bh + 6) // 2)
  P.image(root, bx, by, 'batt_e')
  self.battLow = P.image(root, bx, by, 'batt_l')
  self.battLevel = P.box(root, bx, by, bw, bh)
  P.image(self.battLevel, 0, 0, 'batt_f')
  function self:show_batt(level) -- 0..100
    local f = L.batt_fill
    P.width(self.battLevel, level >= 100 and bw or f[1] + math.ceil(f[2] * level / 100))
  end

  -- taps between the clock and the food: the strips at the edges pan the scene, the middle (the
  -- boy and his pet) opens the game
  local ew, top = L.edge_w, L.clock_y + dh
  local th = L.food_y - 2 - top
  self.play = P.box(front, E + ew, top, W - 2 * ew, th)

  -- panning: a tap on a screen edge (the strip beside PLAY) slides the scene all the way to that
  -- side, a tap on the other edge back to the middle (no marks: the child finds it)
  self.pan, self.pv = 0, 0
  for _, side in ipairs({ -1, 1 }) do
    P.on(P.box(root, side < 0 and 0 or W - ew, top, ew, th), 'clicked', function()
      self.pan = math.max(-1, math.min(1, self.pan - side)) -- the left edge shows the left side
    end)
  end
  function self:set_rest(on) self.resting = on and true or false end

  -- the wrist-tilt sensor opens ~0.7 s after the screen wakes (3 s hid the parallax, owner 2026-12-18), not while the band redraws the whole screen
  -- (owner 2026-12-18: the band restarted on waking after a night; sensors can restart it, platform notes)
  function self:tilt_on() self.tiltAt = self.tick + 10 end
  function self:tilt_off() self.tiltAt = nil P.tilt_close(self.tilt) self.tilt = nil end
  self:tilt_on()

  --- asleep: the camp in place of the figures, at once. In the parent's hours while quiet hours are
  --- switched on (look.sleep, owner 2026-12-17), else from the dusk's middle. The light stays the sun's: asleep by day
  --- the camp is in its day colours
  function self:set_asleep()
    if not self.cur then return end
    local s = self.sleepNow
    if s == nil then s = self.night >= 0.5 end
    s = s and 1 or 0
    if s == self.asleep then return end
    self.asleep = s
    for _, g in ipairs(self.awake) do P.visible(g, s == 0) end
    for _, o in ipairs(self.cur.camp.imgs) do P.visible(o, s == 1) end
  end

  function self:set_night(nl)
    nl = math.floor(nl * 32 + 0.5) / 32 -- quantized: no restyling for tiny changes
    if nl == self.night or not self.cur then return end
    self.night = nl
    self.phase = nl >= 0.5 and 'night' or 'day'
    P.visible(self.nightSky, nl > 0) -- the cave scene's night is its night pictures
    for _, o in ipairs(self.nightImgs) do P.opa(o, 255 * nl) end
    for _, l in ipairs({ self, self.cur }) do -- the face's own pictures, the scene's
      for _, o in ipairs(l.shades) do P.visible(o, nl > 0) P.opa(o, 255 * nl) end
      for _, o in ipairs(l.nights) do P.visible(o, nl > 0) P.opa(o, 255 * math.min(1, 2 * nl)) end -- in by dusk's middle,
      for _, o in ipairs(l.days) do P.visible(o, nl < 1) P.opa(o, 255 * math.min(1, 2 - 2 * nl)) end -- then the day out
    end
    self:set_asleep()
    for _, s in ipairs(self.stars) do P.visible(s.g, nl > 0) P.opa(s.img, 255 * nl) end
    local m = self.mirror
    if m then
      for _, s in ipairs(m.stars) do P.visible(s.g, nl > 0) P.opa(s.img, 255 * nl) end
      P.opa(m.sun.img, 255 * (1 - nl))
      P.opa(m.moon.img, 255 * nl)
    end
    P.opa(self.sun.img, 255 * (1 - nl))
    P.opa(self.moon.img, 255 * nl)
  end

  function self:update(d)
    for k, v in pairs(d) do self.data[k] = v end
    if not self.cur then return end -- (the world put away under the game: set_look brings it back)
    local t = self.data
    if t.hour and t.min then
      local pid = self.look.place or clock.guess(Places.list, P.std_zone(), loc.place)
      local digits = { clock.digits(t.hour, t.min, clock.h12(self.look.hfmt or nil, pid)) }
      for i, img in ipairs(self.digits) do P.visible(img, digits[i] ~= nil) P.move(img, -(digits[i] or 0) * DW) end
      local place = Places[pid] or Places[loc.place]
      local zone = P.zone(P.now())
      local day = string.format('%s %s %s %s %s', t.year, t.month, t.day, place[1], zone)
      if self.sunDay ~= day then -- the real sunrise and sunset, once a day (and when the zone changes)
        self.sunDay, self.rise, self.set = day, clock.sun(t.year or P.year(), t.month or 6, t.day or 15, place, zone)
      end
      local sl = self.look.sleep
      if sl then self.sleepNow = clock.within(t.hour * 60 + t.min, sl[1], sl[2]) else self.sleepNow = nil end
      self:set_night(clock.night_level(t.hour, t.min, self.rise, self.set))
      self:set_asleep()
      local body, f = clock.sky(t.hour, t.min, self.rise, self.set)
      local a = L.scenes[self.world].arc or L.sky_arc -- a world may lift its sun (forest: between the crowns)
      local seen = L.scenes[self.world].seen
      if seen then f = clock.seen(f, seen[1], seen[2]) end
      local bx, by = clock.arc(f, a[1], a[2], a[3], a[4])
      local o, other = self.sun, self.moon
      if body ~= 'sun' then o, other = other, o end
      P.move(o.g, bx - o.w // 2, by - select(2, size(body)) // 2)
      P.move(other.g, -100, -100)
      local b = self.cur.beam
      if b then -- the light shaft turned to shine from the sun (moon): its frames -42..42 degrees
        local deg = math.deg(math.atan(b.x - bx, math.max(1, b.y - by)))
        frame(b.s, math.max(0, math.min(b.n - 1, math.floor((b.n - 1) * (0.5 - deg / 84) + 0.5))))
      end
      local m = self.mirror
      if m then -- its reflection: as far below the horizon as it is above, squashed by half
        local r, rh = body == 'sun' and m.sun or m.moon, select(2, size(body .. '_r'))
        P.move((r == m.sun and m.moon or m.sun).g, -300, 0)
        r.x, r.y = bx - r.w // 2, (m.hy - by) // 2 - rh // 2
        if by >= m.hy then r.x = -300 end
        P.move(r.g, r.x, r.y)
        m.on = r
      end
    end
    if t.day and t.month then
      local wd = clock.weekday(t.year or P.year(), t.month, t.day)
      local s = clock.date_text(loc, wd, t.day, t.month)
      self.date:set(s)
      self.dateW = dateFont:width(s)
    end
    if t.steps then
      local s = clock.group(t.steps)
      local g = L.steps_gap
      local sw = fw + g + stepsFont:width(s)
      self.steps.x, self.steps.str = (W - sw) // 2 + fw + g, nil
      self.steps:set(s)
      P.move(self.feet, (W - sw) // 2)
    end
    if t.batt then
      local charging = (t.charge or 0) > 0 -- charging: step() grows the bar from the level to full
      local low = t.batt <= 20 and not charging
      P.visible(self.battLow, low)
      P.visible(self.battLevel, not low)
      if not charging then self.charged = nil self:show_batt(t.batt) end
    end
    local food = t.food or self.look.food -- 0..5 in halves
    for i, icons in ipairs(self.food) do
      local shown = food >= i and 1 or food >= i - 0.5 and 2 or 3
      for j, o in ipairs(icons) do P.visible(o, j == shown) end
    end
  end

  function self:step()
    if not self.cur then return end
    self.tick = self.tick + 1
    local k = self.tick
    if self.tiltAt and k >= self.tiltAt then
      self.tiltAt = nil
      if not self.tilt or self.tilt.dead then self.tilt = P.tilt_open() end
    end
    local cur = self.cur
    if cur.reveal then -- a new world: its next layer (the near box last), the loader over them
      local ly = cur.layers[cur.reveal]
      P.visible(ly and ly.g or cur.near, true)
      cur.reveal = ly and cur.reveal + 1 or nil
      frame(self.hands, k % 8)
      P.visible(self.cover, cur.reveal ~= nil)
    end
    local dy = L.hop[k % 150 + 1] or 0 -- a hop every ~10 s
    for _, f in ipairs(self.figures) do f:breathe(dy == 0 and (k // 8) % 2 == 1) f:hop(dy) end
    P.move(self.love.o, self.E + L.love[1], self.love.y + math.floor(3 * math.sin(k / 9) + 0.5))
    if self.tilt and k % 2 == 1 then self:parallax() end
    if self.pv ~= self.pan then -- panning, eased
      self.pv = math.abs(self.pan - self.pv) < 0.01 and self.pan or self.pv + (self.pan - self.pv) * 0.2
      self:place()
    end
    local t = self.data
    if (t.charge or 0) > 0 and k % 3 == 0 then -- charging: the bar fills from the level to full, again
      self.charged = (self.charged or t.batt or 0) + 5
      if self.charged > 100 then self.charged = t.batt or 0 end
      self:show_batt(self.charged)
    end
    local camp = self.cur.camp
    if camp and self.asleep > 0 and k % 2 == 0 then -- the camp's fire flickers, the sleepers snore
      for _, an in ipairs(camp.anims) do
        local a = an.a
        local e = a.every or 1
        if (k // 2) % e == 0 then
          local n = k // (2 * e) + (a.at or 0)
          if a.seq then frame(an, a.seq[n % #a.seq + 1]) end
          if a.opa then P.opa(an.img, a.opa[n % #a.opa + 1] * self.asleep) end
        end
      end
    end
    local sc = self.cur
    if k % 2 == 0 then -- the scene's animations, each at its own phase
      for i, an in ipairs(sc.anims) do
        local a = an.a
        local e = a.every or 1 -- a slow one changes every e-th step only (the band redraws its whole box)
        if (k // 2) % e == 0 then
          local n = k // (2 * e) + (a.at or i * 4)
          if a.seq then frame(an, a.seq[n % #a.seq + 1]) end
          if a.night then P.visible(an.g, self.night > 0) end -- night only, in with the dusk
          if a.day then P.visible(an.g, self.night < 0.5) end -- day only: gone by the dusk's middle (owner: no bees at night)
          if a.opa or a.night or a.day then
            local o, nl = (a.opa and a.opa[n % #a.opa + 1] or 255) * (a.night and self.night or a.day and math.max(0, 1 - 2 * self.night) or 1), self.night
            P.opa(an.img, o * (an.nimg and not an.veil and math.min(1, 2 - 2 * nl) or 1))
            if an.nimg then P.opa(an.nimg, o * (an.veil and nl or math.min(1, 2 * nl))) end -- its night fades with it
          end
          if a.run then P.move(an.g, an.x - n % a.run, an.y) end -- swims left a.run px, again from its start
          if a.from and (n % #a.ys == 0 or not an.dx) then -- let go by layer a.from's picture: from where that is now
            local fl, ly = sc.layers[#sc.layers], sc.layers[a.from]
            an.dx = (ly.x or ly.x0) - ly.x0 - (fl.x or fl.x0) + fl.x0
          end
          if a.xs or a.ys then -- a path along x and y
            P.move(an.g, an.x + (an.dx or 0) + (a.xs and a.xs[n % #a.xs + 1] or 0), an.y + (a.ys and a.ys[n % #a.ys + 1] or 0))
          end
          if a.fly then -- a firefly wanders around its place
            P.move(an.g, an.x + math.floor(a.fly * math.sin(n * 0.05 + i) + 0.5), an.y + math.floor(a.fly * math.cos(n * 0.037 + 2 * i) + 0.5))
          end
        end
      end
    end
    local m = self.cur.meteor or L.scenes[self.world].sky and self.meteor
    if m and self.night > 0.5 then -- at night a shooting star every 20-40 s, 1-2 s across the sky, generally down
      m.at = m.at or k + math.random(300, 600)
      local t = k - m.at
      if t == 0 then
        m.d, m.n = math.random(1, 4), math.random(15, 30)
        m.x, m.y = METEOR[m.d][1] > 0 and math.random(-20, W // 2) or math.random(W // 2 - 20, W), math.random(-10, 60)
        frame(m, m.d - 1)
        P.visible(m.g, true)
      end
      if t >= 0 then
        local v = METEOR[m.d]
        P.move(m.g, m.x + v[1] * t, m.y + v[2] * t)
        P.opa(m.img, 255 * self.night * math.min(1, (t + 1) / 3, (m.n - t) / 8))
        if t >= m.n then P.visible(m.g, false) m.at = nil end
      end
    elseif m and m.at then P.visible(m.g, false) m.at = nil end
    if not sc.sc.sky then return end
    if k % 4 == 0 then
      frame(self.sun, SPARKLE[(k // 4) % 4 + 1])
      frame(self.moon, SHIMMER[(k // 4) % 4 + 1])
      local m = self.mirror
      if m and m.on then -- the reflection sparkles with it and ripples
        frame(m.sun, SPARKLE[(k // 4) % 4 + 1])
        frame(m.moon, SHIMMER[(k // 4) % 4 + 1])
        P.move(m.on.g, m.on.x + (k // 8) % 2, m.on.y)
      end
    end
    if self.night > 0 and k % 3 == 0 then -- twinkling stars, each at its own phase
      for i, s in ipairs(self.stars) do
        frame(s, s.frames[(k // 3 + i * 5) % #s.frames + 1])
      end
      for _, s in ipairs(self.mirror and self.mirror.stars or {}) do -- their reflections with them
        local st = self.stars[s.i]
        frame(s, st.frames[(k // 3 + s.i * 5) % #st.frames + 1])
      end
    end
    local lo, hi = (W - (self.dateW or 100)) // 2 - 2, (W + (self.dateW or 100)) // 2 + 2
    for i, c in ipairs(sc.clouds) do -- a world's own clouds sway (~90 s): within their own x range, or between the
      -- date and half out of the screen
      local a, b
      if type(c.side) == 'table' then a, b = c.side[1], c.side[2]
      elseif c.side < 0 then a, b = -c.w // 2, lo - c.w
      else a, b = hi, W - c.w // 2 end
      P.move(c.o, math.floor(a + math.max(0, b - a) * (0.5 - 0.5 * math.cos(k * 0.0047 + 2 * i)) + 0.5), c.y)
    end
    for _, c in ipairs(#sc.clouds == 0 and self.clouds or {}) do
      c.x = c.x + c.v
      if c.x > W then -- back in on the left at a random height and pace
        c.x, c.y = -c.w - math.random(0, 90), math.random(L.cloud_band[1], L.cloud_band[2])
        c.v = c.v0 * (0.7 + 0.6 * math.random())
      end
      P.move(c.o, math.floor(c.x), math.min(c.y, (sc.sc.horizon or H) - c.h)) -- never behind a sea's horizon
    end
  end

  -- wrist tilt: the layers shift sideways against the lean (only sideways); a still wrist drifts
  -- back to the centre
  function self:parallax()
    local ax = P.tilt_read(self.tilt)
    if not ax then return end
    self.tf = (self.tf or ax) + (ax - (self.tf or ax)) * 0.35 -- smoothed reading
    self.tb = (self.tb or ax) + (self.tf - (self.tb or ax)) * L.tilt_settle -- slow baseline
    local t = math.max(-1, math.min(1, -(self.tf - self.tb) / L.tilt_full))
    if math.abs(t) < L.tilt_dead then t = 0 end
    if math.abs(t - (self.tp or 0)) < L.tilt_dead and t ~= 0 then return end -- deadzone: no sensor wobble
    self.tp = t
    self:place()
  end
  function self:place()
    local t, shift = self.tp or 0, 0
    local layers = self.cur.layers
    for i, ly in ipairs(layers) do
      local x = ly.x0 + math.floor(t * ly.rx / 2 + self.pv * ly.pan + 0.5)
      if i == #layers then x = math.max(W - ly.w, math.min(0, x)) end -- the front: never past its edges
      ly.x = x
      P.move(ly.g, x + ly.ox)
      if ly.r then P.move(ly.r, x) end -- its reflection with it
      shift = x - ly.x0
    end
    P.move(self.cur.near, layers[#layers].x0 + shift)
    P.move(self.front.g, shift - self.E) -- the figures with the front picture
  end

  --- the world's scene out of memory while the game covers the face (owner 2026-12-18: the band reset in the
  --- Academy: its big pictures stayed decoded under the game's screens); set_look builds it again
  function self:unload()
    local old = self.cur
    if not old then return end
    for _, o in ipairs({ old.g, old.near, old.camp.g }) do P.visible(o, false) P.delete(o) end
    self.cur, self.world, self.scenes = nil, nil, {}
    pcall(collectgarbage)
  end

  -- the chosen world's scene (a world without its own scene shows the plains)
  function self:show_world(biome)
    local id = L.scenes[biome] and biome or 'plains'
    if id ~= self.world or not self.cur then
      local old = self.cur
      if old then -- first the old world out (owner: out of memory first), then the new one in
        for _, o in ipairs({ old.g, old.near, old.camp.g }) do P.visible(o, false) P.delete(o) end
        self.cur = nil
        pcall(collectgarbage) -- (the browser simulator's Fengari has no GC call)
      end
      self.world, self.cur = id, build(id)
      self.scenes = { [id] = self.cur }
      -- shown a layer a frame, back to front (step): the band decodes one big picture at a time
      for _, ly in ipairs(self.cur.layers) do P.visible(ly.g, false) end
      P.visible(self.cur.near, false)
      self.cur.reveal = 1
      P.visible(self.cover, true)
      local nl = self.night
      self.night, self.asleep = -1, -1
      if nl >= 0 then self:set_night(nl) end
    end
    P.visible(self.skyG, L.scenes[self.world].sky or false)
    for _, c in ipairs(self.clouds) do P.visible(c.o, not L.scenes[self.world].clouds) end
    P.move(self.figs, 0, self.cur.feet - L.feet)
    self:place()
  end

  function self:set_look(over)
    for k, v in pairs(over or {}) do self.look[k] = v end
    for _, f in ipairs(self.figures) do f:set(self.look.armor) end
    if self.look.biome ~= self.world then self:show_world(self.look.biome) end
    self:update({}) -- the hours and the city at once, not at the next minute
  end
  -- the loader (owner): while a world's layers come in, the brand's watch alone on the full backdrop, its
  -- hands turning. 99 % opaque (LVGL counts 253 of 255 as covering): LVGL draws (decodes) only what is not wholly covered, so the
  -- layers still come in a frame at a time under it
  local lw, lh = size('load_watch')
  self.cover = P.box(root, 0, 0, W, H, 0x1D1828, 99)
  local lx, ly = (W - lw) // 2, (H - lh) // 2
  P.image(self.cover, lx, ly, 'load_watch')
  self.hands = strip(self.cover, lx + 24, ly + 33, 'load_hands', 8)
  self:show_world(self.look.biome)

  return self
end

return M
