-- The game behind PLAY: hub, mine (tool wear, mine level bar), backpack (pages), workshop
-- (app.ui.workshop), hero (app.ui.hero), break screen and summary.
-- Every mutation goes through app.domain.game; play time through app.domain.gate (GameGate);
-- the state is saved through app.domain.save (A/B copies) on entry, every reserved lease, every
-- mined block, craft, repair, equipment change, exit and screen-off.
local Game = require('app.domain.game')
local Gate = require('app.domain.gate')
local Save = require('app.domain.save')
local Mine = require('app.domain.mine')
local C = require('app.content.mine_blocks')
local Rules = require('app.content.rules')
local Widgets = require('app.ui.widgets')
local WorkshopUI = require('app.ui.workshop')
local HeroUI = require('app.ui.hero')
local WorldsUI = require('app.ui.worlds')
local AcademyUI = require('app.ui.academy')
local ParentUI = require('app.ui.parent')
local Parent = require('app.domain.parent')
local Figure = require('app.ui.hero_figure')
local WF = require('app.content.wf_bands')
local okSW, SWING = pcall(require, 'app.content.swing') -- swing poses (tools/swing_frames.py)
if not okSW then SWING = nil end
local M = {}

local CELL, STEP = Widgets.CELL, Widgets.STEP
local DEPTH_BROWN = 0xC48A4C
local BAG_PER = 16

