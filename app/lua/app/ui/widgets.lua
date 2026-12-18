-- Shared game UI pieces: screens, section header, buttons, 44 px item slots, bars, tabs, pager.
-- v0.6.12 (owner: everything in the reference boards' look, art/reference/owner/ui_kit_board.png,
-- screen_library_*.png): every frame is an image drawn at its final size by tools/ui_kit.py
-- (app/content/ui_frames.lua): octagon, dark outline, light rim, gradient; slate tiles, green for
-- the chosen tile and the main action, grey for BACK, a gold ring for the chosen slot or row.
-- Swipes belong to the band's system UI (ADR 0002), so long lists turn pages with arrow buttons.
local C = require('app.content.mine_blocks')
local Clock = require('app.domain.clock')
local M = {}

M.BG = 0x1D1828 -- screen (sampled from the owner's menu boards, art/source/menu)
M.DIM = 96 -- icon opacity for things the player cannot use or afford yet
M.CELL, M.STEP = 44, 46
M.HEAD_Y = 68 -- header line centre (v0.6.24: 24 px lower, the section icon clear of the band's
-- notification light at the top centre)
local RIM, TRACK, BAR_OK, BAR_MID, BAR_LOW = 0x4A4560, 0x0A0810, 0x55D224, 0xF0C419, 0xD24C5F
local BTN = { 96, 120, 150, 188 } -- button width classes (frames f_btn_<kind>_<w>; BACK: one, 120)

function M.new(P, assets, text, big)
  local W, H = P.W, P.H
  local K = { P = P, W = W, H = H, text = text, big = big, screens = {}, assets = assets }
  local CELL = M.CELL
  local ix = C.icon_index

  function K.size(n) local a = assets[n] return a and a[1] or 0, a and a[2] or 0 end
  --- a frame (image name) at x, y; with on (another frame's name, the chosen look) K.paint swaps
  --- between the two. Children go on the returned box, above the frame.
  local looks = setmetatable({}, { __mode = 'k' })
  function K.panel(parent, x, y, base, on)
    local w, h = K.size(base)
    local o = P.box(parent, x, y, w, h)
    local l = { off = P.image(o, 0, 0, base) }
    if on then
      l.on = P.image(o, 0, 0, on)
      P.visible(l.on, false)
    end
    looks[o] = l
    return o, w, h
  end
  function K.paint(o, on)
    local l = looks[o]
    if l.on then P.visible(l.on, on) P.visible(l.off, not on) end
  end
  --- a tappable frame turns green while held (owner 2026-12-18: every tile): img shows frame, or
  --- frame .. '_on' while the finger is on box. frame: a name, or a function giving the frame shown
  --- now and its green one (none: not tappable now)
  function K.press(box, img, frame)
    local look = type(frame) == 'function' and frame or function() return frame, frame .. '_on' end
    P.on(box, 'pressed', function() local _, on = look() if on then P.src(img, on) end end)
    for _, ev in ipairs({ 'released', 'lost' }) do P.on(box, ev, function() P.src(img, (look())) end) end
  end
  local function cy(t, y) return y - t.cap[1] - t.cap[2] // 2 end
  --- text centred vertically on ycentre
  function K.label(parent, x, ycentre, s, align, t, max)
    t = t or text
    return t:text(parent, x, cy(t, ycentre), s, align or 'center', max)
  end
  function K.screen()
    local r = P.box(nil, 0, 0, W, H, M.BG)
    P.on(r, 'clicked', function() end) -- swallow taps: the face below never gets them
    P.visible(r, false)
    K.screens[#K.screens + 1] = r
    return r
  end
  function K.icon(parent, name, cx, top)
    local w = K.size(name)
    return P.image(parent, cx - w // 2, top, name)
  end
  K.ph = 40
  K.BACK_Y = 440 -- the BACK button of every screen
  --- button in the reference style: BACK grey with a left arrow, the main action green with a
  --- play mark (kind 'main'); the narrowest width class that fits the text (or min_w); a pressed
  --- look while held. Returns box, frame image, label.
  local spaced = text:spaced(3)
  function K.button(parent, y, str, fn, kind, min_w)
    kind = kind or 'main'
    if kind == 'back' then -- the menu boards' BACK (owner 2026-12-17), 120 wide (clear of the screen's
      -- rounded bottom): the arrow and the word centred together
      local w, h = K.size('f_btn_back_120')
      local b = P.box(parent, (W - w) // 2, y, w, h)
      local img = P.image(b, 0, 0, 'f_btn_back_120')
      local tw = spaced:width(str)
      local x0 = (w - (20 + 12 + tw)) // 2
      P.image(b, x0, 14, 'g_left')
      local l = K.label(b, x0 + 32 + tw // 2, 24, str, 'center', spaced)
      P.on(b, 'clicked', fn)
      K.press(b, img, 'f_btn_back_120') -- green while pressed (owner 2026-12-18)
      return b, img, l
    end
    local gw, gh = K.size('g_play')
    local tw = big:width(str)
    local need = math.max(min_w or 0, 36 + gw + 8 + tw)
    local w = BTN[#BTN]
    for _, c in ipairs(BTN) do if c >= need then w = c break end end
    local b = P.box(parent, (W - w) // 2, y, w, K.ph)
    local img = P.image(b, 0, 0, 'f_btn_' .. kind .. '_' .. w)
    local x0 = (w - (gw + 8 + tw)) // 2
    P.image(b, x0, (K.ph - gh) // 2, 'g_play')
    local l = K.label(b, x0 + gw + 8 + tw // 2, K.ph // 2, str, 'center', big)
    P.on(b, 'clicked', fn)
    return b, img, l
  end
  --- the BACK button at the foot of every screen
  function K.plaque(parent, y, str, fn) return K.button(parent, K.BACK_Y, str, fn, 'back') end
  --- section header (reference boards): the section icon above its name, both centred, a rule below
  function K.header(parent, iconName, title)
    -- the section's coloured menu icon above its title, both centred (owner v0.6.14, 2026-12-17), the
    -- menu's line under them
    local iw, ih = K.size(iconName)
    local img = P.image(parent, (W - iw) // 2, M.HEAD_Y - 14 - ih, iconName)
    local l = K.label(parent, W // 2, M.HEAD_Y, title, 'center', big)
    P.box(parent, 14, M.HEAD_Y + 22, W - 28, 2, 0x77698D)
    return l, img
  end
  --- the window of a locked thing (sections package v3, owner 2026-12-17; board worlds_pl_locked_modal):
  --- over the screen, dimmed; its picture with the padlock, its name, the level that opens it, the XP bar
  --- to that level, OK. As much room above the picture and below OK as beside OK (owner 2026-12-18).
  --- OK or a tap anywhere closes it. Make it last on its screen (it must be on top).
  function K.locked(parent, loc)
    local d = P.box(parent, 0, 0, W, H, 0x000000, 55)
    P.on(d, 'clicked', function() P.visible(d, false) end)
    local mw, mh = K.size('f_window')
    local T = (H - mh) // 2
    P.image(d, (W - mw) // 2, T, 'f_window')
    local w = { box = d, pic = P.image(d, (W - 48) // 2, T + 34, 'm_lock') }
    P.image(d, 115, T + 62, 'm_lock')
    w.name = K.label(d, W // 2, T + 89, '')
    w.level = K.label(d, W // 2, T + 114, '', 'center', big)
    w.n1 = K.label(d, W // 2, T + 112, '') -- (a section switched off: two lines instead of the level and bar)
    w.n2 = K.label(d, W // 2, T + 134, '')
    w.bar = P.box(d, 0, T + 130, W, 54)
    P.image(w.bar, 26, 0, 'xp_bar')
    w.fill = P.box(w.bar, 28, 2, 0, 10)
    P.image(w.fill, 0, 0, 'xp_fill')
    w.xp = K.label(w.bar, W // 2, 28, '')
    w.tip = K.label(w.bar, W // 2, 46, '')
    local ok = P.box(d, (W - 120) // 2, T + 186, 120, 46)
    P.image(ok, 0, 0, 'f_ok')
    K.label(ok, 60, 23, loc.ok)
    P.on(ok, 'clicked', function() P.visible(d, false) end)
    P.visible(d, false)
    local function open(pic, name, level, l1, l2)
      P.src(w.pic, pic)
      w.name:set(name)
      w.level:set(level)
      w.n1:set(l1)
      w.n2:set(l2)
      P.visible(w.bar, level ~= '')
      P.visible(d, true)
    end
    function w.show(pic, name, level, xp, need)
      P.width(w.fill, K.size('xp_fill') * math.min(xp, need) // need)
      w.xp:set(string.format(loc.unlock[2], Clock.group(xp), Clock.group(need)))
      w.tip:set(loc.unlock[3])
      open(pic, name, string.format(loc.unlock[1], level), '', '')
    end
    --- a section the parent switched off (parent panel): its picture and name, why, no bar
    function w.note(pic, name, l1, l2) open(pic, name, '', l1, l2) end
    return w
  end
  -- one 44 px cell of the icon strip (blocks, items, emerald, hand, tools, armour)
  function K.cell(parent, x, y, id)
    local clip = P.box(parent, x, y, CELL, CELL)
    local img = P.image(clip, -(ix[id] or 0) * CELL, 0, 'icons')
    return clip, img
  end
  function K.set_icon(img, id) P.move(img, -(ix[id] or 0) * CELL) end
  --- an item slot (dark frame) holding an icon, a count in its corner and an optional bar
  function K.tile(parent, x, y, opts)
    opts = opts or {}
    local t = K.panel(parent, x, y, 'f_slot')
    local img = P.image(t, -(ix[opts.id or 'dirt'] or 0) * CELL, 0, 'icons')
    local o = { box = t, img = img, x = x, y = y }
    if opts.count then o.n = K.label(t, CELL - 2, CELL - 8, '', 'right') end
    if opts.bar then o.bar = K.bar(t, 5, CELL - 8, CELL - 10) end
    if opts.flash then
      o.flash = P.box(t, 2, 2, CELL - 4, CELL - 4, 0xFFFFFF, 0, 3)
      P.visible(o.flash, false)
    end
    if opts.fn then P.on(t, 'clicked', opts.fn) end
    return o
  end
  --- gold ring placed round the chosen slot (drawn above it: put it after the slots)
  function K.highlight(parent)
    local s = P.image(parent, 0, 0, 'f_sel')
    P.visible(s, false)
    return s
  end
  function K.put_highlight(s, tile)
    P.visible(s, tile ~= nil)
    if tile then P.move(s, tile.x - 3, tile.y - 3) end
  end
  -- durability bar: a dark track with a rim, filled green / yellow / red (5 px: 1-px detail smears)
  function K.bar(parent, x, y, w)
    local bg = P.box(parent, x, y, w, 5, RIM, 100, 2)
    local fill = P.box(bg, 1, 1, w - 2, 3, BAR_OK, 100, 1)
    return { bg = bg, fill = fill, w = w - 2 }
  end
  function K.set_bar(bar, inst)
    P.visible(bar.bg, inst ~= nil)
    if not inst then return end
    local max = C.tools[inst.id].durability
    local f = inst.dur / max
    P.visible(bar.fill, inst.dur > 0)
    P.width(bar.fill, math.max(2, math.floor(bar.w * f + 0.5)))
    P.fill(bar.fill, f > 0.5 and BAR_OK or f > 0.2 and BAR_MID or BAR_LOW)
  end
  --- progress bar (reference: a framed track): returns { bg, fill, w }; K.set_progress(bar, have, need)
  function K.progress(parent, x, y, w, h, color)
    local bg = P.box(parent, x, y, w, h, RIM, 100, h // 2)
    P.box(bg, 1, 1, w - 2, h - 2, TRACK, 100, (h - 2) // 2)
    local fill = P.box(bg, 1, 1, w - 2, h - 2, color, 100, (h - 2) // 2)
    return { bg = bg, fill = fill, w = w - 2 }
  end
  function K.set_progress(bar, have, need)
    local f = need > 0 and math.min(1, have / need) or 0
    P.visible(bar.fill, have > 0)
    P.width(bar.fill, math.max(4, math.floor(bar.w * f + 0.5)))
  end
  --- tabs under the header (reference: small, the chosen one green), each an icon; fn(k) on tap
  function K.tabs(parent, icons, fn)
    local tabs = {}
    local tw = K.size('f_tab')
    local x0 = (W - (#icons * tw + (#icons - 1) * 8)) // 2
    for k, name in ipairs(icons) do
      local b, _, th = K.panel(parent, x0 + (k - 1) * (tw + 8), M.HEAD_Y + 32, 'f_tab', 'f_tab_on')
      local iw, ih = K.size(name)
      P.image(b, (tw - iw) // 2, (th - ih) // 2, name)
      P.on(b, 'clicked', function() fn(k) end)
      tabs[k] = b
    end
    function tabs.set(k) for n, b in ipairs(tabs) do K.paint(b, n == k) end end
    return tabs
  end
  --- pager row: small arrow buttons and "page / pages"; hidden when everything fits on one page
  function K.pager(parent, y, fn)
    local pg = { page = 1, pages = 1 }
    local bw, bh = K.size('f_pg')
    local row = P.box(parent, 0, y, W, bh)
    local function button(x, glyph, d)
      local b = K.panel(row, x, 0, 'f_pg')
      K.press(b, looks[b].off, 'f_pg')
      local gw, gh = K.size(glyph)
      P.image(b, (bw - gw) // 2, (bh - gh) // 2, glyph)
      P.on(b, 'clicked', function()
        pg.page = (pg.page - 1 + d) % pg.pages + 1 -- round (owner 2026-12-17): after the last, the first
        fn(pg.page)
      end)
    end
    button(W // 2 - 28 - bw, 'g_tri_l', -1)
    button(W // 2 + 28, 'g_tri_r', 1)
    pg.text = K.label(row, W // 2, bh // 2, '1 / 1')
    pg.row = row
    function pg.set(page, pages)
      pg.page, pg.pages = page, pages
      P.visible(row, pages > 1)
      pg.text:set(page .. ' / ' .. pages)
    end
    return pg
  end
  function K.show(r)
    K.current = r
    for _, s in ipairs(K.screens) do P.visible(s, s == r) end
  end
  --- the shown screen slides up in from the bottom, or (out) down out of view, easing in and out
  --- (10 frames of 33 ms); `done` runs when it ends, then a screen slid out is put back in place
  function K.slide(out, done)
    local r, prev = K.current, K.sliding
    if prev and prev.out then P.move(prev.r, 0, 0) end -- reopened while closing
    if not r then if done then done() end return end
    K.sliding = { r = r, n = 0, out = out, done = done }
    if not out then P.move(r, 0, H) end
    K.slider = K.slider or P.timer(33, function()
      local s = K.sliding
      if not s then return end
      s.n = s.n + 1
      local t = s.n / 10
      local e = t < 0.5 and 4 * t ^ 3 or 1 - (2 - 2 * t) ^ 3 / 2
      P.move(s.r, 0, math.floor(H * (s.out and e or 1 - e) + 0.5))
      if s.n < 10 then return end
      K.sliding = nil
      P.pause(K.slider)
      if s.done then s.done() end
      if s.out then P.move(s.r, 0, 0) end
    end)
    P.resume(K.slider)
  end
  return K
end

--- Pages needed for n entries, per entries a page (at least one page).
function M.pages(n, per) return math.max(1, (n + per - 1) // per) end

return M
