-- PANEL RODZICA (sections package v3, parent-panel-v3.md and its boards parent_pl_*): behind the PIN
-- (set twice on first use; 5 wrong tries wait 60 s) the panel's four parts: CZAS GRY (play and break
-- minutes, daily limit, quiet hours, pause), TREŚCI (a switch for each of the 17 sections), POSTĘPY
-- (the last 7 days: play minutes as bars, then the sections' counters) and KONTO (city, the PIN, start
-- over). Leaving the panel ends the parent's session: the next visit asks for the PIN again.
-- Only the screen shown exists (each is built when shown, the one left is deleted a frame later):
-- every letter of a text is two objects, and the ten screens together would be ~1100.
local Parent = require('app.domain.parent')
local Game = require('app.domain.game')
local Rules = require('app.content.rules')
local Places = require('app.content.places')
local Upper = require('app.content.upper') -- lower to capital, the letters beyond ASCII
local Clock = require('app.domain.clock')
local M = {}

local MUTED = 180 -- the boards' grey second lines (the bitmap font has no colours: dimmed white)
-- the progress pages' rows: a section and its counter (parent-panel-v3.md 2)
local STATS = { { 'academy', 'lessons' }, { 'mine', 'blocks' }, { 'chop', 'wood' }, { 'fishing', 'fish' },
  { 'farm', 'crops' }, { 'walk', 'steps' }, { 'workshop', 'crafted' }, { 'pets', 'fed' }, { 'home', 'placed' },
  { 'hero', 'gear' }, { 'worlds', 'worlds' }, { 'encyclopedia', 'entries' }, { 'chest', 'chests' },
  { 'quests', 'quests' }, { 'trophies', 'trophies' }, { 'market', 'trades' } }