function M.new(P, assets, text, big, loc, opts)
  local W, H = P.W, P.H
  local self = { playing = false, tick = 0 }
  local K = Widgets.new(P, assets, text, big)
  local label, plaque, size = K.label, K.plaque, K.size

  -- ---- state -----------------------------------------------------------------------------
  local store = Save.store({ read = P.read_file, write = P.write_file },
    P.SAVE_DIR .. P.SAVE_PREFIX .. '_a.sav', P.SAVE_DIR .. P.SAVE_PREFIX .. '_b.sav')
  local loaded = store:load()
  local state = loaded and Game.validate(loaded)
  if not state then
    -- unreadable save: keep a copy for diagnosis (never silently destroyed), then start fresh
    for _, p in ipairs(store.paths) do
      local raw = P.read_file(p)
      if raw then P.write_file(p .. '.bad', raw) self.recovered = true end
    end
    state = Game.new_state(P.now())
  end
  self.state = state
  local function persist()
    local ok = store:save(Game.snapshot(state))
    if not ok then self.save_failed = true end
    return ok
  end
  self.persist = persist

  local function show(r)
    K.show(r)
    self.current = r
  end
  -- flashes run on the fx timer
  self.flashes = {}
  function self:flash(o)
    P.visible(o, true)
    P.bg_opa(o, 90)
    self.flashes[#self.flashes + 1] = { o = o, t = self.tick }
  end
  local function wallet_changed()
    if opts.face then opts.face:update({ emeralds = state.wallet }) end
  end
  self.wallet_changed = wallet_changed

  -- shared context for the screen modules
  local ok, names = pcall(require, 'app.content.names_' .. (loc.id or 'pl')) -- item names (workshop)
  local ctx = { K = K, P = P, loc = loc, state = state, game = self, persist = persist, show = show, names = ok and names or nil }

  -- ---- hub (owner 2026-12-17, GPT package art/source/menu): the TIME [watch] CRAFT brand, 18 tiles
  -- (rules.menu) 6 a page on 3 pages; a tile green while pressed, a locked one dimmed with a padlock and
  -- its level in the top right corner, its name kept (owner); a dot when something good waits
  local hub = K.screen()
  -- (owner: the board 8 px lower, the pager 12 px: as much space above the pager as below it)
  P.image(hub, (W - size('m_brand')) // 2, 42, 'm_brand') -- (clear of the screen's rounded top)
  P.box(hub, 14, 88, W - 28, 2, 0x77698D)
  local TW, TH = size('f_tile')
  self.tiles = {}
  for i = 1, 6 do
    local t = K.panel(hub, 12 + (i - 1) % 2 * (TW + 4), 102 + (i - 1) // 2 * (TH + 8), 'f_tile', 'f_tile_on')
    local tile = { box = t, off = P.image(t, 0, 0, 'f_tile_off'), icon = P.image(t, 22, 10, 'm_academy'),
      lock = P.image(t, 40, 31, 'm_lock'), dot = P.image(t, 80, 6, 'm_dot'), name = label(t, 46, 63, '', 'center'),
      lv = label(t, TW - 8, 13, '', 'right') }
    P.on(t, 'pressed', function() if not tile.locked then K.paint(t, true) end end)
    for _, ev in ipairs({ 'released', 'lost' }) do P.on(t, ev, function() K.paint(t, false) end) end
    P.on(t, 'clicked', function()
      if tile.locked then self:show_locked(tile.m) elseif tile.fn then tile.fn() end
    end)
    self.tiles[i] = tile
  end
  self.hubPage = 1
  self.hubPager = K.pager(hub, 384, function(p) self.hubPage = p self:show_hub() end)

  -- ---- mine: header, mine level + depth bar, 4x5 grid, tool bar ---------------------------
  -- (the mine and the backpack are built when opened and deleted back in the menu: drop_sections)
  local mine, bag
  local X0, Y0 = (W - (Mine.COLS * STEP - 2)) // 2, 94 + 126 + 4 -- (the grid under the digging scene: SY + SH + 4)
  local function build_mine()
  mine = K.screen()
  K.header(mine, 'm_mine', loc.mine)
  -- the digging scene (owner v0.6.17, the reference MINE board): the cave wall behind the whole
  -- screen below the header, a lantern on it, the depth over the scene, the hero on the rock
  -- floor, dressed as he is, swinging the tool in his hand at the block just tapped; chips fly.
  -- The grid sits on the same wall.
  -- v0.6.24 (owner, the reference again): the scene is a wall of rock blocks, the hero on a ledge
  -- of them, the block he digs one of the blocks of the rock face at the right; the grid below
  -- sits on the plain screen
  local SY, SH = 94, 126
  local cave = P.box(mine, 0, SY, W, SH, 0x0B0910)
  local FLOOR = SH - 14 -- feet line inside the cave box (the ledge shows its top 14 px)
  -- back wall: rows of stone blocks, every other row shifted half a block, in the shade
  for r = 0, 2 do
    for c = -1, 4 do K.cell(cave, c * CELL + (r % 2) * (CELL // 2), r * CELL - 20, 'stone') end
  end
  P.box(cave, 0, 0, W, SH, 0x0B0910, 62)
  -- the ledge he stands on
  for c = 0, 4 do K.cell(cave, c * CELL - 10, FLOOR, 'stone') end
  P.box(cave, 0, FLOOR, W, 14, 0x0B0910, 25)
  self.torchGlow = P.image(cave, 6 + 18 - 40, 40 + 34 - 40, 'glow_w40')
  P.image(cave, 6, 40, 'lantern_l')
  P.box(mine, 14, SY + 4, W - 28, 32, 0x0B0910, 55, 8) -- under the depth, so it reads on the rock
  self.mineMsg = label(mine, W // 2, SY + 14, '')
  self.depthBar = K.progress(mine, 22, SY + 25, W - 44, 7, DEPTH_BROWN)
  local BX, BY = W - 8 - CELL, FLOOR - CELL -- the block being dug: one block of the rock face
  K.cell(cave, BX, BY - CELL, 'stone')
  K.cell(cave, BX, BY - 2 * CELL, 'stone')
  local HX, HY = BX - 70, FLOOR - WF.h
  self.digHero = Figure.new(P, cave, HX, HY, WF, 'wf')
  if SWING and assets['dg_band_chestplate'] then P.src(self.digHero.imgs.chestplate, 'dg_band_chestplate') end
  self.digBlock, self.digBlockImg = K.cell(cave, BX, BY, 'stone')
  self.digCrack = P.image(self.digBlock, 0, 0, 'crack')
  -- the tool, then the arm over its handle (his fist holds it)
  self.digToolClip = P.box(cave, 0, 0, 1, 1)
  self.digToolImg = P.image(self.digToolClip, 0, 0, SWING and 'dg_tool_rest' or 'star')
  self.digArmClip = P.box(cave, 0, 0, 1, 1)
  self.digArmImg = P.image(self.digArmClip, 0, 0, SWING and 'dg_arm_rest' or 'star')
  P.visible(self.digArmClip, SWING ~= nil)
  self.dig = { BX = BX, BY = BY, FLOOR = FLOOR, HX = HX, HY = HY, pose = 'rest', dx = 0, dy = 0 }
  self.chips = {}
  for n = 1, 10 do
    local o = P.box(cave, 0, 0, 3, 3, 0x888888)
    P.visible(o, false)
    self.chips[n] = { o = o }
  end
  self.cells = {}
  for i = 1, Mine.CELLS do
    local col, row = (i - 1) % Mine.COLS, (i - 1) // Mine.COLS
    local clip, img = K.cell(mine, X0 + col * STEP, Y0 + row * STEP, 'dirt')
    local crack = P.image(clip, 0, 0, 'crack')
    local flash = P.box(clip, 0, 0, CELL, CELL, 0xFFF8EC, 0)
    P.visible(flash, false)
    self.cells[i] = { clip = clip, img = img, crack = crack, flash = flash }
    P.on(clip, 'clicked', function() self:hit(i) end)
  end
  -- tool bar: hand + the tools the hero carries (chosen on the hero screen), with their wear
  local TY = Y0 + Mine.ROWS * STEP + 6
  self.toolSlots = {}
  for k, kind in ipairs({ 'hand', 'pickaxe', 'shovel', 'axe' }) do
    local x = X0 + (k - 1) * STEP
    self.toolSlots[kind] = K.tile(mine, x, TY, { id = 'hand', bar = kind ~= 'hand', fn = function() self:select(kind) end })
  end
  self.toolSel = K.highlight(mine) -- gold ring round the tool in hand
  P.move(self.toolSel, X0 - 3, TY - 3)
  P.visible(self.toolSel, true)
  self.plus = label(mine, 0, 0, '+1')
  P.visible(self.plus.holder, false)
  plaque(mine, 420, loc.back, function() self:show_hub() end)
  end

  -- ---- backpack: materials, 16 per page ---------------------------------------------------
  local function build_bag()
  bag = K.screen()
  K.header(bag, 'm_backpack', loc.bag)
  self.bagEmpty = label(bag, W // 2, 224, loc.empty)
  self.bagIds = {}
  for _, id in ipairs(C.icons) do
    if not C.tools[id] and not C.armor[id] and id ~= 'wallet' then self.bagIds[#self.bagIds + 1] = id end
  end
  self.bagSlots = {}
  for j = 1, BAG_PER do
    local col, row = (j - 1) % 4, (j - 1) // 4
    local x, y = X0 + col * STEP, 122 + row * 50
    K.panel(bag, x, y, 'f_slot') -- every slot framed, empty ones too (reference INVENTORY)
    local clip, img = K.cell(bag, x, y, 'dirt')
    local n = label(bag, x + CELL - 2, y + CELL - 8, '', 'right')
    self.bagSlots[j] = { clip = clip, img = img, n = n }
  end
  self.bagPage = self.bagPage or 1
  self.bagPager = K.pager(bag, 328, function(p) self.bagPage = p self:show_bag() end)
  plaque(bag, 420, loc.back, function() self:show_hub() end)
  end

  -- ---- workshop and hero ------------------------------------------------------------------
  -- built when first opened and deleted back in the menu (owner 2026-12-18: the band ran out of memory in the
  -- Academy with every section's screen kept from the start; the black box: 733 KB free)
  local LAZY = { workshop = WorkshopUI, hero = HeroUI, worlds = WorldsUI }
  setmetatable(self, { __index = function(t, k)
    local m = LAZY[k]
    if m then local v = m.new(ctx) rawset(t, k, v) return v end
  end })
  local function drop_sections()
    for k in pairs(LAZY) do
      local v = rawget(self, k)
      if v then self:drop(v.screen) self[k] = nil end
    end
    if mine then self:drop(mine) mine, self.plusAnim, self.mineMsgUntil = nil, nil, nil end
    if bag then self:drop(bag) bag = nil end
  end
  self.drop_sections = drop_sections
  self.academy = AcademyUI.new(ctx)
  -- the parent panel: only its shown screen exists (app.ui.parent); exit: where its BACK goes
  self.parent = ParentUI.new(ctx)
  function self:open_parent(exit, pass)
    self.parent:open(function() exit() self.parent:close() end, pass and function() pass() self.parent:close() end)
  end
  --- delete a screen built for a while (a frame later: never inside the tap that left it, whose button
  --- would be deleted under its event)
  self.drops = {}
  function self:drop(s)
    P.visible(s, false)
    for i, r in ipairs(K.screens) do if r == s then table.remove(K.screens, i) break end end
    self.drops[#self.drops + 1] = s
  end
  local function drop_now()
    if #self.drops == 0 then return end
    for _, s in ipairs(self.drops) do P.delete(s) end
    self.drops = {}
    pcall(collectgarbage) -- (the browser simulator's Fengari has no GC call)
  end

  -- what each tile opens (the others come with their parts of the plan, GAME_RULES 18)
  local opens = { mine = function() self:show_mine() end, workshop = function() self.workshop:open() end,
    academy = function() self.academy:open() end, backpack = function() self:show_bag() end, hero = function() self.hero:open() end, worlds = function() self.worlds:open() end,
    settings = function() self:open_parent(function() self:show_hub() end) end }
  plaque(hub, 420, loc.back, function() self:close() end)
  -- (over everything of the hub) a locked tile's window (owner): a tap anywhere closes it
  self.locked = K.locked(hub, loc)
  function self:show_locked(m)
    if state.parent.off[m.id] then
      self.locked.note('m_' .. m.id, loc.tiles[m.id], loc.parent.off[1], loc.parent.off[2])
    else
      self.locked.show('m_' .. m.id, loc.tiles[m.id], m.level, state.xp, Game.xp_for(m.level))
    end
  end

  -- ---- break screen (PLAY during the cooldown) --------------------------------------------
  -- the break (sections package v3, board break_pl): the hero and the dog asleep under the tree, when
  -- play comes back (the time, whole minutes left: no ticking seconds, handoff)
  local rest = K.screen()
  K.header(rest, 'icon_break', loc.rest)
  P.image(rest, 0, 96, 'break_scene')
  local back = P.box(rest, 0, 300, W, 108) -- when play comes back; nothing here while nobody knows when
  label(back, W // 2, 12, loc.back_at)
  P.image(back, 26, 26, 'break_box')
  P.image(back, 36, 38, 'hourglass_s')
  self.restTime = label(back, 124, 52, '', 'center', big)
  self.restLeft = label(back, W // 2, 96, '')
  local paused = P.box(rest, 0, 300, W, 80) -- paused until switched off: that instead, big
  for i, s in ipairs(loc.parent.paused) do label(paused, W // 2, 14 + (i - 1) * 27, s, 'center', big) end
  label(rest, W // 2, 416, loc.rest_tip)
  plaque(rest, 420, loc.back, function() self:hide() end)
  P.on(rest, 'clicked', function() self:hide() end)
  -- the parent's way in (owner 2026-12-17): the padlock, the PIN, then the menu for this one play; the
  -- rules stay as set. Only with a PIN set (else a child would set one)
  local unlock = P.box(rest, 148, 96, 64, 64) -- (a finger's size round the small button)
  local ub = K.panel(unlock, 22, 10, 'f_pg')
  P.image(ub, 9, 8, 'm_lock')
  local function pin_in()
    self:open_parent(function() show(rest) end, function()
      Gate.unlock(state.time)
      self:start()
      self.passed = true
    end)
  end
  P.on(unlock, 'clicked', pin_in) P.on(ub, 'clicked', pin_in)

  -- ---- summary (play time used up) ------------------------------------------------------------
  local sum = K.screen()
  -- the hero as he is dressed (the same picture as on the watchface)
  local hh = WF.h
  self.sumHero = Figure.new(P, sum, (W - WF.w) // 2, 70, WF, 'wf')
  label(sum, W // 2, 70 + hh + 24, loc.great, 'center', big)
  label(sum, W // 2, 70 + hh + 56, loc.adventure, 'center', big)
  self.sumRows = {}
  for r = 1, 3 do
    local y = 70 + hh + 90 + (r - 1) * 52
    local row = P.box(sum, 0, y, W, CELL)
    local clip, img = K.cell(row, 0, 0, 'grass_block')
    local n = label(row, 0, CELL // 2, '', 'left')
    self.sumRows[r] = { box = row, clip = clip, img = img, n = n }
  end
  P.on(sum, 'clicked', function() self:hide() end)

  -- ---- behaviour ---------------------------------------------------------------------------
  local function hhmm(t) local d = os.date('*t', t) return string.format('%02d:%02d', d.hour, d.min) end

  function self:refresh_face()
    local st, until_ = Gate.status(state.time, P.now())
    if opts.face then
      opts.face:set_rest(st == 'cooldown', until_ and hhmm(until_))
      opts.face:update({ emeralds = state.wallet })
    end
  end

  local function show_rest(until_, why)
    P.visible(back, until_ ~= nil)
    P.visible(paused, not until_)
    P.visible(unlock, Parent.has_pin(state.parent))
    self.restTime:set(until_ and hhmm(until_) or '')
    local left = until_ and math.max(1, (until_ - P.now() + 59) // 60)
    self.restLeft:set(why and loc.parent.blocked[why] or string.format(loc.minutes_left, left))
    show(rest)
  end
  -- when the parent's rule (pause, quiet hours, daily limit) lets play again: quiet hours at their end,
  -- the limit at midnight, the pause at its end (nil: until the parent switches it off)
  local function parent_until(why)
    if why == 'paused' then return state.parent.paused ~= true and state.parent.paused or nil end
    local d = os.date('*t', P.now())
    d.hour, d.min, d.sec = why == 'quiet' and state.parent.sleep[2] // 60 or 0, why == 'quiet' and state.parent.sleep[2] % 60 or 0, 0
    local t = os.time(d)
    return t > P.now() and t or t + 86400
  end

  --- PLAY: the gate decides between the hub and the break screen.
  function self:open()
    if opts.on_open then opts.on_open() end
    local st, until_ = Gate.status(state.time, P.now())
    local why = Parent.blocked(state.parent, P.now())
    -- (slid in, the face wholly covered: its world out of memory, opts.on_covered)
    if why then show_rest(parent_until(why), why) K.slide(false, opts.on_covered) return end
    if st == 'cooldown' then show_rest(until_) K.slide(false, opts.on_covered) return end
    self:start()
    K.slide(false, opts.on_covered)
  end

  --- play begins: the menu
  function self:start()
    self.passed = false -- (true: let in with the parent's PIN: no rule ends this play, the settings ask no PIN)
    Parent.visit(state.parent, Game.world_index(state), P.now())
    Gate.begin(state.time, P.now())
    Game.session_start(state)
    self.playing = true
    persist()
    P.resume(self.clock)
    P.resume(self.fx)
    self:show_hub()
  end

  function self:show_hub()
    P.note('menu')
    self.drop_sections()
    local lv, page = Game.level(state.xp), self.hubPage
    P.visible(self.locked.box, false)
    self.hubPager.set(page, (#Rules.menu + 5) // 6)
    for i, tile in ipairs(self.tiles) do
      local m = Rules.menu[(page - 1) * 6 + i]
      P.visible(tile.box, m ~= nil)
      if m then
        local off = state.parent.off[m.id] -- switched off by the parent: dimmed with the padlock too
        local locked = off or not Game.ALL_WORLDS_OPEN and lv < m.level
        tile.locked, tile.fn, tile.m = locked, opens[m.id], m
        P.src(tile.icon, 'm_' .. m.id)
        P.opa(tile.icon, locked and 80 or 255)
        P.visible(tile.off, locked) P.visible(tile.lock, locked)
        P.visible(tile.dot, not locked and m.id == 'chest' and #state.chests > 0)
        tile.name:set(loc.tiles[m.id])
        tile.name:opa(locked and 140 or 255)
        tile.lv:set(locked and not off and tostring(m.level) or '')
      end
    end
    show(hub)
  end

  --- debounce for taps that change the state (250 ms at 66 ms frames; GDD 06/07)
  function self:debounced()
    if self.tick - (self.lastHit or -99) < 4 then return true end
    self.lastHit = self.tick
    return false
  end

  -- ---- mine behaviour ----------------------------------------------------------------------
  local function crack_frame(cell, hp, max)
    local done = 1 - hp / max
    local f = hp >= max and 0 or math.min(3, math.max(1, math.ceil(done * 3)))
    P.move(cell.crack, -f * CELL)
  end
  local function paint_cell(i)
    local c, g = self.cells[i], state.mine.grid[i]
    K.set_icon(c.img, g.id)
    crack_frame(c, g.hp, 2 * C.by_id[g.id].hp)
  end
  -- the depth row shows "DEPTH n" over the depth bar, or a short message for a moment
  local function mine_row(msg, ticks)
    self.mineMsgUntil = msg and ticks and (self.tick + ticks) or nil
    local lv, into, need = Game.mine_level(state)
    self.mineMsg:set(msg or string.format(loc.depth, lv)) -- how deep the hero has dug (owner v0.6.12)
    K.set_progress(self.depthBar, into, need)
  end

  local function paint_tools()
    for kind, slot in pairs(self.toolSlots) do
      local inst = kind ~= 'hand' and Game.active(state, kind) or nil
      K.set_icon(slot.img, kind == 'hand' and 'hand' or inst and inst.id or 'hand')
      P.visible(slot.img, kind == 'hand' or inst ~= nil)
      P.opa(slot.img, (inst and inst.dur == 0) and Widgets.DIM or 255)
      if slot.bar then K.set_bar(slot.bar, inst) end
    end
  end

  -- digging scene: chips take the block's colours (base, and its ore's accent)
  local CHIP = { dirt = 0x7B5233, grass_block = 0x5DA130, gravel = 0x8A8580, stone = 0x8C8C8C,
    cobblestone = 0x7E7E7E, oak_log = 0xA87842, coal = 0x2E2E2E, copper_ore = 0xD07A3A, iron_ore = 0xD8B59A,
    gold_ore = 0xF2C230, diamond = 0x6FE3E0, lapis_lazuli = 0x2E5BC8, red_dust = 0xC8352E,
    emerald_ore = 0x3DCB5A, old_coin = 0xE0B040, crystal_star = 0xBFE8FF }
  -- the hero's pose: arm and tool turned for it (rest, up, mid, hit), the whole hero shifted by
  -- dx, dy (he leans into the blow); the arm takes his chestplate's tier, the tool is the one in hand
  local function tool_pose(p, dx, dy)
    local d = self.dig
    d.pose, d.dx, d.dy = p, dx or 0, dy or 0
    P.move(self.digHero.box, d.HX + d.dx, d.HY + d.dy)
    if not SWING then return end
    local m = SWING[p]
    local sx = d.HX + d.dx + SWING.shoulder[1]
    local sy = d.HY + d.dy + WF.chestplate[1] + SWING.shoulder[2] + (self.digHero.breath or 0)
    local tier = (Game.look(state).armor or {}).chestplate or 0
    local _, ah = size('dg_arm_' .. p)
    P.src(self.digArmImg, 'dg_arm_' .. p)
    P.move(self.digArmImg, -tier * m.aw, 0)
    P.move(self.digArmClip, sx - m.ax, sy - m.ay)
    P.width(self.digArmClip, m.aw) P.height(self.digArmClip, ah)
    local inst = state.tool ~= 'hand' and Game.active(state, state.tool) or nil
    local ti
    for k, id in ipairs(SWING.tools) do if inst and id == inst.id then ti = k end end
    P.visible(self.digToolClip, ti ~= nil)
    if ti then
      local _, th = size('dg_tool_' .. p)
      P.src(self.digToolImg, 'dg_tool_' .. p)
      P.move(self.digToolImg, -(ti - 1) * m.tw, 0)
      P.move(self.digToolClip, sx + m.hx - m.tx, sy + m.hy - m.ty)
      P.width(self.digToolClip, m.tw) P.height(self.digToolClip, th)
    end
  end
  function self:swing(id, r)
    K.set_icon(self.digBlockImg, id)
    self.swingAt = { t = self.tick, id = id, broke = r.kind ~= 'crack' and r.kind ~= 'blocked' and r.kind ~= 'broken' and r.kind ~= 'no_tool',
      hp = r.hp, max = r.max, bounce = r.kind == 'blocked' or r.kind == 'broken' or r.kind == 'no_tool' }
    P.visible(self.digBlock, true)
    P.move(self.digCrack, 0)
  end
  local function chips_burst(id, many)
    local base = CHIP[id] or 0x8C8C8C
    for n, ch in ipairs(self.chips) do
      if n > (many and 10 or 5) then break end
      ch.x, ch.y = self.dig.BX + 10 + (n * 7) % 24, self.dig.BY + 8 + (n * 5) % 20
      ch.vx, ch.vy = ((n * 13) % 9) - 5, -3 - (n % 4)
      ch.life = 10
      P.fill(ch.o, n % 3 == 0 and (CHIP[id] or base) or (id:find('ore') or id == 'diamond' or id == 'coal') and 0x8C8C8C or base)
      P.move(ch.o, ch.x, ch.y)
      P.visible(ch.o, true)
    end
  end
  --- one frame of the digging scene (~15 fps)
  function self:dig_step(k)
    local s = self.swingAt
    local a = s and (k - s.t) or 99
    if a == 0 then tool_pose('mid', -1, 0)
    elseif a == 1 then tool_pose('up', -2, -1)
    elseif a == 3 then
      tool_pose('hit', 2, 0)
      if s.bounce then P.move(self.digBlock, self.dig.BX + 2, self.dig.BY)
      elseif s.broke then chips_burst(s.id, true); P.visible(self.digBlock, false)
      else
        chips_burst(s.id, false)
        local done = 1 - (s.hp or 0) / math.max(1, s.max or 1)
        P.move(self.digCrack, -math.min(3, math.max(1, math.ceil(done * 3))) * CELL)
      end
    elseif a == 5 then P.move(self.digBlock, self.dig.BX, self.dig.BY)
    elseif a == 6 then tool_pose('mid', 0, 0)
    elseif a == 8 then tool_pose('rest', 0, 0)
    elseif a == 12 and s.broke then
      -- the next block slides into view
      P.move(self.digCrack, 0)
      P.visible(self.digBlock, true)
    elseif a > 12 then
      -- idle: he breathes, the lantern flickers
      local b = (k // 10) % 2 == 1
      if (self.digHero.breath == 1) ~= b then
        self.digHero:breathe(b)
        tool_pose('rest', 0, 0)
      end
    end
    if k % 3 == 0 then P.opa(self.torchGlow, 170 + ((k * 37) % 7) * 12) end
    for _, ch in ipairs(self.chips) do
      if ch.life and ch.life > 0 then
        ch.life = ch.life - 1
        ch.x, ch.y, ch.vy = ch.x + ch.vx, ch.y + ch.vy, ch.vy + 1
        if ch.life == 0 or ch.y > self.dig.FLOOR then P.visible(ch.o, false) ch.life = 0
        else P.move(ch.o, ch.x, ch.y) end
      end
    end
  end

  function self:show_mine()
    if not mine then build_mine() end
    for i = 1, Mine.CELLS do paint_cell(i) end
    paint_tools()
    if not self:select(state.tool) then self:select('hand') end
    mine_row()
    self.digHero:set(Game.look(state).armor)
    self.swingAt = nil
    tool_pose('rest', 0, 0)
    K.set_icon(self.digBlockImg, state.mine.grid[1].id)
    show(mine)
  end

  function self:select(kind)
    if not Game.select_tool(state, kind) then return false end
    P.move(self.toolSel, self.toolSlots[kind].x - 3)
    return true
  end

  function self:hit(i)
    if not self.playing or self:debounced() then return end
    local was = state.mine.grid[i].id
    local r = Game.mine_hit(state, i)
    if not r then return end
    local c = self.cells[i]
    self:swing(was, r)
    if r.kind == 'blocked' then
      mine_row(loc.too_hard, 22)
    elseif r.kind == 'broken' or r.kind == 'no_tool' then
      mine_row(loc.fix_it, 22)
    elseif r.kind == 'crack' then
      crack_frame(c, r.hp, r.max)
      paint_tools()
      if r.worn_out then mine_row(loc.fix_it, 22) persist() end
    else
      paint_tools()
      self:flash(c.flash)
      paint_cell(i)
      local x, y = X0 + ((i - 1) % Mine.COLS) * STEP + CELL // 2, Y0 + ((i - 1) // Mine.COLS) * STEP + 10
      self.plusAnim = { x = x, y = y, t = self.tick }
      P.visible(self.plus.holder, true)
      if r.worn_out then mine_row(loc.fix_it, 22)
      elseif r.levels > 0 then mine_row(loc.level_up, 30)
      elseif r.depth_up then mine_row(loc.deeper, 26)
      elseif r.new then mine_row(loc.new_find, 22)
      elseif not self.mineMsgUntil then mine_row() end
      Parent.count(state.parent, 'blocks', P.now())
      if r.new then Parent.count(state.parent, 'entries', P.now()) end -- a new encyclopedia card
      persist() -- acquired resources persist immediately
      if r.emeralds or r.levels > 0 then wallet_changed() end
    end
  end

  -- ---- backpack behaviour -------------------------------------------------------------------
  function self:show_bag()
    if not bag then build_bag() end
    local have = {}
    for _, id in ipairs(self.bagIds) do if (state.bag[id] or 0) > 0 then have[#have + 1] = id end end
    local pages = Widgets.pages(#have, BAG_PER)
    self.bagPage = math.min(self.bagPage, pages)
    local first = (self.bagPage - 1) * BAG_PER
    for j, s in ipairs(self.bagSlots) do
      local id = have[first + j]
      P.visible(s.clip, id ~= nil)
      P.visible(s.n.holder, id ~= nil)
      if id then
        K.set_icon(s.img, id)
        s.n:set(tostring(state.bag[id]))
      end
    end
    P.visible(self.bagEmpty.holder, #have == 0)
    self.bagPager.set(self.bagPage, pages)
    show(bag)
  end

  local function show_summary()
    local se = state.session or {}
    local rows = {}
    if (se.blocks or 0) > 0 then rows[#rows + 1] = { 'grass_block', se.blocks } end
    if (se.finds or 0) > 0 then rows[#rows + 1] = { 'crystal_star', se.finds } end
    if (se.emeralds or 0) > 0 then rows[#rows + 1] = { 'wallet', se.emeralds } end
    for r, row in ipairs(self.sumRows) do
      local d = rows[r]
      P.visible(row.box, d ~= nil)
      if d then
        local s = tostring(d[2])
        local w = CELL + 10 + text:width(s)
        local x = (W - w) // 2
        P.guard(function() row.clip:set({ x = x }) end)
        K.set_icon(row.img, d[1])
        row.n.x = x + CELL + 10
        row.n.str = nil
        row.n:set(s)
      end
    end
    self.sumHero:set(Game.look(state).armor)
    self.summaryUntil = self.tick + 8 * 15 -- at most eight seconds
    show(sum)
  end

  -- leave the game: save, hide every screen, back to the watchface
  local function stop_play()
    self.passed = false
    if self.playing then
      Gate.exit(state.time, P.now())
      self.playing = false
      persist()
    end
    P.pause(self.clock)
  end

  function self:close(now)
    stop_play()
    self:hide(now)
  end

  --- back to the face: the panel slides down out of view (now: at once, e.g. the screen went off)
  function self:hide(now)
    P.note('tarcza')
    P.pause(self.fx)
    if now then K.show(nil) else K.slide(true, function() K.show(nil) end) end
    self.current = nil
    self.summaryUntil = nil
    self:refresh_face()
    if opts.on_close then opts.on_close() end
  end

  --- Screen off or face paused: end play time now (GDD: a sleeping display uses no play time).
  function self:suspend()
    if self.current then self:close(true) end
  end

  -- 1 s: play time; a new lease is saved, the end of the budget ends the adventure
  self.clock = P.timer(1000, function()
    if not self.playing then return end
    local panel, t = self.parent:shown(), state.time
    if panel and self.current == panel then -- the parent's settings are not play: no time used, no rule throws him out
      if t.play_from then t.play_from = t.play_from + 1 end
      return
    end
    local st, save = Gate.tick(t, P.now())
    Parent.count(state.parent, 'play', P.now()) -- the week's play minutes (POSTĘPY)
    if not self.passed and Parent.blocked(state.parent, P.now()) then st = 'exhausted' Gate.exit(state.time, P.now()) end -- the limit, quiet hours
    if st == 'exhausted' then
      self.playing = false
      persist()
      P.pause(self.clock)
      show_summary()
    elseif save then
      persist()
    end
  end)
  P.pause(self.clock)

  -- ~15 fps: hit debounce clock, flashes, floating +1, timed messages, summary timeout
  self.fx = P.timer(66, function()
    self.tick = self.tick + 1
    local k = self.tick
    if k % 150 == 0 then P.note() end -- (the black box: every 10 s in the game)
    drop_now()
    for n = #self.flashes, 1, -1 do
      local f = self.flashes[n]
      local age = k - f.t
      if age >= 3 then
        P.visible(f.o, false)
        table.remove(self.flashes, n)
      else
        P.bg_opa(f.o, 90 - age * 30)
      end
    end
    if self.plusAnim then
      local a = k - self.plusAnim.t
      if a > 9 then
        P.visible(self.plus.holder, false)
        self.plusAnim = nil
      else
        local w = text:width('+1')
        P.guard(function() self.plus.holder:set({ x = self.plusAnim.x - w // 2, y = self.plusAnim.y - a * 2 - text.cap[1] }) end)
      end
    end
    if mine and self.mineMsgUntil and k >= self.mineMsgUntil then mine_row() end
    if mine and self.current == mine then self:dig_step(k) end
    local ws = rawget(self, 'workshop')
    if ws then ws:tick(k) end
    if self.summaryUntil and k >= self.summaryUntil then self:hide() end
  end)
  P.pause(self.fx)

  -- (tests: the screens by name; the sections' only while built)
  self.ui = setmetatable({ hub = hub, rest = rest, sum = sum }, { __index = function(_, k)
    if k == 'mine' then return mine elseif k == 'bag' then return bag end
    local v = rawget(self, k)
    return v and v.screen
  end })
  self:refresh_face()
  return self
end

return M
