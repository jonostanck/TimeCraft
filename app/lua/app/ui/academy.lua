-- AKADEMIA screens (GPT package v6, boards art/reference/boards/academy/v6, owner 2026-12-18): the games'
-- list (4 a page), a game's levels (2 x 3), a round of 5 tasks (app.domain.academy), its end. One screen,
-- built when opened and dropped when left (the band's object budget). The art is stored at its own pixel
-- size and drawn twice as big (ADR 0008); strips are shown through clip windows.
-- Layout (package ui_layout): header icon y10, title y68, rule y90; the wall band y92-132 with the round's
-- dots; the board y132-360 (its safe area x28-184); the teacher or the library below; BACK y440.
local Academy = require('app.domain.academy')
local Game = require('app.domain.game')
local Parent = require('app.domain.parent')
local Upper = require('app.content.upper')
local Index = require('app.content.academy_index')
local ArcadeUI = require('app.ui.arcade')
local Places = require('app.content.places')
local Clock = require('app.domain.clock')
local Money = require('app.content.money')
local M = {}

local Z = 2 -- the package's art pixel on screen
local TILE_X, ANS_Y = { 28, 82, 136 }, 278
local ROW_Y = { 254, 298, 342 } -- (boards calendar, feelings, words: 152 x 40 rows on the tall board)
local PER = 4
local ARC = {} -- the skill games
for _, g in ipairs(Academy.ARCADE) do ARC[g] = true end
local t_wide = 184 -- (a question off the board: the screen's safe width)

local function up(s) return (s:upper():gsub('[\194-\244][\128-\191]+', Upper)) end

function M.new(ctx)
  local K, P, state, game = ctx.K, ctx.P, ctx.state, ctx.game
  local L = require('app.content.academy_' .. (ctx.loc.id or 'pl'))
  local self = {}
  local X -- the generators' context (made on the first task: the lexicon is parsed then)
  local W = K.W
  -- Jersey 20 at the boards' sizes (manifest text sizes 16-28): labels, questions and answers, titles
  local Text = require('app.ui.pixeltext')
  local F19 = Text.new(P, require('app.content.a_font19'), 'a_font19')
  local F22 = Text.new(P, require('app.content.a_font22'), 'a_font22')
  local F27 = Text.new(P, require('app.content.a_font27'), 'a_font27')
  local F16G = Text.new(P, require('app.content.a_font16g'), 'a_font16g')
  local F16 = Text.new(P, require('app.content.a_font16'), 'a_font16')
  local F18G = Text.new(P, require('app.content.a_font18g'), 'a_font18g')
  local F19B = Text.new(P, require('app.content.a_font19b'), 'a_font19b')
  local F27G = Text.new(P, require('app.content.a_font27g'), 'a_font27g')
  local FCLK = Text.new(P, require('app.content.a_clk'), 'a_clk')

  -- ---- pictures: a strip's frame in a clip window ---------------------------------------------------
  -- p: { 'lex', i } | { 'shape', s, c } | { 'wool', i (0-15) } | { 'emo' | 'sit' | 'time' | 'clue', i }
  local function frame(p, z)
    local k = p[1]
    if k == 'lex' then -- (44 px; the counted groups' small ones 22 px)
      if z == 1 then return string.format('a_ls%02d', (p[2] - 1) // 50 + 1), 22, (p[2] - 1) % 50 end -- (strips of fifty)
      return string.format('a_lex%02d', (p[2] - 1) // 10 + 1), 44, (p[2] - 1) % 10 -- (strips of ten)
    elseif k == 'shape' then return 'a_shape', 22, (p[2] - 1) * 8 + p[3] - 1
    elseif k == 'wool' then return 'a_wool', 22, p[2]
    elseif k == 'emo' then return 'a_emo', 34, p[2] - 1 end
    return 'a_' .. k, 22, p[2] - 1
  end
  --- a picture slot: z times bigger; slot.put(p, x, y) (x, y: its centre), slot.hide()
  local function slot(parent, z)
    local s = { z = z }
    s.clip = P.box(parent, 0, 0, 22 * z, 22 * z)
    s.img = P.image(s.clip, 0, 0, 'a_lex01', z)
    P.visible(s.clip, false)
    s.cur = z
    function s.put(p, cx, cy, zb)
      zb = zb or z
      local name, fw, i = frame(p, zb)
      -- (the faces, 34 px: x2 big, x1 in a tile, whole; the lexicon drawn at 44: half the zoom, whole factors
      -- only: the band zooms by whole factors, docs/research/band10-platform.md; owner 2026-12-18)
      local zz = fw == 44 and (zb >= 4 and 2 or 1) or fw > 24 and math.max(1, zb - 1) or zb
      if zz ~= s.cur then s.cur = zz P.guard(function() s.img:set({ zoom = 256 * zz }) end) end
      local w = fw * zz
      P.guard(function() s.clip:set({ x = cx - w // 2, y = cy - w // 2, w = w, h = w }) end)
      P.src(s.img, name)
      P.opa(s.img, 255)
      P.move(s.img, -i * w, 0)
      P.visible(s.clip, true)
    end
    function s.hide() P.visible(s.clip, false) end
    return s
  end
  self.slot = slot -- (tests/face_render.lua lexall: every lexicon picture through it)
  local function zimg(parent, x, y, name) return P.image(parent, x, y, name, Z) end
  -- tile frames: the one shown now is kept, so a held tile turns green (every tile, owner 2026-12-18)
  local cur = {}
  local function fset(img, name) cur[img] = name P.src(img, name) end
  local function tile(parent, x, y, name)
    local img = zimg(parent, x, y, name)
    cur[img] = name
    K.press(parent, img, function()
      local f = cur[img]
      if f:find('locked', 1, true) or f:find('red', 1, true) then return f end -- (shut or answered wrong: stays)
      return f, (f:gsub('^a_%a+', 'a_green'))
    end)
    return img
  end
  -- a strip frame at x, y (top left), cell w x h art px
  local function cut(parent, x, y, name, w, h, i)
    local c = P.box(parent, x, y, w * Z, h * Z)
    local img = P.image(c, -i * w * Z, 0, name, Z)
    return c, img
  end

  -- ---- the screen ---------------------------------------------------------------------------------
  local scr, parts
  local ticker
  local function build()
    scr = K.screen()
    local o = {}
    parts = o
    -- backdrops: the library (lists, purple boards), the teacher (green boards), a scene (meadow, market)
    -- (the library: 160 px tall; each board shows it from its own height, cut at its top: lib below)
    o.library = P.box(scr, 0, 360, W, 160)
    o.lib = P.box(o.library, 0, 0, W, 160)
    zimg(o.lib, 0, 0, 'a_library_left')
    zimg(o.lib, 60, 0, 'a_library_window')
    zimg(o.lib, 152, 0, 'a_library_right')
    o.scene = P.box(scr, 0, 128, W, 392)
    o.scene_img = zimg(o.scene, 0, 0, 'a_meadow')
    o.wall = P.box(scr, 0, 92, W, 40)
    o.bricks = P.box(o.wall, 0, 0, W, 40) -- (the scenes' boards: the dots on the dark screen, no wall)
    zimg(o.bricks, 0, 0, 'a_wall_tile')
    zimg(o.bricks, 126, 0, 'a_wall_tile')
    o.dots = {}
    for i = 1, Academy.TASKS do o.dots[i] = zimg(o.wall, 16 + 24 * (i - 1), 10, 'a_dot_off') end
    o.count = K.label(o.wall, 194, 20, '', 'right')
    o.board = zimg(scr, 0, 132, 'a_board_purple')
    o.teacher = P.box(scr, 0, 360, W, 160) -- (boards: the teacher pointing, his wall behind him, y360)
    o.prof = zimg(o.teacher, 0, 0, 'a_teacher_point') -- (his poses: points at the task, cheers a right answer, thinks after a wrong one)
    -- header: the game's icon above its name
    o.icon_clip, o.icon = cut(scr, 82, 10, 'a_icon', 24, 22, 0)
    o.title = K.label(scr, W // 2, 68, '', 'center', F27)
    P.box(scr, 14, 90, W - 28, 2, 0x77698D)

    -- the games' list: 4 rows (mini icon, name, stars of the levels done) and the pager
    o.list = P.box(scr, 0, 0, W, 520)
    o.rows = {}
    for j = 1, PER do -- (board pl:academy: tiles 156 x 48 at x28 from y156, 52 apart)
      local r = { box = P.box(o.list, 28, 156 + (j - 1) * 52, 156, 48) }
      r.frame = tile(r.box, 0, 0, 'a_tile_78x24')
      r.ic_clip, r.ic = cut(r.box, 6, 6, 'a_mini', 18, 18, 0)
      r.name = K.label(r.box, 48, 15, '', 'left', F19)
      r.stars = {}
      for s = 1, Academy.LEVELS do r.stars[s] = zimg(r.box, 48 + (s - 1) * 12, 29, 'a_star_5_empty') end
      r.rec = K.label(r.box, 48, 34, '', 'left', F16) -- (a skill game: its record instead of the stars)
      P.on(r.box, 'clicked', function() self:pick(j) end)
      o.rows[j] = r
    end
    o.pager = K.pager(o.list, 400, function(p) self.page = p self:paint_list() end)

    -- a game's levels: 2 x 3 tiles (number, a star when done, a padlock above the open ones)
    o.levels = P.box(scr, 0, 0, W, 520)
    K.label(o.levels, W // 2, 164, L.pick_level, 'center', F22)
    o.lv = {}
    for i = 1, Academy.LEVELS do -- (board pl:level: tiles 74 x 50 at x28 / x110 from y182, 56 apart)
      local x, y = 28 + ((i - 1) % 2) * 82, 182 + ((i - 1) // 2) * 56
      local t = { box = P.box(o.levels, x, y, 74, 50) }
      t.frame = tile(t.box, 0, 0, 'a_tile_37x25')
      t.n = K.label(t.box, 37, 17, tostring(i), 'center', F27)
      -- bottom left: the age it is meant for (4+ ... 9+, a suggestion); bottom right: a green tick once passed
      -- (owner 2026-12-18)
      t.age = K.label(t.box, 7, 40, string.format('%d+', Academy.LV_AGE[i]), 'left', F16)
      t.star = zimg(t.box, 50, 26, 'a_check')
      t.lock = zimg(t.box, 31, 30, 'a_padlock')
      P.on(t.box, 'clicked', function() self:start(i) end)
      o.lv[i] = t
    end

    -- a task: its box here (under the round's end, the plaque and the window); its parts on the first task
    o.task = P.box(scr, 0, 0, W, 520)
    -- the round's end: SUPER!, the XP won, the bar to the next level, DALEJ
    o.done = P.box(scr, 0, 0, W, 520)
    K.label(o.done, W // 2, 170, L.super, 'center', K.big)
    o.won = K.label(o.done, W // 2, 208, '', 'center', K.big)
    zimg(o.done, 26, 232, 'a_xp_bar')
    o.fill = P.box(o.done, 28, 234, 0, 10, 0x55D224)
    o.xp = K.label(o.done, W // 2, 258, '')
    local go = P.box(o.done, 30, 284, 152, 40)
    zimg(go, 0, 0, 'a_green_76x20')
    K.label(go, 76, 20, L.go_on, 'center', K.big)
    P.on(go, 'clicked', function() self:levels_of(self.game) end)
    K.plaque(scr, 440, ctx.loc.back, function() self:back() end)
    o.window = K.locked(scr, ctx.loc) -- last: over everything (a padlock always says why)
    -- one timer for good (a new one each opening stayed behind: LVGL keeps a timer until it is deleted)
    ticker = ticker or P.timer(100, function() if scr then self:tick() end end)
    P.pause(ticker)
    o.timer = ticker
  end

  -- a task's parts: made on the first task, not on entering the Academy (owner 2026-12-18: entering took
  -- long and once reset the band: ~700 objects the list does not need)
  local function build_task()
    local o = parts
    if o.q then return end
    -- a task: the question, what the board shows, the answers
    o.q2 = K.label(o.task, W // 2, 163, '', 'center', F22)
    o.qg = K.label(o.task, W // 2, 160, '', 'center', F18G) -- (board pl:clock: the part of the day, gold)
    o.hint = K.label(o.task, W // 2, 263, '', 'center', F18G) -- (board pl:hint: after a wrong answer, gold, 15 above the tiles)
    o.q = K.label(o.task, W // 2, 166, '', 'center', F22)
    o.show = P.box(o.task, 0, 0, W, 520)
    o.small, o.mid = {}, {}
    for i = 1, 20 do o.small[i] = slot(o.show, 1) end
    for i = 1, 6 do o.mid[i] = slot(o.show, 2) end
    o.bigpic = slot(o.show, 3)
    o.big = K.label(o.show, W // 2, 210, '', 'center', K.big)
    o.midw = K.label(o.show, W // 2, 210, '', 'center', F27) -- (a long word: smaller, inside the board)
    o.sm = K.label(o.show, W // 2, 210, '', 'center', F22)
    o.lines = {}
    for i = 1, 4 do o.lines[i] = K.label(o.show, W // 2, 0, '') end
    o.tags, o.used = {}, {} -- small numbers (prices, coins, cards)
    o.cards, o.ctiles, o.steps = {}, {}, {} -- (the clock, the market, the path, the cards: made when first needed)
    -- the calendar card (board pl:calendar): TYDZIEŃ, the days' short names, their dots (the day asked
    -- about yellow, the weekend pink); a month: ROK and its name
    o.card = P.box(o.show, 30, 194, 152, 52)
    zimg(o.card, 0, 0, 'a_calendar_card')
    o.card_t = K.label(o.card, 76, 11, '', 'center', F16)
    o.month = K.label(o.card, 76, 34, '', 'center', F27G) -- (the asked month in gold: not one of the answers, owner 2026-12-18)
    o.wd = {}
    for i = 1, 7 do
      o.wd[i] = { n = K.label(o.card, 13 + 21 * (i - 1), 28, L.days_short[i], 'center', F16), dot = zimg(o.card, 7 + 21 * (i - 1), 37, 'a_day_0') }
    end
    o.plate = zimg(o.show, 52, 172, 'a_plate') -- (board pl:fractions: the plate, the piece left on it)
    o.pizza = zimg(o.show, 52, 172, 'a_pizza_2')
    o.scale = P.box(o.show, 0, 0, W, 520)
    zimg(o.scale, 36, 186, 'a_scale_beam')
    zimg(o.scale, 96, 192, 'a_scale_base')
    zimg(o.scale, 30, 196, 'a_scale_pan')
    zimg(o.scale, 126, 196, 'a_scale_pan')
    o.pan1 = K.label(o.scale, 58, 238, '', 'center', K.big)
    o.pan2 = K.label(o.scale, 154, 238, '?', 'center', K.big)
    o.gap = P.box(o.show, 0, 0, 22, 22, 0x14101E, 100, 3)
    o.split = P.box(o.show, 105, 186, 2, 76, 0x77698D) -- between the two groups to compare
    o.mark = P.image(o.show, 0, 0, 'a_gold_24x22')
    -- the analogy's arrows (logic)
    o.an = { (cut(o.show, 90, 190, 'a_arrow', 16, 16, 1)), (cut(o.show, 90, 246, 'a_arrow', 16, 16, 1)) }
    -- POMIŃ: after two misses the task may be left (owner plan: no task is a wall)
    o.skip = P.box(o.task, W // 2 - 46, 390, 92, 44)
    tile(o.skip, 0, 0, 'a_tile_46x22')
    K.label(o.skip, 46, 22, L.skip, 'center', F19)
    P.on(o.skip, 'clicked', function() self:skip() end)
    P.visible(o.skip, false)
    -- the odd-one taps (a row of pictures)
    -- the odd colour out (board pl:colors): four blocks in tiles, x26 + 40 each, y205
    o.wbox, o.wools = P.box(o.show, 0, 0, W, 520), {}
    for i = 1, 4 do
      local b = { box = P.box(o.wbox, 26 + (i - 1) * 40, 205, 38, 44) }
      b.frame = tile(b.box, 0, 0, 'a_tile_19x22')
      b.clip, b.img = cut(b.box, 4, 4, 'a_wools', 15, 18, 0)
      P.on(b.box, 'clicked', function() self:answer(i) end)
      o.wools[i] = b
    end
    o.taps = {}
    for i = 1, 6 do
      o.taps[i] = P.box(o.show, 0, 0, 44, 44)
      P.on(o.taps[i], 'clicked', function() self:answer(i) end)
    end
    -- answers: three tiles (numbers, pictures) or three rows (words, coins)
    o.tiles, o.wrows = {}, {}
    for i = 1, 4 do
      local t = { box = P.box(o.task, TILE_X[i] or 0, ANS_Y, 48, 44) }
      t.frame = tile(t.box, 0, 0, 'a_tile_24x22')
      t.pic = slot(t.box, 2)
      t.label = K.label(t.box, 24, 22, '', 'center', F22) -- (boards: answers Jersey 20 22)
      t.small = K.label(t.box, 24, 22, '', 'center', F19)
      t.ar_clip, t.ar = cut(t.box, 8, 6, 'a_arrow', 16, 16, 0)
      t.check = zimg(t.box, 14, 12, 'a_check')
      P.on(t.box, 'clicked', function() self:answer(i) end)
      o.tiles[i] = t
      if i == 4 then break end
      local r = { box = P.box(o.task, 30, ROW_Y[i], 152, 40) }
      r.frame = tile(r.box, 0, 0, 'a_tile_76x20')
      r.label = K.label(r.box, 76, 20, '', 'center', F22, 140)
      r.coins = {}
      for c = 1, 4 do
        r.coins[c] = { img = P.image(r.box, 20 + (c - 1) * 30, 9, 'a_coin_22'), n = K.label(r.box, 31 + (c - 1) * 30, 20, '') }
      end
      P.on(r.box, 'clicked', function() self:answer(i) end)
      o.wrows[i] = r
    end
  end
  local function clock_parts(o) -- the clock
    -- the clock: its face, the hour and minute hands (60 positions each), the pivot
    o.clock = P.box(o.show, 57, 172, 98, 98)
    zimg(o.clock, 0, 0, 'a_clock_face')
    for h = 1, 12 do -- (owner 2026-12-18: all twelve hours, dark and clear; the face without its ticks)
      local a = h * math.pi / 6
      K.label(o.clock, 49 + math.floor(math.sin(a) * 33 + 0.5), 49 - math.floor(math.cos(a) * 33 + 0.5), tostring(h), 'center', FCLK)
    end
    o.hh_clip, o.hh = cut(o.clock, 0, 0, 'a_hh00', 49, 49, 0)
    o.mh_clip, o.mh = cut(o.clock, 0, 0, 'a_minute_hand', 49, 49, 0)
    zimg(o.clock, 44, 44, 'a_pivot')
  end
  local function market_parts(o) -- the market: the price, MASZ / PŁACISZ, the coin tiles
    -- the market (board pl:coins): the thing, its price in a gold frame
    o.price = zimg(o.show, 0, 231, 'a_gold_32x24')
    o.price_n = K.label(o.show, 0, 0, '', 'center', F22)
    o.have = P.box(o.show, 0, 278, W, 22) -- (can I buy it: MASZ and the money, owner 2026-12-18)
    o.have_t = K.label(o.have, 0, 11, '', 'left', F22)
    o.have_c = {}
    for j = 1, 4 do
      local b = P.box(o.have, 0, 1, 20, 20)
      o.have_c[j] = { box = b, img = zimg(b, 0, 0, 'a_coin_10'), n = K.label(b, 10, 10, '', 'center', F19B), nn = K.label(b, 10, 10, '', 'center', F16) }
    end
    for i = 1, 3 do
      local c = { box = P.box(o.task, 14 + (i - 1) * 64, 318, 56, 48), coins = {} }
      c.frame = tile(c.box, 0, 0, 'a_tile_28x24')
      c.label = K.label(c.box, 28, 24, '', 'center', F22)
      for j = 1, 4 do
        local b = P.box(c.box, 0, 0, 20, 20)
        c.coins[j] = { box = b, img = zimg(b, 0, 0, 'a_coin_10'), n = K.label(b, 10, 10, '', 'center', F19B), nn = K.label(b, 10, 10, '', 'center', F16) } -- (nn: white on a banknote)
      end
      P.on(c.box, 'clicked', function() self:answer(i) end)
      o.ctiles[i] = c
    end
  end
  local function path_parts(o) -- the path game: the meadow, its steps, GO
    -- the path game: a 4 x 4 meadow, the hero, the flag
    o.grid = P.box(o.show, 22, 162, 166, 166)
    o.cells = {}
    for i = 1, 16 do
      o.cells[i] = select(2, cut(o.grid, ((i - 1) % 4) * 42, ((i - 1) // 4) * 42, 'a_ltile', 20, 20, 0))
    end
    o.path = K.label(o.show, W // 2, 409, L.path, 'center', F19)
    o.flag = zimg(o.grid, 0, 0, 'a_flag')
    o.hero_clip, o.hero = cut(o.grid, 0, 0, 'a_ltile', 20, 20, 6)
    -- the way laid out, then played (owner 2026-12-18): its steps as small arrows under the arrows, GO
    for j = 1, 10 do
      local c = P.box(o.show, 0, 392, 16, 16)
      o.steps[j] = { clip = c, img = P.image(c, 0, 0, 'a_arrow', 1) }
    end
    o.play = { box = P.box(o.task, 166, 340, 38, 44) }
    tile(o.play.box, 0, 0, 'a_green_19x22')
    cut(o.play.box, 3, 6, 'a_arrow', 16, 16, 4)
    P.on(o.play.box, 'clicked', function() self:answer(5) end)
  end
  local function cards_parts(o) -- the memory cards
    -- memory cards
    for i = 1, 12 do -- (six pairs at level 3, owner plan)
      local c = { box = P.box(o.show, 10 + ((i - 1) % 4) * 48, 168 + ((i - 1) // 4) * 64, 48, 60) }
      c.back = zimg(c.box, 0, 0, 'a_card_back')
      K.label(c.back, 24, 30, '?', 'center', F27) -- (board pl:memory: a '?' on the back, a gold frame face up)
      c.face = zimg(c.box, 0, 0, 'a_gold_24x30')
      c.pic = slot(c.box, 2)
      P.on(c.box, 'clicked', function() self:flip(i) end)
      o.cards[i] = c
    end
  end
  local function need(t) -- (owner 2026-12-18: entering the Academy and the first task made far less)
    local o, k = parts, t.show and t.show.kind
    if (k == 'clock' or t.mode == 'clock') and not o.clock then clock_parts(o) end
    if t.scene == 'market' and not o.price then market_parts(o) end
    if t.mode == 'path' and not o.grid then path_parts(o) end
    if k == 'cards' and not o.cards[1] then cards_parts(o) end
  end
  local function only(which)
    for _, k in ipairs({ 'list', 'levels', 'task', 'done' }) do P.visible(parts[k], k == which) end
  end
  -- the library's top on screen and the art rows cut off its top (the boards: list 398 / 19, levels 394 / 18)
  local function lib(y, cut_)
    P.guard(function() parts.library:set({ y = y, h = 520 - y }) end)
    P.move(parts.lib, 0, -cut_ * Z)
  end
  local function backdrop(board, scene, teacher)
    local o = parts
    lib(360, 0)
    P.visible(o.board, board ~= nil)
    if board then P.src(o.board, 'a_board_' .. board) end
    P.visible(o.scene, scene ~= nil)
    P.visible(o.bricks, scene == nil)
    if scene then P.src(o.scene_img, 'a_' .. scene) P.move(o.scene_img, 0, -(scene == 'market' and 22 or 21) * Z) end
    P.visible(o.teacher, teacher and scene == nil)
    P.visible(o.library, scene == nil)
    for _, d in ipairs(o.dots) do P.visible(d, self.mode ~= 'list' and self.mode ~= 'levels') end
    o.count:set('')
  end
  local function head(id, title)
    P.move(parts.icon, -(Index.game[id] or 0) * 24 * Z, 0)
    parts.title:set(title)
  end

  -- ---- the list and the levels ----------------------------------------------------------------------
  function self:paint_list()
    local o, a = parts, state.academy
    local list = Academy.games(state.parent, ctx.loc.id or 'pl')
    self.games = list
    local pages = math.max(1, (#list + PER - 1) // PER)
    self.page = math.min(self.page or 1, pages)
    for j, r in ipairs(o.rows) do
      local g = list[(self.page - 1) * PER + j]
      P.visible(r.box, g ~= nil)
      if g then
        P.move(r.ic, -(Index.game[g] or 0) * 18 * Z, 0)
        r.name:set(L.game[g])
        local arc, rec = ARC[g], state.arcade.best[g]
        for s, st in ipairs(r.stars) do P.visible(st, not arc) P.src(st, s <= (a.best[g] or 0) and 'a_star_5_full' or 'a_star_5_empty') end
        r.rec:set(arc and rec and L.arcade.best .. ' ' .. string.format(g == 'cart' and L.arcade.metres or L.arcade.secs, rec) or '')
      end
    end
    o.pager.set(self.page, pages)
  end
  function self:pick(j)
    local g = self.games and self.games[(self.page - 1) * PER + j]
    if not g or game:debounced() then return end
    if ARC[g] then self:play(g) else self:levels_of(g) end
  end
  --- a skill game: its own screen (the Academy's is dropped while it is open, rebuilt after)
  function self:play(g)
    P.pause(parts.timer)
    game:drop(scr)
    scr, parts = nil, nil
    self.arcade = self.arcade or ArcadeUI.new(ctx, function() self:open() end)
    self.arcade:open(g)
  end
  function self:levels_of(g)
    self.game, self.mode = g, 'levels'
    P.pause(parts.timer)
    -- level 1 open, each further one after the one before is passed (owner 2026-12-18); passed: a green tick by
    -- its age (played again at will); the next to play: a gold frame; shut: grey with a padlock
    local a = state.academy
    local nxt = Academy.next(a, g)
    for i, t in ipairs(parts.lv) do
      local done, open = (a.done or {})[g .. i], Academy.open(a, g, i)
      fset(t.frame, not open and 'a_locked_37x25' or i == nxt and not done and 'a_gold_37x25' or 'a_tile_37x25')
      P.visible(t.star, done)
      P.visible(t.lock, not open)
      t.n:opa(open and 255 or 150)
    end
    head(g, L.game[g])
    backdrop('purple_133') -- (the list's board and library: nothing jumps between them, owner 2026-12-18)
    lib(398, 19)
    only('levels')
  end

  -- ---- a round --------------------------------------------------------------------------------------
  function self:start(lv)
    P.note(self.game .. " " .. lv)
    if game:debounced() then return end
    if not Academy.open(state.academy, self.game, lv) then -- a padlock always says why
      local good = state.academy.good[self.game .. (lv - 1)] or 0
      parts.window.note('a_cap48', string.format(L.lv_locked[1], lv), string.format(L.lv_locked[2], lv - 1),
        string.format(L.lv_locked[3], good, Academy.PER_LEVEL))
      return
    end
    if not X then -- (the lexicon parsed on the first task too, not on entering)
      X = { L = L, lang = ctx.loc.id or 'pl', index = Index, up = up, fits = function(s_, w) return F22:width(s_) <= (w or 140) end,
        lex = Academy.lexicon(require('app.content.academy_words'), Index) }
      self.X = X -- (tests: the generators' context)
    end
    -- the clock's times as the watch shows them: 12 or 24 hours (the parent's setting, else the city's; owner 2026-12-18)
    X.h12 = Clock.h12(state.parent.hfmt, state.place or Clock.guess(Places, P.std_zone(), ctx.loc.place))
    build_task()
    self.level, self.mode = lv, 'task'
    self.tasks = Academy.round(state.academy, self.game, lv, X)
    self.n, self.right = 0, 0
    pcall(collectgarbage) -- (the round's drafts out at once: the band has little memory to spare)
    P.resume(parts.timer) -- (the levels paused it: the next task, the cards and the memory wait run on it)
    only('task')
    self:next_task()
  end

  local function hide_show()
    local o = parts
    for _, s in ipairs(o.small) do s.hide() end
    for _, s in ipairs(o.mid) do s.hide() end
    o.bigpic.hide()
    o.big:set('') o.midw:set('') o.sm:set('')
    for _, l in ipairs(o.lines) do l:set('') end
    for _, l in ipairs(o.tags) do l:set('') end
    o.used = {}
    if o.grid then P.visible(o.path.holder, false) P.visible(o.play.box, false) end
    for _, a in ipairs(o.an) do P.visible(a, false) end
    for _, st in ipairs(o.steps) do P.visible(st.clip, false) end
    for _, k in ipairs({ 'clock', 'card', 'pizza', 'plate', 'wbox', 'scale', 'gap', 'mark', 'grid', 'split', 'price', 'have' }) do if o[k] then P.visible(o[k], false) end end
    if o.price then o.price_n:set('') end
    for _, c in ipairs(o.ctiles) do P.visible(c.box, false) end
    for _, c in ipairs(o.cards) do P.visible(c.box, false) end
    for _, t in ipairs(o.taps) do P.visible(t, false) end
    for i = 1, 3 do P.visible(o.wrows[i].box, false) end
    for _, b in ipairs(o.tiles) do P.visible(b.box, false) end
  end
  local function tag(x, y, s, font) -- (a label is made once a font: its letters are cut from that font's atlas)
    font = font or K.text
    local l
    for _, c in ipairs(parts.tags) do if c.base == font and not parts.used[c] then l = c break end end
    if not l then l = K.label(parts.show, 0, 0, '', 'center', font) parts.tags[#parts.tags + 1] = l end
    parts.used[l] = true
    l.x, l.y, l.str = x, y - l.base.cap[1] - l.base.cap[2] // 2, nil
    P.guard(function() l.holder:set({ y = l.y }) end)
    l:set(s)
  end
  -- n pictures in rows centred on cy: big ones while few
  local function many(p, n, cy, left)
    if n <= 4 then
      local x0 = (left or W // 2) - (n - 1) * 23
      for i = 1, n do parts.mid[i].put(p, x0 + (i - 1) * 46, cy) end
    elseif n <= 6 and not left then -- (five or six: two rows of big ones, owner 2026-12-18)
      for i = 1, n do
        local r, c = (i - 1) // 3, (i - 1) % 3
        local inrow = r == 0 and 3 or n - 3
        parts.mid[i].put(p, W // 2 - (inrow - 1) * 23 + c * 46, cy - 12 + r * 46)
      end
    else
      local rows = (n + 4) // 5
      for i = 1, n do
        local r, c = (i - 1) // 5, (i - 1) % 5
        local inrow = math.min(5, n - r * 5)
        parts.small[i].put(p, (left or W // 2) - (inrow - 1) * 13 + c * 26, cy - (rows - 1) * 13 + r * 26)
      end
    end
  end
  local function lines(list, y0, wrap)
    local out = {} -- (wrap: a line wider than that in two; the board's 150 px, owner 2026-12-18)
    for _, s in ipairs(list) do
      s = up(s)
      local best
      if wrap and parts.lines[1].base:width(s) > wrap then
        for i in s:gmatch('() ') do if not best or math.abs(i - #s // 2) < math.abs(best - #s // 2) then best = i end end
      end
      if best then out[#out + 1], out[#out + 2] = s:sub(1, best - 1), s:sub(best + 1) else out[#out + 1] = s end
    end
    for i = 1, math.min(#out, #parts.lines) do
      local s, l = out[i], parts.lines[i]
      l.y, l.str = y0 + (i - 1) * 20 - l.base.cap[1] - l.base.cap[2] // 2, nil
      P.guard(function() l.holder:set({ y = l.y }) end)
      l:set(s)
    end
  end
  local function set_clock(h, m)
    local o = parts
    P.src(o.hh, string.format('a_hh%02d', h % 12)) -- (a strip an hour, its five places; the minutes by five)
    P.move(o.hh, -(m // 12) * 49 * Z, 0)
    P.move(o.mh, -(m // 5) * 49 * Z, 0)
  end

  local function draw(t)
    local o, s = parts, t.show
    need(t)
    hide_show()
    local k = s.kind
    if k == 'pics' then
      if s.big and t.words then o.bigpic.put(s.pic, W // 2, 216) elseif s.big then o.bigpic.put(s.pic, W // 2, 222, s.pic[1] == 'lex' and 4 or 3) else many(s.pic, s.n, 214) end -- (a lexicon one alone: 88 px)
      if s.t then tag(W // 2, 262, s.t, K.big) end
    elseif k == 'pairs_n' then
      -- two groups side by side, a line between them (one above the other looked like one heap)
      P.visible(o.split, true)
      for i = 1, s.a do o.small[i].put(s.pic, 44 + ((i - 1) % 3) * 24, 200 + ((i - 1) // 3) * 24) end
      for i = 1, s.b do o.small[10 + i].put(s.pic, 120 + ((i - 1) % 3) * 24, 200 + ((i - 1) // 3) * 24) end
    elseif k == 'text' then (K.big:width(s.t) <= 150 and o.big or F27:width(s.t) <= 156 and o.midw or o.sm):set(s.t)
    elseif k == 'sum' then
      for i = 1, s.a do o.small[i].put(s.pic, 40 + ((i - 1) % 3) * 22, 196 + ((i - 1) // 3) * 22) end
      for i = 1, s.b do o.small[10 + i].put(s.pic, 132 + ((i - 1) % 3) * 22, 196 + ((i - 1) // 3) * 22) end
      tag(W // 2, 206, s.op == 1 and '+' or '-', K.big)
      tag(W // 2, 258, s.t, K.big)
    elseif k == 'pizza' then
      P.src(o.pizza, 'a_pizza_' .. s.n)
      P.visible(o.plate, true) P.visible(o.pizza, true)
    elseif k == 'scale' then P.visible(o.scale, true) o.pan1:set(s.a .. '+' .. s.b)
    elseif k == 'price' then -- (board pl:coins: the thing, its price in gold; the two centred, the price in the
      -- city's money, owner 2026-12-18)
      local place = state.place or Clock.guess(Places, P.std_zone(), ctx.loc.place)
      local str = up((Money[place] or '%d'):format(s.price))
      local fw = F22:width(str) <= 54 and 64 or 92
      local x = (W - 44 - 8 - fw) // 2
      o.bigpic.put(s.pic, x + 22, 255)
      P.src(o.price, fw == 64 and 'a_gold_32x24' or 'a_gold_46x22')
      P.guard(function() o.price:set({ x = x + 52, y = fw == 64 and 231 or 233 }) end)
      P.visible(o.price, true)
      o.price_n.x, o.price_n.str = x + 52 + fw // 2, nil
      P.guard(function() o.price_n.holder:set({ y = 255 - F22.cap[1] - F22.cap[2] // 2 }) end)
      o.price_n:set(str)
      if s.have then -- MASZ (PŁACISZ), then the coins and notes, the row centred
        local word = up(s.pay and L.pay or L.have)
        local tw = F22:width(word)
        local x = (W - tw - 6 - #s.have * 22 + 2) // 2
        P.visible(o.have, true)
        o.have_t.x, o.have_t.str = x, nil
        o.have_t:set(word)
        for j, c in ipairs(o.have_c) do
          local v = s.have[j]
          P.visible(c.box, v ~= nil)
          if v then
            P.guard(function() c.box:set({ x = x + tw + 6 + (j - 1) * 22 }) end)
            P.src(c.img, v >= 10 and 'a_note_10' or 'a_coin_10')
            c.n:set(v < 10 and tostring(v) or '') c.nn:set(v >= 10 and tostring(v) or '')
          end
        end
      end
    elseif k == 'clock' then
      P.visible(o.clock, true) set_clock(s.h, s.m)
      P.guard(function() o.clock:set({ y = t.mode == 'clock' and 176 or 168 }) end) -- (set: board pl:clock_set)
    elseif k == 'week' then
      P.visible(o.card, true)
      o.card_t:set(s.months and L.year or L.week)
      o.month:set(s.months and s.t or '')
      for i, d in ipairs(o.wd) do
        P.visible(d.n.holder, not s.months) P.visible(d.dot, not s.months)
        P.src(d.dot, i == s.i and 'a_day_1' or i >= 6 and 'a_day_3' or 'a_day_0')
      end
    elseif k == 'seq' then
      local n = #s.list
      local x0 = W // 2 - n * 12
      for i, p in ipairs(s.list) do o.small[i].put(p, x0 + (i - 1) * 24, 212) end
      tag(x0 + n * 24, 212, '?', K.big)
    elseif k == 'mosaic' then
      for i, c in ipairs(s.grid) do
        local x, y = 70 + ((i - 1) % 4) * 24, 212 + ((i - 1) // 4) * 24
        if i == s.hi then P.visible(o.gap, true) P.guard(function() o.gap:set({ x = x - 11, y = y - 11 }) end)
          P.visible(o.mark, true) P.move(o.mark, x - 12, y - 11)
        elseif (i - 1) % 4 < 2 or not s.upto or i < s.hi then o.small[i].put({ 'wool', c }, x, y) end
      end
    elseif k == 'bubble' then lines({ s.t }, 214, 150)
    elseif k == 'row' then
      -- up to three in a row; four two by two (a row of four was wider than the board); more small
      local n = #s.list
      local small, sq = n > 4, n == 4
      local step = small and 28 or 48
      local x0 = W // 2 - ((sq and 2 or n) - 1) * step // 2
      for i, p in ipairs(s.list) do
        local x = x0 + (sq and (i - 1) % 2 or i - 1) * step
        local y = sq and (s.y or 214) - 14 + (i - 1) // 2 * 48 or s.y or 214;
        (small and o.small[i] or o.mid[i]).put(p, x, y)
        if t.mode == 'odd' then P.visible(o.taps[i], true) P.guard(function() o.taps[i]:set({ x = x - 22, y = y - 22 }) end) end
      end
      if s.t then tag(W // 2, 284, s.t) end -- (board pl:riddles: "3 WSKAZÓWKI" under the clues)
    elseif k == 'wools' then
      P.visible(o.wbox, true)
      for i, b in ipairs(o.wools) do
        fset(b.frame, 'a_tile_19x22') P.opa(b.img, 255)
        P.move(b.img, -s.list[i] * 15 * Z, 0)
      end
      tag(W // 2, 278, s.t)
    elseif k == 'plus' then
      o.mid[1].put(s.a, 60, 212) o.mid[2].put(s.b, 132, 212)
      tag(96, 212, '+', K.big) tag(172, 212, '=?', K.big)
    elseif k == 'cards' then
      -- (board pl:memory: 48 x 60 cards 54 apart in rows 68 apart, three a row at most; 4 cards: two a row)
      local cols = #s.list == 4 and 2 or #s.list > 8 and 4 or 3
      local step = cols == 4 and 52 or 54 -- (four a row: 204 of the 212)
      for i, p in ipairs(s.list) do
        local c = o.cards[i]
        local inrow = math.min(cols, #s.list - ((i - 1) // cols) * cols)
        P.guard(function() c.box:set({ x = W // 2 - (inrow * step - step + 48) // 2 + ((i - 1) % cols) * step, y = 184 + ((i - 1) // cols) * 64 }) end)
        P.visible(c.box, true) P.visible(c.back, true) P.visible(c.face, false)
        c.pic.put(p, 24, 30) c.pic.hide()
      end
    elseif k == 'grid' then
      P.visible(o.grid, true) P.visible(o.path.holder, true)
      for i, c in ipairs(s.grid) do P.move(o.cells[i], -(c == 'grass' and 0 or c == 'stone' and 1 or 3) * 40, 0) end
      local g = s.goal
      P.move(o.flag, ((g - 1) % 4) * 42 + (40 - 44) // 2, ((g - 1) // 4) * 42 - 4)
    elseif k == 'lines' then lines(s.list, s.y or 194)
    elseif k == 'square' then -- (patterns: the 3 x 3 square, each shape once a row and a column; '?' the hole)
      for i, p in ipairs(s.grid) do
        local x, y = W // 2 - 28 + ((i - 1) % 3) * 28, 200 + ((i - 1) // 3) * 28
        if i == s.hole then tag(x, y, '?', K.big) else o.small[i].put(p, x, y) end
      end
    elseif k == 'analogy' then -- (logic: A -> B, C -> ?)
      o.mid[1].put(s.list[1], 56, 206) o.mid[2].put(s.list[2], 156, 206)
      o.mid[3].put(s.list[3], 56, 262) tag(156, 262, '?', K.big)
      for _, a in ipairs(o.an) do P.visible(a, true) end
    end
  end

  local function hero_at(c)
    P.guard(function() parts.hero_clip:set({ x = ((c - 1) % 4) * 42, y = ((c - 1) // 4) * 42 }) end)
  end
  -- an answer's frame and its size: a word row, a coin tile (the market), a tile
  local function fr(t, i)
    local o = parts
    if t.words then return o.wrows[i].frame, '_76x20' elseif t.scene == 'market' then return o.ctiles[i].frame, '_28x24' end
    return o.tiles[i].frame, self.big and '_38x37' or '_24x22'
  end
  local function look(t, i, frame)
    local f, sz = fr(t, i)
    fset(f, 'a_' .. frame .. sz)
  end

  function self:next_task()
    local o = parts
    self.n = self.n + 1
    local t = self.tasks[self.n]
    self.task, self.tries, self.wait, self.peek = t, 0, nil, nil
    P.visible(o.skip, false)
    P.src(o.prof, 'a_teacher_point')
    for i, d in ipairs(o.dots) do P.src(d, i <= self.n and 'a_dot_on' or 'a_dot_off') end
    local id = t.icon or self.game -- (boards pl:fractions, weight: a math task under its own title and icon)
    head(id, t.mode == 'clock' and L.clock_set or L.game[id])
    local green = t.board == 'green'
    -- word answers, a clock to read (its question below it, board pl:clock) and four memory pairs need the
    -- tall board (to y420), the library below it
    local reading = t.show.kind == 'clock' and t.mode ~= 'clock'
    local mirror = t.show.kind == 'mosaic' -- (its two-line question: the pattern and the answers lower, owner 2026-12-18)
    local tall = t.board == 'purple' and (t.words or reading or mirror or t.show.kind == 'cards' and #t.show.list > 6)
    backdrop(tall and 'purple_144' or t.board, t.scene, green)
    if tall then lib(420, 20) end
    o.count:set(self.n .. ' / ' .. Academy.TASKS)
    -- the question: the board's top line; under the clock (the part of the day above it, gold); under the
    -- thing in the market (pl:coins 299); above the meadow's path (pl:logic 145)
    local ay = ANS_Y
    -- (the answers clear of the question: lower, owner 2026-12-18)
    if reading then ay = self:ask(up(t.q), t.q2 and up(t.q2), 278, true) and 318 or 306
    elseif t.scene == 'market' then self:ask(up(t.q), nil, t.show.have and 309 or 299, nil, false, not t.show.have)
    elseif t.mode == 'path' then self:ask(up(t.q), nil, 145, nil, true)
    else
      self:ask(up(t.q), t.q2 and up(t.q2))
      if t.q3 then -- a scene told in words, then its question in gold (owner 2026-12-18)
        o.qg:set(up(t.q3))
        P.guard(function() o.qg.holder:set({ y = 205 - F18G.cap[1] - F18G.cap[2] // 2 }) end)
      end
      if t.scene then ay = 312 elseif mirror then ay = 318 end -- (boards pl:nature, pl:riddles; the mirror)
    end
    for i = 1, 3 do P.guard(function() o.tiles[i].box:set({ x = TILE_X[i], y = ay, w = 48, h = 44 }) end) end
    self.ay = ay
    o.hint:set('')
    draw(t)
    if t.mode == 'missing' then -- four pictures to remember, then three of them
      self.wait = t.show.wait
      self:ask(up(L.remember))
      return
    end
    self:answers(t)
  end

  -- the question: a long one in two lines (the board's safe width 156)
  -- the question in the board's top line (y166, boards: Jersey 20 22); too long for the board's 156 px: two
  -- lines (163, 179) and what the board shows 6 px lower, clear of them (owner 2026-12-18)
  -- y: the question's line elsewhere (its second line 16 lower); gold: above is the gold line over the clock;
  -- wide: off the board (the screen's safe width); lift: two lines 8 higher (the market's coins fixed below).
  -- Returns true for a question in two lines.
  function self:ask(q, above, y, gold, wide, lift)
    local o = parts
    o.qg:set(gold and above or '')
    P.guard(function() o.qg.holder:set({ y = 160 - F18G.cap[1] - F18G.cap[2] // 2 }) end)
    if gold then above = nil end
    if not above and F22:width(q) > (wide and t_wide or 156) then
      local best
      for i in q:gmatch('() ') do if not best or math.abs(i - #q // 2) < math.abs(best - #q // 2) then best = i end end
      if best then above, q = q:sub(1, best - 1), q:sub(best + 1) end
    end
    local y0 = (y or 163) - (lift and above and 8 or 0)
    local c = F22.cap[1] + F22.cap[2] // 2
    o.q2:set(above or '')
    o.q:set(q)
    P.guard(function() o.q2.holder:set({ y = y0 - c }) end)
    P.guard(function() o.q.holder:set({ y = (above and y0 + 16 or y or 166) - c }) end)
    P.move(o.show, 0, not y and above and 6 or 0)
    self.qy = above and y0 + 8 or y or 166
    self:question(true)
    return above ~= nil
  end

  --- the question shown, or hidden under the try-again line
  function self:question(on)
    local o = parts
    for _, l in ipairs({ o.q, o.q2, o.qg }) do P.visible(l.holder, on) end
    if on then o.hint:set('') self.hold = nil end
  end

  function self:answers(t)
    local o = parts
    if t.mode == 'clock' then
      for i = 1, 3 do
        local b = o.tiles[i]
        P.visible(b.box, true) fset(b.frame, 'a_tile_24x22') b.label:set('') b.small:set('') b.pic.hide()
        P.visible(b.ar_clip, false) P.visible(b.check, i == 3)
        P.guard(function() b.check:set({ x = 14, y = 12 }) end)
        b.small:set(i == 1 and L.hour_btn or i == 2 and L.min_btn or '') -- the hour hand, the minute hand
      end
      self.hand = 0
      return
    elseif t.mode == 'path' then
      self.at, self.way, self.walk = t.show.start, {}, nil
      hero_at(self.at)
      self:arrows()
      self:paint_way()
      return
    end
    self.big = not t.words and not t.scene and t.mode == nil and t.show and t.show.kind == 'none' and #(t.ans or {}) == 3
    for _, a in ipairs(t.ans or {}) do if not a.p then self.big = false end end
    for i, a in ipairs(t.ans or {}) do
      if t.scene == 'market' then -- (board pl:coins: coins two a row, their values on them)
        local c = o.ctiles[i]
        local x0 = (W - #t.ans * 64 + 8) // 2 -- (the tiles centred: TAK and NIE too, owner 2026-12-18)
        P.guard(function() c.box:set({ x = x0 + (i - 1) * 64, y = t.show.have and 326 or 318 }) end) -- (below MASZ and the question)
        P.visible(c.box, true) fset(c.frame, 'a_tile_28x24') P.opa(c.frame, 255)
        c.label:set(a.coins and '' or up(a.t))
        local n = a.coins and #a.coins or 0
        for j, cn in ipairs(c.coins) do
          local v = a.coins and a.coins[j]
          P.visible(cn.box, v ~= nil)
          if v then
            local row, inrow = (j - 1) // 2, math.min(2, n - (j - 1) // 2 * 2)
            P.guard(function() cn.box:set({ x = 28 - (inrow * 22 - 2) // 2 + (j - 1) % 2 * 22, y = 24 - ((n + 1) // 2 * 22 - 2) // 2 + row * 22 }) end)
            P.src(cn.img, v >= 10 and 'a_note_10' or 'a_coin_10') -- (10, 20, 50: banknotes)
            cn.n:set(v < 10 and tostring(v) or '') cn.nn:set(v >= 10 and tostring(v) or '')
          end
        end
      elseif t.words then
        local r = o.wrows[i]
        P.visible(r.box, true) fset(r.frame, 'a_tile_76x20') P.opa(r.frame, 255)
        r.label:set(a.t and up(a.t) or '')
        for c, coin in ipairs(r.coins) do
          local v = a.coins and a.coins[c]
          P.visible(coin.img, v ~= nil) coin.n:set(v and tostring(v) or '')
        end
      elseif self.big then -- (owner 2026-12-18) a short question, nothing to show: three big pictures, a pyramid
        local b = o.tiles[i]
        P.visible(b.box, true) fset(b.frame, 'a_tile_38x37') P.opa(b.frame, 255)
        P.visible(b.ar_clip, false) P.visible(b.check, false) b.label:set('') b.small:set('')
        P.guard(function() b.box:set({ x = i == 1 and 68 or i == 2 and 28 or 108, y = i == 1 and 200 or 278, w = 76, h = 74 }) end)
        b.pic.put(a.p, 38, 37, 3)
      else
        local b = o.tiles[i]
        P.visible(b.box, true) fset(b.frame, 'a_tile_24x22') P.opa(b.frame, 255)
        P.visible(b.ar_clip, false) P.visible(b.check, false)
        local s_ = a.t and (a.low and a.t or up(a.t)) or '' -- (low: small letters, LITERY)
        local fits = F22:width(s_) <= 42
        b.label:set(fits and s_ or '')
        b.small:set(fits and '' or s_)
        if a.p then b.pic.put(a.p, 24, 22) else b.pic.hide() end
      end
    end
  end

  -- the path game: the arrows (up, left, right; down from the second row) as four tiles
  local DIRS = { { 3, -1 }, { 0, -4 }, { 2, 4 }, { 1, 1 } } -- left, up, down, right: arrow frame, step
  function self:arrows()
    local o = parts
    for i = 1, 4 do
      local b = o.tiles[i]
      P.visible(b.box, true) fset(b.frame, 'a_tile_24x22') b.label:set('') b.small:set('') b.pic.hide()
      fset(b.frame, 'a_tile_19x22')
      P.visible(b.ar_clip, true) P.visible(b.check, false)
      P.move(b.ar, -DIRS[i][1] * 16 * Z, 0)
      P.guard(function() b.box:set({ x = 6 + (i - 1) * 40, y = 340, w = 38 }) b.ar_clip:set({ x = 3 }) end) -- (arrows y340, GO the fifth)
    end
    P.visible(o.play.box, true)
  end
  -- the way laid out so far: small arrows in a row (y392); none: UŁÓŻ TRASĘ
  function self:paint_way()
    local self_ = self
    local o, n = parts, #self_.way
    for j, st in ipairs(o.steps) do
      local v = self_.way[j]
      P.visible(st.clip, v ~= nil)
      if v then
        P.guard(function() st.clip:set({ x = W // 2 - n * 9 + (j - 1) * 18 }) end)
        P.move(st.img, -DIRS[v][1] * 16, 0)
      end
    end
    P.visible(o.path.holder, n == 0)
  end

  local function correct(self_)
    P.src(parts.prof, 'a_teacher_cheer')
    self_.right = self_.right + (self_.tries == 0 and 1 or 0)
    self_.wait = 6 -- 0.6 s, then the next task
  end

  function self:answer(i)
    local t = self.task
    if not t or self.wait or game:debounced() then return end
    if t.mode == 'clock' then
      local step = t.show.step or 5
      local h, m = self.hand // 60, self.hand % 60
      if i == 1 then h = (h + 1) % 12 elseif i == 2 then m = (m + step) % 60 end
      self.hand = h * 60 + m
      if i < 3 then fset(parts.tiles[3].frame, 'a_tile_24x22') end
      set_clock(h == 0 and 12 or h, m)
      if i == 3 then
        if (h == 0 and 12 or h) == t.goal.h and m == t.goal.m then correct(self)
          fset(parts.tiles[3].frame, 'a_green_24x22')
        else
          self.tries = self.tries + 1 fset(parts.tiles[3].frame, 'a_red_24x22')
          self.hand = (t.goal.h % 12) * 60 + m -- (the hint: the hour hand set right; the minutes are the child's)
          set_clock(t.goal.h, m)
        end
      end
      return
    elseif t.mode == 'path' then -- an arrow adds a step; GO walks the whole way
      if self.walk then return end
      if i <= 4 then
        if #self.way < #parts.steps then self.way[#self.way + 1] = i self:paint_way() end
      elseif #self.way > 0 then
        self.at = t.show.start hero_at(self.at)
        self.walk = { k = 0, t = 3 }
      end
      return
    end
    if i == t.right then
      if t.mode ~= 'odd' then look(t, i, 'green') elseif t.show.kind == 'wools' then fset(parts.wools[i].frame, 'a_green_19x22') end
      local b = parts.tiles[i]
      if b and not t.words and t.scene ~= 'market' and t.mode ~= 'odd' then -- (board pl:correct: a tick at the green tile's corner)
        P.guard(function() b.check:set({ x = 32, y = 2 }) end)
        P.visible(b.check, true)
      end
      correct(self)
    elseif t.show.kind == 'wools' then -- a wrong block's tile goes red (as the other tiles, owner 2026-12-18)
      self.tries = self.tries + 1
      fset(parts.wools[i].frame, 'a_red_19x22')
      P.src(parts.prof, 'a_teacher_think')
    elseif t.mode == 'odd' then -- a wrong picture of the row fades
      self.tries = self.tries + 1
      local slot = #t.show.list > 4 and parts.small[i] or parts.mid[i]
      P.opa(slot.img, 90)
    else
      -- (board pl:hint) the wrong tile goes red (owner 2026-12-18, was grey) and a gold line asks to try again: in the question's place a
      -- moment, then the question again (elsewhere it covered the question or the pictures, owner 2026-12-18)
      self.tries = self.tries + 1
      P.src(parts.prof, 'a_teacher_think')
      look(t, i, 'red')
      local h = parts.hint
      h.str = nil
      P.guard(function() h.holder:set({ y = self.qy - F18G.cap[1] - F18G.cap[2] // 2 }) end)
      self:question(false)
      self.hold = 15
      h:set(self.game == 'count' and L.again or L.try_again)
    end
  end

  function self:flip(i)
    local t, o = self.task, parts
    if not t or t.mode ~= 'pairs' or self.wait or self.open2 or self.gone then return end
    local c = o.cards[i]
    if self.matched[i] or self.first == i then return end
    P.visible(c.back, false) P.visible(c.face, true) c.pic.put(t.show.list[i], 24, 30)
    if not self.first then self.first = i return end
    local a = self.first
    self.first = nil
    if t.show.list[a][2] == t.show.list[i][2] then
      self.matched[a], self.matched[i] = true, true
      self.pairs = self.pairs + 1
      self.gone = { a, i, 5 } -- a found pair goes from the table (owner 2026-12-18)
      if self.pairs * 2 == #t.show.list then
        if self.tries <= #t.show.list // 2 then self.tries = 0 end
        correct(self)
      end
    else
      self.tries = self.tries + 1
      self.open2 = { a, i, 8 }
      if self.tries == 4 then self.peek = 14 end -- (the hint: all of them face up a moment)
    end
  end

  -- the way played: a step each 0.3 s; a stone, the edge, a way too long or ending short: try again
  function self:step()
    local t, w, o = self.task, self.walk, parts
    w.t = w.t - 1
    if w.t > 0 then return end
    w.t = 3
    if w.again then -- after a miss: back to the start, the way cleared
      self.walk, self.way, self.at = nil, {}, t.show.start
      -- the hint: the shortest way's first steps laid out already, one more after each miss
      for j = 1, math.min(self.tries, #t.show.way - 1) do self.way[j] = t.show.way[j] end
      hero_at(self.at) self:paint_way() o.hint:set('') P.src(o.prof, 'a_teacher_point')
      return
    end
    local function miss(msg)
      self.tries = self.tries + 1
      w.again, w.t = true, 10
      for _, st in ipairs(o.steps) do P.visible(st.clip, false) end
      P.src(o.prof, 'a_teacher_think')
      o.hint.str = nil
      P.guard(function() o.hint.holder:set({ y = 400 - F18G.cap[1] - F18G.cap[2] // 2 }) end)
      o.hint:set(msg)
    end
    w.k = w.k + 1
    local d = DIRS[self.way[w.k]][2]
    local n = self.at + d
    if n < 1 or n > 16 or (d == 1 or d == -1) and (n - 1) // 4 ~= (self.at - 1) // 4 or t.show.grid[n] ~= 'grass' then
      return miss(L.try_again)
    end
    self.at = n
    hero_at(n)
    if n == t.show.goal then
      if w.k == t.show.best then self.walk = nil correct(self) else miss(L.shorter) end
    elseif w.k == #self.way then miss(L.try_again) end
  end

  -- POMIŃ: the task left (not right), the next one comes
  function self:skip()
    if not self.task or self.wait or self.walk or game:debounced() then return end
    P.visible(parts.skip, false)
    self.shown = nil
    self.wait = 1
  end

  function self:tick()
    local t = self.task
    if self.hold then self.hold = self.hold - 1 if self.hold <= 0 then self:question(true) end end
    if self.gone then
      local g = self.gone
      g[3] = g[3] - 1
      if g[3] <= 0 then
        for _, j in ipairs({ g[1], g[2] }) do P.visible(parts.cards[j].box, false) end
        self.gone = nil
      end
    end
    -- POMIŃ after two misses (four in the memory game), while nothing moves
    if t then -- (not in the path game: its hint lays the way out step by step)
      P.visible(parts.skip, t.mode ~= 'path' and not self.wait and self.tries >= (t.mode == 'pairs' and 4 or 2))
    end
    if self.peek and not self.open2 then -- the memory hint: every card not yet found face up, then down
      local o = parts
      self.peek = self.peek - 1
      for j, c in ipairs(o.cards) do
        if j <= #t.show.list and not self.matched[j] then
          local up_ = self.peek > 0
          P.visible(c.back, not up_) P.visible(c.face, up_)
          if up_ then c.pic.put(t.show.list[j], 24, 30) else c.pic.hide() end
        end
      end
      if self.peek <= 0 then self.peek = nil end
      return
    end
    if self.open2 then -- two different cards: shown a moment, turned back
      local f = self.open2
      f[3] = f[3] - 1
      if f[3] <= 0 then
        for _, j in ipairs({ f[1], f[2] }) do
          local c = parts.cards[j]
          P.visible(c.back, true) P.visible(c.face, false) c.pic.hide()
        end
        self.open2 = nil
      end
      return
    end
    if self.walk then self:step() return end
    if not self.wait then return end
    self.wait = self.wait - 1
    if self.wait > 0 then return end
    self.wait = nil
    if t.mode == 'missing' and not self.shown then -- the remembered row goes; three of it and the answers come
      self.shown = true
      t.show.list, t.mode = t.show.after, 'shown'
      draw(t)
      self:ask(up(t.q_after))
      self:answers(t)
      return
    end
    self.shown = nil
    if self.n < Academy.TASKS then self:next_task() else self:finish() end
  end

  function self:finish()
    local o = parts
    local xp, done = Academy.finish(state.academy, self.game, self.level, self.right)
    Game.add_xp(state, xp)
    Parent.count(state.parent, 'lessons', P.now())
    ctx.persist()
    local lvl = Game.level(state.xp)
    local from, to = Game.xp_for(lvl), Game.xp_for(lvl + 1)
    o.won:set(string.format(L.xp, xp))
    P.width(o.fill, 156 * (state.xp - from) // math.max(1, to - from))
    o.xp:set(string.format(L.xp_of, state.xp - from, to - from))
    head('academy', done and L.level_done or L.round_end)
    backdrop('green', nil, true)
    P.src(parts.prof, self.right >= Academy.TASKS - 1 and 'a_teacher_cheer' or 'a_teacher_point') -- (a good round: he cheers)
    for _, d in ipairs(o.dots) do P.src(d, 'a_dot_on') end
    self.mode, self.task = 'done', nil
    only('done')
  end

  function self:back()
    if self.mode == 'list' then
      P.pause(parts.timer)
      game:drop(scr)
      scr, parts = nil, nil
      game:show_hub()
    elseif self.mode == 'levels' then self:open()
    else self:levels_of(self.game) end
  end

  function self:open()
    P.note('akademia')
    if not scr then build() end
    self.mode, self.task = 'list', nil
    P.resume(parts.timer)
    head('academy', L.title)
    backdrop('purple_133')
    lib(398, 19)
    self:paint_list()
    only('list')
    ctx.show(scr)
  end

  -- (a task starts with the round's state reset: pairs, the clock's hands)
  local next_task = self.next_task
  function self:next_task()
    self.first, self.open2, self.gone, self.matched, self.pairs, self.shown = nil, nil, nil, {}, 0, nil
    next_task(self)
    if self.task.mode == 'clock' then set_clock(12, 0) end
  end

  return self
end

return M