function M.new(ctx)
  local K, P, loc, state, game = ctx.K, ctx.P, ctx.loc, ctx.state, ctx.game
  local L, W = loc.parent, P.W
  local p = state.parent
  local city, again = nil, 0
  local self = {}
  local label, size = K.label, K.size
  local function muted(parent, x, y, s, align, max) -- (max: the room it has, see pixeltext)
    local l = label(parent, x, y, s, align or 'left', nil, max)
    l:opa(MUTED)
    return l
  end
  local function screen(icon, title, back)
    local s = K.screen()
    K.header(s, icon, title)
    K.plaque(s, 420, loc.back, back)
    return s
  end
  local function row(parent, y, frame, fn)
    local w, h = size(frame)
    local b = P.box(parent, 12, y, w, h)
    local r = { box = b, frame = P.image(b, 0, 0, frame) }
    if fn then P.on(b, 'clicked', fn) K.press(b, r.frame, frame) end
    return r
  end
  local sections = {} -- the 17 the parent can switch off (settings never)
  for _, m in ipairs(Rules.menu) do if m.id ~= 'settings' then sections[#sections + 1] = m.id end end
  table.insert(sections, 2, 'agames') -- AKADEMIA: WYBÓR GIER (owner 2026-12-18): a row opening the games' switches
  local A = require('app.content.academy_' .. (loc.id or 'pl'))
  local Academy = require('app.domain.academy')
  local Index = require('app.content.academy_index')
  local function min(n) return string.format(L.min, n) end
  -- the screens' builders: B[name]() -> screen, paint(...)
  local B, cur, scr, paint = {}, nil, nil, nil
  local function go(name, ...)
    P.note('rodzic ' .. name)
    if cur ~= name then
      if scr then game:drop(scr) end
      cur = name
      scr, paint = B[name]()
    end
    paint(...)
    ctx.show(scr)
  end
  --- leave the panel (its screen deleted)
  function self:close() if scr then game:drop(scr) end cur, scr = nil, nil end

  -- ---- PIN --------------------------------------------------------------------------------------
  local entry, mode, first = '', 'enter', nil
  local paint_pin
  function B.pin()
  local pin = screen('icon_pin', 'PIN', function() self.exit() end)
  local prompt = label(pin, W // 2, 112, '')
  local dots = {}
  for i = 1, 4 do dots[i] = P.image(pin, 60 + (i - 1) * 26, 132 - 7, 'pin_dot') end
  function paint_pin(msg)
    prompt:set(msg or L.pin[mode])
    for i, d in ipairs(dots) do P.src(d, i <= #entry and 'pin_dot_on' or 'pin_dot') end
  end
  local function key(i, x, y)
    local b = K.panel(pin, x, y, 'f_key', 'f_key_on')
    P.on(b, 'pressed', function() K.paint(b, true) end)
    for _, ev in ipairs({ 'released', 'lost' }) do P.on(b, ev, function() K.paint(b, false) end) end
    if i == 10 then P.image(b, 18, 18, 'g_del')
    elseif i == 12 then P.image(b, 18, 18, 'g_ok')
    else label(b, 28, 28, tostring(i == 11 and 0 or i), 'center', K.big) end
    P.on(b, 'clicked', function()
      if i == 10 then entry = entry:sub(1, -2) paint_pin()
      elseif i == 12 then self:submit()
      elseif #entry < 4 then entry = entry .. (i == 11 and 0 or i) paint_pin() end
    end)
  end
  for i = 1, 12 do key(i, 16 + (i - 1) % 3 * 64, 160 + (i - 1) // 3 * 64) end
  return pin, function(msg) paint_pin(msg) end
  end

  local function ask(m, msg) mode, entry = m, '' go('pin', msg) end
  function self:submit()
    if #entry < 4 then return end
    local e = entry
    entry = ''
    if mode == 'setup' or mode == 'new' then first = e ask(mode == 'setup' and 'repeat' or 'new2') return end
    if mode == 'repeat' or mode == 'new2' then
      if e ~= first then ask(mode == 'repeat' and 'setup' or 'new', L.pin.differ) return end
      Parent.set_pin(p, e)
      ctx.persist()
      if mode == 'new2' then self:account() else self:panel() end
      return
    end
    local r, wait = Parent.try(p, e, P.now())
    ctx.persist() -- the wrong tries and the wait survive closing the screen
    if r == 'ok' then if mode == 'old' then ask('new') elseif self.pass then self.pass() else self:panel() end
    elseif r == 'wait' then paint_pin(string.format(L.pin.wait, wait))
    else paint_pin(L.pin.wrong) end
  end

  --- the menu's settings tile (or the padlock on the break screen); exit: where BACK goes; pass: what the
  --- right PIN opens (the panel when not given)
  function self:open(exit, pass)
    self.exit, self.pass, again = exit, pass, 0
    p = state.parent
    if not Parent.has_pin(p) then ask('setup') elseif game.passed then self:panel() else ask('enter') end -- (passed: the PIN given on the break screen, until back on the watchface)
  end

  -- ---- the panel --------------------------------------------------------------------------------
  function B.panel()
  local panel = screen('m_settings', L.title, function() self.exit() end)
  local panelSub = {}
  for i, part in ipairs({ 'time', 'content', 'progress', 'account' }) do
    local r = row(panel, 102 + (i - 1) * 72, 'f_row_64', function() self[part](self) end)
    P.image(r.box, 10, 16, 'p_' .. part)
    label(r.box, 50, 21, L[part][1], 'left')
    panelSub[part] = muted(r.box, 50, 44, L[part][2], 'left', 118)
    P.image(r.box, 172, 25, 'g_more')
  end
  return panel, function() panelSub.time:set(string.format(L.time[2], state.time.budget // 60)) end
  end
  function self:panel() go('panel') end
  local function to_panel() self:panel() end

  -- ---- CZAS GRY ---------------------------------------------------------------------------------
  -- a row: its name, its value under it (returned) and [−] [+] calling change(-1 | 1)
  local function stepper(scr, y, name, change)
    local r = row(scr, y, 'f_row_56')
    label(r.box, 10, 16, name, 'left')
    for k, g in ipairs({ 'g_minus', 'g_plus' }) do
      local b = P.box(r.box, 114 + (k - 1) * 36, 13, 30, 30)
      K.press(b, P.image(b, 0, 0, 'f_pg'), 'f_pg')
      P.image(b, 8, 8, g)
      P.on(b, 'clicked', function() change(k * 2 - 3) ctx.persist() end)
    end
    return muted(r.box, 10, 37, '', 'left', 96)
  end
  -- a row with a switch at its right end (flip: turns the setting over); fn: a tap on the rest of it
  local function switch(scr, y, name, flip, fn)
    local r = row(scr, y, 'f_row_56', fn)
    label(r.box, 10, 17, name, 'left')
    r.sub = muted(r.box, 10, 38, '', 'left', 123)
    local hit = P.box(r.box, 120, 0, 68, 56)
    r.sw = P.image(hit, 18, 17, 'switch_off')
    P.on(hit, 'clicked', function() flip() ctx.persist() self:time() end)
    return r
  end
  -- the pause in words: on with an end, "DO 21:45"; else the length chosen
  local function pause_text(on)
    if math.type(on) == 'integer' then return string.format(L.till, os.date('%H:%M', on)) end
    local n = p.pause or 0
    return n == 0 and L.until_off or n < 60 and min(n) or string.format(L.hours, n // 60)
  end
  function B.time()
  local tm = screen('p_time_h', L.time[1], to_panel)
  local tt = state.time
  local tv = {
    stepper(tm, 102, L.times[1], function(d)
      tt.budget = Parent.step(Parent.PLAY, tt.budget // 60, d) * 60 tt.remaining = math.min(tt.remaining, tt.budget) self:time() end),
    stepper(tm, 166, L.times[2], function(d) tt.cooldown = Parent.step(Parent.BREAK, tt.cooldown // 60, d) * 60 self:time() end),
    stepper(tm, 230, L.times[3], function(d) p.limit = Parent.step(Parent.LIMIT, p.limit, d) self:time() end) }
  -- (a tap on the row: the hours; how long)
  local quiet = switch(tm, 294, L.times[4], function() p.quiet = not p.quiet or nil end, function() self:sleep() end)
  local paused = switch(tm, 358, L.times[5], function() Parent.set_pause(p, not Parent.paused(p, P.now()), P.now()) end,
    function() self:pause() end)
  return tm, function()
    tt = state.time
    tv[1]:set(min(tt.budget // 60))
    tv[2]:set(min(tt.cooldown // 60))
    tv[3]:set(p.limit > 0 and min(p.limit) or L.none)
    quiet.sub:set(Parent.hhmm(p.sleep[1]) .. '-' .. Parent.hhmm(p.sleep[2]))
    P.src(quiet.sw, p.quiet and 'switch_on' or 'switch_off')
    local on = Parent.paused(p, P.now())
    paused.sub:set(pause_text(on))
    P.src(paused.sw, on and 'switch_on' or 'switch_off')
  end
  end
  function self:time() go('time') end
  local function retime() self:time() end

  -- ---- SEN (owner 2026-12-17): when the child should go to bed and get up, 30-minute steps: the hero and
  -- his pet sleep then on the face and the game is closed, while the CISZA NOCNA switch is on
  function B.sleep()
  local sl = screen('p_time_h', L.sleep[1], retime)
  local sv = {}
  for i = 1, 2 do
    sv[i] = stepper(sl, 102 + (i - 1) * 64, L.sleep[i + 1], function(d)
      p.sleep[i] = (p.sleep[i] + 30 * d) % 1440 self:sleep() end)
  end
  return sl, function() for i = 1, 2 do sv[i]:set(Parent.hhmm(p.sleep[i])) end end
  end
  function self:sleep() go('sleep') end
  -- ---- WSTRZYMAJ (owner 2026-12-17): how long the pause lasts; on already, it counts anew from now
  function B.pause()
  local ps = screen('p_time_h', L.pause[1], retime)
  local v = stepper(ps, 102, L.pause[2], function(d)
    p.pause = Parent.step(Parent.PAUSE, p.pause or 0, d)
    if Parent.paused(p, P.now()) then Parent.set_pause(p, true, P.now()) end
    self:pause()
  end)
  return ps, function() v:set(pause_text()) end
  end
  function self:pause() go('pause') end

  -- ---- TREŚCI: 6 sections a page ------------------------------------------------------------------
  self.cpage, self.ppage = 1, 1
  function B.content()
  local ct = screen('p_content_h', L.content[1], to_panel)
  local crows = {}
  for j = 1, 6 do
    local r = row(ct, 102 + (j - 1) * 48, 'f_row_42', function()
      local id = sections[(self.cpage - 1) * 6 + j]
      if id == 'agames' then self:agames() elseif id then p.off[id] = not p.off[id] or nil ctx.persist() self:content() end
    end)
    r.icon = P.image(r.box, 8, 7, 'mini_academy')
    r.name = label(r.box, 46, 21, '', 'left')
    r.sw = P.image(r.box, 138, 10, 'switch_on')
    r.more = P.image(r.box, 170, 14, 'g_more')
    crows[j] = r
  end
  local cpager = K.pager(ct, 394, function(pg) self.cpage = pg self:content() end)
  return ct, function()
    for j, r in ipairs(crows) do
      local id = sections[(self.cpage - 1) * 6 + j]
      P.visible(r.box, id ~= nil)
      if id then
        local ag = id == 'agames'
        P.src(r.icon, ag and 'mini_academy' or 'mini_' .. id)
        r.name:set(ag and A.choose_games or loc.tiles[id])
        P.visible(r.sw, not ag)
        P.visible(r.more, ag)
        P.src(r.sw, p.off[id] and 'switch_off' or 'switch_on')
      end
    end
    cpager.set(self.cpage, (#sections + 5) // 6)
  end
  end
  function self:content() go('content') end
  -- AKADEMIA: WYBÓR GIER: the 16 games and the 3 skill games, 6 a page, each with its switch (p.aoff)
  self.apage = 1
  local AG = {}
  for _, g in ipairs(Academy.GAMES) do AG[#AG + 1] = g end
  for _, g in ipairs(Academy.ARCADE) do AG[#AG + 1] = g end
  function B.agames()
  local ag = screen('p_content_h', A.parent_games, function() self:content() end)
  local rows = {}
  for j = 1, 6 do
    local r = row(ag, 102 + (j - 1) * 48, 'f_row_42', function()
      local id = AG[(self.apage - 1) * 6 + j]
      if id then p.aoff = p.aoff or {} p.aoff[id] = not p.aoff[id] or nil ctx.persist() self:agames() end
    end)
    local c = P.box(r.box, 6, 3, 36, 36)
    r.icon = P.image(c, 0, 0, 'a_mini', 2)
    r.name = label(r.box, 46, 21, '', 'left')
    r.sw = P.image(r.box, 138, 10, 'switch_on')
    rows[j] = r
  end
  local pg = K.pager(ag, 394, function(n) self.apage = n self:agames() end)
  return ag, function()
    for j, r in ipairs(rows) do
      local id = AG[(self.apage - 1) * 6 + j]
      P.visible(r.box, id ~= nil)
      if id then
        P.move(r.icon, -(Index.game[id] or 0) * 36, 0)
        r.name:set(A.game[id])
        P.src(r.sw, p.aoff and p.aoff[id] and 'switch_off' or 'switch_on')
      end
    end
    pg.set(self.apage, (#AG + 5) // 6)
  end
  end
  function self:agames() go('agames') end

  -- ---- POSTĘPY: play time, then 6 counters a page; for a period chosen with the arrows by the period's
  -- name (owner 2026-12-17): today, the last 7 days, this month, this year, from the start
  self.period = 2
  function B.progress()
  local pr = screen('p_progress_h', L.progress[1], to_panel)
  local periods = {}
  local function chooser(parent, y) -- the period's name between two arrows; a tap on a side moves it
    local b = P.box(parent, 20, y - 10, W - 40, 20)
    P.image(b, 4, 3, 'g_tri_l')
    P.image(b, W - 50, 3, 'g_tri_r')
    for k = 0, 1 do
      local h = P.box(b, k * (W - 40) // 2, 0, (W - 40) // 2, 20)
      P.on(h, 'clicked', function() self.period = (self.period - 1 + k * 2 - 1) % #Parent.PERIODS + 1 self:progress() end)
    end
    periods[#periods + 1] = muted(b, (W - 40) // 2, 10, '', 'center')
  end
  local week = P.box(pr, 0, 0, W, 380)
  P.image(week, 12, 102, 'f_modal')
  chooser(week, 119)
  local total = label(week, W // 2, 150, '', 'center', K.big)
  local chart = label(week, W // 2, 177, '')
  local bars = {}
  for i = 1, 7 do
    local x = 26 + (i - 1) * 23
    local b = { bar = P.box(week, x, 278, 16, 0, 0x5E9E3A), n = label(week, x + 8, 0, '', 'center'),
      day = muted(week, x + 8, 294, '', 'center', 18) }
    b.top = P.box(b.bar, 0, 0, 16, 2, 0x8BD15A)
    bars[i] = b
  end
  local avgRow = row(week, 326, 'f_row_48')
  label(avgRow.box, 10, 24, L.avg, 'left')
  local avg = label(avgRow.box, 178, 24, '', 'right')
  local list = P.box(pr, 0, 0, W, 380)
  local subtitle = label(list, W // 2, 110, '')
  chooser(list, 127)
  local srows = {}
  for j = 1, 6 do
    local r = row(list, 140 + (j - 1) * 40, 'f_row_38')
    r.icon = P.image(r.box, 8, 5, 'mini_academy')
    r.name = label(r.box, 44, 11, '', 'left')
    r.sub = muted(r.box, 44, 26, '', 'left', 134)
    r.n = label(r.box, 178, 11, '', 'right') -- by the short name: room for 7 digits (steps from the start)
    srows[j] = r
  end
  local ppager = K.pager(pr, 394, function(pg) self.ppage = pg self:progress() end)
  local function place(t, y) -- a number above its bar
    t.y, t.str = y - K.text.cap[1] - K.text.cap[2] // 2, nil
  end
  return pr, function()
    local now, per = P.now(), Parent.PERIODS[self.period]
    for _, l in ipairs(periods) do l:set(L.periods[self.period]) end
    P.visible(week, self.ppage == 1)
    P.visible(list, self.ppage > 1)
    if self.ppage == 1 then
      local sum = Parent.sum(p, 'play', now, per) // 60
      total:set(string.format(L.total, sum // 60, sum % 60))
      P.visible(avgRow.box, per ~= 'day')
      avg:set(min(sum // Parent.span(p, now, per)))
      -- bars: minutes a day for the week; hours a month or a year
      local w, hours, top = Parent.bars(p, now, per), per ~= 'week', 1
      chart:set(#w > 0 and (hours and L.chart_h or L.chart) or '')
      for _, d in ipairs(w) do top = math.max(top, d[1]) end
      if not hours then top = math.max(top, 60) end
      for i, b in ipairs(bars) do
        local d = w[i]
        P.visible(b.bar, d ~= nil) P.visible(b.n.holder, d ~= nil) P.visible(b.day.holder, d ~= nil)
        if d then
          local h = math.max(2, d[1] * 60 // top)
          P.guard(function() b.bar:set({ y = 278 - h, h = h }) end)
          P.fill(b.bar, i == 7 and 0x408DB0 or 0x5E9E3A)
          P.fill(b.top, i == 7 and 0x7CC6E6 or 0x8BD15A)
          place(b.n, 278 - h - 9)
          P.guard(function() b.n.holder:set({ y = b.n.y }) end)
          b.n:set(tostring(hours and d[1] // 60 or d[1]))
          b.day:set(per == 'week' and loc.weekday_short2[d[2]] or string.format(per == 'month' and '%d' or '%02d', d[2])) -- (months as numbers: 3 letters crowd)
        end
      end
    else
      subtitle:set(L.groups[self.ppage - 1])
      for j, r in ipairs(srows) do
        local s = STATS[(self.ppage - 2) * 6 + j]
        P.visible(r.box, s ~= nil)
        if s then
          P.src(r.icon, 'mini_' .. s[1])
          r.name:set(loc.tiles[s[1]])
          r.sub:set(L.stats[s[2]])
          r.n:set(Clock.group(Parent.sum(p, s[2], now, per)))
        end
      end
    end
    ppager.set(self.ppage, 4)
  end
  end
  function self:progress() go('progress') end

  -- ---- KONTO and MIASTO ------------------------------------------------------------------------------
  local cont, cityPage = 1, 1
  -- each continent's cities in the order of their names in this language (Warsaw stays first)
  if loc.id ~= 'en' and not Places.sorted then
    local BASE = {}
    for _, c in ipairs({ { 'ą', 'A' }, { 'ć', 'C' }, { 'ę', 'E' }, { 'ł', 'L' }, { 'ń', 'N' }, { 'ó', 'O' }, { 'ś', 'S' },
      { 'ź', 'Z' }, { 'ż', 'Z' }, { 'Ą', 'A' }, { 'Ć', 'C' }, { 'Ę', 'E' }, { 'Ł', 'L' }, { 'Ń', 'N' }, { 'Ó', 'O' }, { 'Ś', 'S' },
      { 'Ź', 'Z' }, { 'Ż', 'Z' } }) do BASE[c[1]] = c[2] .. '~' end
    local function key(pl) return (pl[2]:gsub('[\195-\197][\128-\191]', BASE):upper()) end
    for _, ct in ipairs(Places) do
      local home = ct[1] == 'europe' and 1 or 0 -- (Warsaw first)
      local rest = { table.unpack(ct[4], home + 1) }
      table.sort(rest, function(x, y) return key(x) < key(y) end)
      for i, pl in ipairs(rest) do ct[4][home + i] = pl end
    end
  end
  Places.sorted = true
  local function city_of(id) -- continent index and the city
    for c, ct in ipairs(Places) do for _, pl in ipairs(ct[4]) do if pl[1] == id then return c, pl end end end
  end
  local function place_name(pl) return (pl[loc.id == 'en' and 3 or 2]:upper():gsub('[\194-\244][\128-\191]+', Upper)) end -- (upper() is ASCII only)
  function B.account()
  local ac = screen('p_account_h', L.account[1], to_panel)
  local function arow(i, name, fn)
    local r = row(ac, 102 + (i - 1) * 64, 'f_row_56', fn)
    r.name = label(r.box, 10, 19, name, 'left')
    r.sub = muted(r.box, 10, 39, '', 'left', 154)
    P.image(r.box, 170, 21, 'g_more')
    return r
  end
  local acCity = arow(1, L.city, function() self:continents() end)
  arow(2, L.lock, function() ask('old') end).sub:set(L.lock_sub)
  -- WIEK DZIECKA (owner 2026-12-18): a tap moves to the next age band; it sets where the games start
  local age = arow(3, A.age, function()
    p.age = (p.age or 2) % #Academy.AGES + 1
    ctx.persist()
    self:account()
  end)
  local hfmt = arow(4, A.clock_format, function() self:timefmt() end)
  local reset = arow(5, L.reset, function()
    again = again + 1
    if again < 3 then self:account() return end
    local fresh = Game.new_state(P.now())
    for k in pairs(state) do state[k] = nil end
    for k, v in pairs(fresh) do state[k] = v end
    state.parent, state.place = p, city -- the parent's settings and the city stay
    ctx.persist()
    game.wallet_changed()
    self:account()
  end)
  return ac, function()
    city = state.place
    local c, pl = city_of(city or Clock.guess(Places, P.std_zone(), loc.place))
    if pl then acCity.sub:set(place_name(pl)) cont = c end
    age.sub:set(A.ages[p.age or 2])
    hfmt.sub:set(A.formats[p.hfmt == 24 and 2 or p.hfmt == 12 and 3 or 1])
    reset.sub:set(again > 0 and string.format(L.again, 3 - again) or '')
    again = again % 3
  end
  end
  function self:account() go('account') end
  -- FORMAT GODZINY (owner board time_format, 2026-12-18): automatic (the band's setting is not readable:
  -- the city's region), 24 or 12 hours; the watchface follows it
  function B.timefmt()
  local tf = K.screen()
  K.header(tf, 'p_time_h', A.clock_format)
  K.plaque(tf, 440, loc.back, function() self:account() end)
  local Text = require('app.ui.pixeltext')
  local function font(n) return Text.new(P, require('app.content.' .. n), n) end
  local F16, F19, F22 = font('a_font16'), font('a_font19'), font('a_font22')
  label(tf, W // 2, 112, A.preferences, 'center', F22)
  local rows = {}
  for i, v in ipairs({ false, 24, 12 }) do
    local b = P.box(tf, 12, 132 + (i - 1) * 67, 188, 60)
    local r = { box = b, frame = P.image(b, 0, 0, 'a_tile_94x30', 2) }
    label(b, 12, 18, A.formats[i], 'left', F22)
    r.sub = label(b, 12, 40, i == 1 and A.auto_sub or i == 2 and '13:45' or '1:45 PM', 'left', F19)
    r.ok = P.image(b, 160, 18, 'a_check', 2)
    P.on(b, 'clicked', function() p.hfmt = v or nil ctx.persist() self:timefmt() end)
    rows[i] = r
  end
  local info = P.box(tf, 12, 344, 188, 68)
  P.image(info, 0, 0, 'a_tile_94x34', 2)
  local now = label(info, 94, 17, '', 'center', F22)
  label(info, 94, 38, A.fallback[1], 'center', F16)
  label(info, 94, 56, A.fallback[2], 'center', F16):opa(MUTED)
  return tf, function()
    local on = p.hfmt == 24 and 2 or p.hfmt == 12 and 3 or 1
    for i, r in ipairs(rows) do
      P.src(r.frame, i == on and 'a_green_94x30' or 'a_tile_94x30')
      r.sub:opa(i == on and 255 or MUTED)
      P.visible(r.ok, i == on)
    end
    local place = state.place or Clock.guess(Places, P.std_zone(), loc.place)
    now:set(string.format(A.now, string.format(A.hours, Clock.h12(p.hfmt, place) and 12 or 24)))
  end
  end
  function self:timefmt() go('timefmt') end
  -- MIASTO in two steps (owner 2026-12-17): the continent, then its countries' capitals (Warsaw first), 5 a page; names in the game's language
  function B.continents()
  local cn = screen('p_account_h', L.city, function() again = 0 self:account() end)
  for j, ct in ipairs(Places) do
    local r = row(cn, 102 + (j - 1) * 48, 'f_row_42', function() cont, cityPage = j, nil self:cities() end)
    label(r.box, 12, 21, ct[loc.id == 'en' and 3 or 2], 'left')
    P.image(r.box, 170, 14, 'g_more')
  end
  return cn, function() end
  end
  function self:continents() go('continents') end
  function B.cities()
  local cs = K.screen()
  local title = K.header(cs, 'p_account_h', '')
  K.plaque(cs, 420, loc.back, function() self:continents() end)
  local cityRows = {}
  local function list() return Places[cont][4] end
  for j = 1, 5 do
    local r = row(cs, 102 + (j - 1) * 56, 'f_row_48', function()
      local pl = list()[(cityPage - 1) * 5 + j]
      if pl then state.place = pl[1] ctx.persist() self:cities() end
    end)
    r.name = label(r.box, 12, 24, '', 'left')
    r.ok = P.image(r.box, 154, 14, 'g_ok')
    cityRows[j] = r
  end
  local cpg = K.pager(cs, 384, function(pg) cityPage = pg self:cities() end)
  return cs, function()
    local cur, l = state.place or Clock.guess(Places, P.std_zone(), loc.place), list()
    title:set(Places[cont][loc.id == 'en' and 3 or 2])
    if not cityPage then -- the chosen city's page, else the first
      cityPage = 1
      for i, pl in ipairs(l) do if pl[1] == cur then cityPage = (i - 1) // 5 + 1 end end
    end
    for j, r in ipairs(cityRows) do
      local pl = l[(cityPage - 1) * 5 + j]
      P.visible(r.box, pl ~= nil)
      if pl then
        local on = pl[1] == cur
        P.src(r.frame, on and 'f_row_48_gold' or 'f_row_48')
        P.visible(r.ok, on)
        r.name:set(place_name(pl))
      end
    end
    cpg.set(cityPage, (#l + 4) // 5)
  end
  end
  function self:cities() go('cities') end

  function self:shown() return scr end
  return self
end

return M
