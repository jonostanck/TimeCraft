-- AKADEMIA skill games' screen (boards pl:cart, pl:balance, pl:compass, pl:game_end; owner 2026-12-18):
-- WAGONIK on three buttons; RÓWNOWAGA and KOMPAS on the wrist's tilt (the accelerometer), their arrows a
-- spare. The game itself: app.domain.arcade. One screen, built when a game opens and dropped when left.
local Arcade = require('app.domain.arcade')
local Game = require('app.domain.game')
local Index = require('app.content.academy_index')
local M = {}

local Z = 2 -- the package's art pixel on screen
local RAIL_Y = 300 -- the rails' top (board pl:cart)
local MOBS = { 'zombie', 'creepy', 'szroniak', 'utopek' } -- (22 x 26 frames; the skeleton: the archer)

function M.new(ctx, back)
  local K, P, state, game = ctx.K, ctx.P, ctx.state, ctx.game
  local LA = require('app.content.academy_' .. (ctx.loc.id or 'pl'))
  local L = LA.arcade
  local W = K.W
  local Text = require('app.ui.pixeltext')
  local function font(n) return Text.new(P, require('app.content.' .. n), n) end
  local F16, F19, F22, F27 = font('a_font16'), font('a_font19'), font('a_font22'), font('a_font27')
  local F18G, F27G, F22V = font('a_font18g'), font('a_font27g'), font('a_font22v')
  local self = {}
  local scr, o, s
  local function zimg(parent, x, y, name, z) return P.image(parent, x, y, name, z or Z) end
  local function cut(parent, x, y, name, w, h, i, z)
    z = z or Z
    local c = P.box(parent, x, y, w * z, h * z)
    return c, P.image(c, -i * w * z, 0, name, z)
  end
  local timer = P.timer(66, function() self:tick() end)
  P.pause(timer)

  -- a button tile 56 x 48 (cart) or 48 x 44 (arrows) with its picture and label; fn on a tap
  local function button(x, y, wide, pic, frame, label, fn)
    local b = P.box(scr, x, y, wide and 56 or 48, wide and 48 or 44)
    local img = zimg(b, 0, 0, wide and 'a_tile_28x24' or 'a_tile_24x22')
    K.press(b, img, function() return wide and 'a_tile_28x24' or 'a_tile_24x22', wide and 'a_green_28x24' or 'a_green_24x22' end)
    if frame then cut(b, wide and 20 or 8, wide and 4 or 6, pic, 16, 16, frame, wide and 1 or 2) else zimg(b, 20, 4, pic, 1) end
    if label then K.label(b, 28, 37, label, 'center', F16) end
    P.on(b, 'clicked', fn)
    return b
  end

  -- ---- WAGONIK (board pl:cart) ------------------------------------------------------------------------
  local function build_cart()
    P.box(scr, 10, 98, 80, 26, 0x32283D, 100, 6)
    o.hearts = {}
    for i = 1, 3 do o.hearts[i] = zimg(scr, 15 + (i - 1) * 25, 102, 'a_heart') end
    o.metres = K.label(scr, 200, 110, '', 'right', F22)
    -- the coins short of an emerald and the emeralds of this ride (owner 2026-12-18)
    P.box(scr, 10, 128, 120, 30, 0x32283D, 100, 6)
    zimg(scr, 15, 133, 'a_coin_10')
    o.coins = K.label(scr, 40, 143, '', 'left', F19)
    o.gem = zimg(scr, 86, 130, 'a_emerald')
    o.gems = K.label(scr, 112, 143, '', 'left', F19)
    o.cstage = K.label(scr, 200, 143, '', 'right', F18G) -- (the stage, owner 2026-12-18)
    o.rails = {}
    for i = 1, 6 do
      local c = { post = zimg(scr, 0, RAIL_Y + 14, 'a_support'), post2 = zimg(scr, 0, RAIL_Y + 14, 'a_support'),
        rail = zimg(scr, 0, RAIL_Y, 'a_rail'), up = zimg(scr, 0, RAIL_Y, 'a_rail_up'), down = zimg(scr, 0, RAIL_Y, 'a_rail_down') }
      o.rails[i] = c
    end
    o.gold = {}
    for i = 1, 6 do o.gold[i] = zimg(scr, 0, 0, 'a_coin_10') end
    o.beam = P.box(scr, 0, 158, 84, 88)
    zimg(o.beam, 36, 0, 'a_support')
    zimg(o.beam, 0, 72, 'a_beam')
    o.mobs, o.shots, o.look = {}, {}, setmetatable({}, { __mode = 'k' }) -- (up to three mobs, three arrows)
    for i = 1, 3 do
      local m = {}
      m.clip, m.img = cut(scr, 0, RAIL_Y - 52, 'a_mob_zombie', 22, 26, 0)
      o.mobs[i] = m
      o.shots[i] = zimg(scr, 0, 0, 'a_arrow_shot')
    end
    -- a mob cut: four pieces fly apart and fall, a spark at the cut (owner 2026-12-18)
    o.bits = {}
    for q = 0, 3 do
      local b = P.box(scr, 0, 0, 22, 26)
      o.bits[q + 1] = { box = b, img = zimg(b, -(q % 2) * 22, -(q // 2) * 26, 'a_mob_zombie'), q = q }
      P.visible(b, false)
    end
    o.spark_clip, o.spark = cut(scr, 0, 0, 'a_spark', 11, 11, 0, 3)
    P.visible(o.spark_clip, false)
    o.cart_clip, o.cart = cut(scr, 17, 212, 'a_cart_actions', 48, 44, 0)
    button(14, 372, true, 'a_arrow', 0, L.jump, function() s.inp = 'jump' end)
    button(78, 372, true, 'a_arrow', 2, L.duck, function() s.inp = 'duck' end)
    button(142, 372, true, 'a_sword_action', nil, L.sword, function() s.inp = 'sword' end)
  end
  local function paint_cart(ev)
    local sx = math.floor(s.x)
    for i, h in ipairs(o.hearts) do P.visible(h, i <= s.hearts) end
    o.metres:set(string.format(L.metres, Arcade.metres(s)))
    o.cstage:set(string.format(L.stage, s.stage))
    local all = state.arcade.coins + s.coins
    o.coins:set(string.format(L.coins, all % 10))
    o.gems:set(tostring(all // 10))
    if ev.coin and all % 10 == 0 then s.blink = 12 end -- ten coins: an emerald (it blinks)
    if s.blink then s.blink = s.blink - 1 P.visible(o.gem, s.blink % 4 < 2) if s.blink <= 0 then s.blink = nil end end
    -- the rails: flat, up, down, each tile at its height; posts under them (two on a hill)
    local c0 = sx // Arcade.CELL
    for i, c in ipairs(o.rails) do
      local k = c0 + i - 1
      local x = k * Arcade.CELL - sx
      local sl, l = s.slope[k], s.lvl[k] or 0
      local top = RAIL_Y - (sl == -1 and l + 1 or l) * Arcade.RISE
      local h = (sl and math.min(l, l - sl) or l) * Arcade.RISE
      P.visible(c.rail, not s.gaps[k] and not sl) P.visible(c.up, sl == 1) P.visible(c.down, sl == -1)
      P.visible(c.post, not s.gaps[k] and k % 2 == 0) P.visible(c.post2, not s.gaps[k] and k % 2 == 0 and h > 0)
      P.move(sl == 1 and c.up or sl == -1 and c.down or c.rail, x, top)
      P.move(c.post, x + 13, RAIL_Y + 14 - h) P.move(c.post2, x + 13, RAIL_Y + 14)
    end
    for i, img in ipairs(o.gold) do
      local g = s.gold[i]
      P.visible(img, g ~= nil and g.x - sx < W)
      if g then P.move(img, g.x - sx - 10, RAIL_Y - g.h - 10) end
    end
    local beam, foes = nil, {}
    for _, ob in ipairs(s.obs) do
      if ob.kind == 'beam' then beam = beam or ob elseif #foes < 3 then foes[#foes + 1] = ob end
    end
    P.visible(o.beam, beam ~= nil and beam.x - sx < W)
    if beam then P.guard(function() o.beam:set({ x = beam.x - sx }) end) end
    for i, m in ipairs(o.mobs) do
      local ob = foes[i]
      P.visible(m.clip, ob ~= nil and ob.x - sx < W)
      if ob then
        o.look[ob] = o.look[ob] or (ob.kind == 'shooter' and 'skeleton' or MOBS[(math.floor(ob.x) // 7) % #MOBS + 1])
        P.src(m.img, 'a_mob_' .. o.look[ob])
        P.guard(function() m.clip:set({ x = math.floor(ob.x) - sx, y = RAIL_Y - 52 - ob.g }) end)
        P.move(m.img, -((sx // 24) % 3) * 44, 0)
      end
    end
    local br = s.broke
    for _, b in ipairs(o.bits) do
      P.visible(b.box, br ~= nil)
      if br then
        local t, dx = br.t, b.q % 2 == 0 and -1 or 1
        if t == 0 then P.src(b.img, 'a_mob_' .. (o.look[br.ob] or 'zombie')) end
        local up_ = b.q < 2 and 6 or 3
        P.guard(function() b.box:set({ x = math.floor(br.x) - sx + (b.q % 2) * 22 + dx * t * 3,
          y = RAIL_Y - 52 - br.g + (b.q // 2) * 26 - up_ * t + t * t // 2 }) end)
        P.opa(b.img, math.max(0, 255 - t * 16))
      end
    end
    P.visible(o.spark_clip, br ~= nil and br.t < 8)
    if br and br.t < 8 then
      P.move(o.spark, -(br.t // 2) * 33, 0)
      P.guard(function() o.spark_clip:set({ x = math.floor(br.x) - sx + 6, y = RAIL_Y - 44 - br.g }) end)
    end
    for i, img in ipairs(o.shots) do
      local a = s.shots[i]
      P.visible(img, a ~= nil and a.x - sx < W)
      if a then P.move(img, math.floor(a.x) - sx, RAIL_Y - math.floor(a.z) - 5) end
    end
    -- the frames (48 x 44): ride 0-1, duck 2-3 (down, under, up), the sword 4-6 (raised, swung, the cut),
    -- leaning up 7, down 8
    local t = s.act_t
    local f = s.act == 'duck' and (t > 17 and 2 or t > 3 and 3 or 2) or s.act == 'sword' and (t > 4 and 4 or t > 2 and 5 or 6)
      or s.y > 0 and 1 or s.tilt == 1 and 7 or s.tilt == -1 and 8 or (sx // 32) % 2
    P.move(o.cart, -f * 96, 0)
    P.guard(function() o.cart_clip:set({ y = 212 - math.floor(s.z) }) end)
    -- (hit: it flickers; falling into a gap: it sinks and fades)
    P.opa(o.cart, s.fall and math.max(0, 255 - s.fall * 11) or s.hurt % 4 < 2 and 255 or 90)
  end

  -- ---- RÓWNOWAGA (board pl:balance) -------------------------------------------------------------------
  local function build_balance()
    K.label(scr, W // 2, 130, L.hold, 'center', F22)
    zimg(scr, 74, 290, 'a_fulcrum')
    o.plank_clip, o.plank = cut(scr, 20, 262, 'a_plank', 86, 30, 4)
    o.crystal = zimg(scr, 68, 208, 'a_crystal')
    o.stage = K.label(scr, W // 2, 156, '', 'center', F18G) -- (the stage: POZIOM 1-3, a gem each)
    button(34, 370, false, 'a_arrow', 3, nil, function() Arcade.balance_tap(s, -1) end)
    button(130, 370, false, 'a_arrow', 1, nil, function() Arcade.balance_tap(s, 1) end)
  end
  local function paint_balance()
    local k = math.max(-4, math.min(4, math.floor(s.a * 4 + 0.5)))
    P.move(o.plank, -(k + 4) * 172, 0)
    local r = math.rad(k * 3)
    local cx, cy = 106 + s.p * 80 * math.cos(r), 291 + s.p * 80 * math.sin(r) - 8
    if s.fall then cx, cy = cx + (s.p > 0 and 1 or -1) * s.fall * 2, cy + s.fall * s.fall end -- (falling off the end)
    P.move(o.crystal, math.floor(cx - 38), math.floor(cy - 66))
    if o.gem_at ~= s.stage then
      o.gem_at = s.stage
      P.src(o.crystal, ({ 'a_crystal', 'a_crystal_green', 'a_crystal_red' })[s.stage])
      o.stage:set(L.stage:format(s.stage))
    end
  end

  -- ---- KOMPAS (board pl:compass) ----------------------------------------------------------------------
  local function build_compass()
    K.label(scr, W // 2, 128, L.turn, 'center', F22)
    o.goal = K.label(scr, W // 2, 152, '', 'center', F27G)
    zimg(scr, 40, 178, 'a_compass_face')
    o.rose = {}
    -- each mark on a dark plate: on the rim alone it was lost (owner 2026-12-18)
    for i, n in ipairs(L.rose) do
      local w = F18G:width(n) + 8
      local b = P.box(scr, 0, 0, w, 20, 0x32283D, 255, 4)
      o.rose[i] = { box = b, w = w }
      K.label(b, w // 2, 10, n, 'center', F18G)
    end
    cut(scr, 40, 178, 'a_needle', 66, 66, 0)
    zimg(scr, 101, 239, 'a_pivot')
    o.facing = K.label(scr, W // 2, 330, '', 'center', F22)
    K.label(scr, W // 2, 354, L.calib, 'center', F16) -- (the band's compass wants a quick figure eight, owner 2026-12-18)
    o.dots = {}
    for i = 1, Arcade.GOALS do o.dots[i] = zimg(scr, 46 + (i - 1) * 24, 98, 'a_dot_off') end
    button(34, 370, false, 'a_arrow', 3, nil, function() Arcade.compass_tap(s, -1) end)
    button(130, 370, false, 'a_arrow', 1, nil, function() Arcade.compass_tap(s, 1) end)
  end
  local function paint_compass()
    o.goal:set(L.to[s.goal])
    for i, d in ipairs(o.dots) do P.src(d, i <= s.found and 'a_dot_on' or 'a_dot_off') end
    -- the rose turns against the heading: the letter at the top is the way the child faces
    for i, l in ipairs(o.rose) do
      local a = math.rad(((i - 1) * 4 - s.h) * 22.5)
      P.guard(function() l.box:set({ x = math.floor(106 + 52 * math.sin(a) + 0.5) - l.w // 2, y = math.floor(244 - 52 * math.cos(a) + 0.5) - 10 }) end)
    end
    o.facing:set(L.heading[(Arcade.heading(s.h) + 1) // 2 % 8 + 1])
  end

  -- ---- the end (board pl:game_end) --------------------------------------------------------------------
  local function build_end()
    local e = { box = P.box(scr, 0, 92, W, 340), rows = {} }
    if self.g == 'cart' then cut(e.box, 70, 10, 'a_cart_actions', 48, 44, 0)
    else cut(e.box, 70, 36, 'a_icon', 24, 22, Index.game[self.g] or 0, 3) end
    K.label(e.box, W // 2, 140, L.well, 'center', F27G)
    for i, pic in ipairs({ { 'a_emerald', 6, 4, 2 }, { 'a_flag', 6, 6, 1 }, { 'mini_trophies', 5, 3, 1 } }) do
      local r = { box = P.box(e.box, 14, 161 + (i - 1) * 37, 184, 34) }
      zimg(r.box, 0, 0, 'a_tile_92x17')
      zimg(r.box, pic[2], pic[3], pic[1], pic[4])
      r.k = K.label(r.box, 39, 17, '', 'left', F19)
      r.v = K.label(r.box, 176, 17, '', 'right', F22V)
      e.rows[i] = r
    end
    e.xp = K.label(e.box, W // 2, 283, '', 'center', F22V)
    local go = P.box(e.box, 30, 300, 152, 40)
    local img = zimg(go, 0, 0, 'a_green_76x20')
    K.press(go, img, function() return 'a_green_76x20', 'a_green_76x20' end)
    K.label(go, 76, 20, L.again, 'center', F22)
    P.on(go, 'clicked', function() if not game:debounced() then self:start() end end)
    return e
  end

  -- ---- the screen -------------------------------------------------------------------------------------
  function self:open(g)
    self.g = g
    scr = K.screen()
    o = {}
    local sc = g == 'cart' and 'a_cave' or g == 'balance' and 'a_balance' or 'a_meadow'
    local box = P.box(scr, 0, 92, W, 428)
    zimg(box, 0, -(g == 'compass' and 12 or 13) * Z, sc)
    cut(scr, 82, 10, 'a_icon', 24, 22, Index.game[g] or 0)
    o.title = K.label(scr, W // 2, 68, LA.game[g], 'center', F27)
    P.box(scr, 14, 90, W - 28, 2, 0x77698D)
    o.play = P.box(scr, 0, 0, W, 520)
    local main = scr
    scr = o.play -- (the game's things on their own layer: hidden at the end)
    if g == 'cart' then build_cart() elseif g == 'balance' then build_balance() else build_compass() end
    scr = main
    o.done = build_end()
    K.plaque(scr, 440, ctx.loc.back, function() self:leave() end)
    self:start()
    ctx.show(scr)
  end

  function self:start()
    P.note(self.g)
    local seed = state.arcade.seed or 1
    state.arcade.seed = seed % 999983 + 7919
    s = self.g == 'cart' and Arcade.cart(seed) or self.g == 'balance' and Arcade.balance(seed) or Arcade.compass(seed)
    s.frame, o.gem_at = 0, nil
    P.visible(o.play, true) P.visible(o.done.box, false)
    o.title:set(LA.game[self.g])
    if self.g == 'balance' then
      P.tilt_close(self.tilt)
      self.tilt, self.base = P.tilt_open(), nil
    end
    P.compass_close(self.comp) self.comp = nil
    if self.g == 'compass' then self.comp = P.compass_open() end
    self:tick(true)
    P.resume(timer)
  end

  -- the wrist's lean -1..1 (right side down: positive; the band reads x negative then, as the simulator);
  -- the first reading is level
  local function lean()
    local x = P.tilt_read(self.tilt)
    if not x then return nil end
    self.base = self.base or x
    self.lean = (self.lean or 0) * 0.5 + math.max(-1, math.min(1, -(x - self.base) / 4)) * 0.5
    return self.lean
  end

  function self:tick(first)
    if not s then return end
    s.frame = s.frame + 1
    if self.g == 'cart' then
      local ev = first and {} or Arcade.cart_step(s, s.inp)
      s.inp = nil
      paint_cart(ev)
      if s.hearts <= 0 then self:finish(Arcade.metres(s), L.metres, s.coins) end
    elseif self.g == 'balance' then
      if not first then Arcade.balance_step(s, s.frame % 2 == 0 and lean() or self.lean) end
      paint_balance()
      if s.over then self:finish(Arcade.seconds(s), L.secs) end
    else
      if not first then Arcade.compass_step(s, P.compass_read(self.comp)) end
      paint_compass()
      if s.over then self:finish(s.found, '%d/' .. Arcade.GOALS) end
    end
  end

  function self:finish(score, fmt, coins)
    P.pause(timer)
    P.tilt_close(self.tilt) self.tilt = nil
    P.compass_close(self.comp) self.comp = nil
    local a = state.arcade
    local xp, em, best = Arcade.finish(a, self.g, score, coins)
    Game.add_xp(state, xp)
    state.wallet = state.wallet + em
    ctx.persist()
    s = nil
    local e = o.done
    o.title:set(L.over)
    P.visible(o.play, false) P.visible(e.box, true)
    -- the emeralds (the cart's only), the result, the record (no emeralds: the other two move up)
    local cart = self.g == 'cart'
    local keys, vals = { L.emeralds, L.score, L.best }, { '+' .. em, string.format(fmt, score), string.format(fmt, best) }
    for i, r in ipairs(e.rows) do
      P.visible(r.box, cart or i > 1)
      r.k:set(keys[i]) r.v:set(vals[i])
      P.guard(function() r.box:set({ y = 161 + (i - (cart and 1 or 2)) * 37 }) end)
    end
    e.xp:set(string.format(LA.xp, xp))
  end

  function self:leave()
    P.pause(timer)
    P.tilt_close(self.tilt) self.tilt = nil
    P.compass_close(self.comp) self.comp = nil
    s = nil
    game:drop(scr)
    scr, o = nil, nil
    back()
  end

  return self
end

return M
