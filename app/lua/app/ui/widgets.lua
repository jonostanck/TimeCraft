-- Shared game UI pieces: screens, section header, buttons, 44 px item slots, bars, tabs, pager.
-- v0.6.12 (owner: everything in the reference boards' look, art/reference/owner/ui_kit_board.png,
-- screen_library_*.png): every frame is an image drawn at its final size by tools/ui_kit.py
-- (app/content/ui_frames.lua): octagon, dark outline, light rim, gradient; slate tiles, green for
-- the chosen tile and the main action, grey for BACK, a gold ring for the chosen slot or row.
-- Swipes belong to the band's system UI (ADR 0002), so long lists turn pages with arrow buttons.
local C = require('app.content.mine_blocks')
local M = {}

M.BG = 0x110E1A -- screen (sampled from the boards)
M.DIM = 96 -- icon opacity for things the player cannot use or afford yet
M.CELL, M.STEP = 44, 46
M.HEAD_Y = 68 -- header line centre (v0.6.24: 24 px lower, the section icon clear of the band's
-- notification light at the top centre)
local RIM, TRACK, BAR_OK, BAR_MID, BAR_LOW = 0x4A4560, 0x0A0810, 0x55D224, 0xF0C419, 0xD24C5F
local BTN = { 96, 120, 150, 188 } -- button width classes (frames f_btn_<kind>_<w>)

function M.new(P, assets, text, big, small)
  local W, H = P.W, P.H
  local K = { P = P, W = W, H = H, text = text, big = big, small = small or text, screens = {}, assets = assets }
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
  local function cy(t, y) return y - t.cap[1] - t.cap[2] // 2 end
  --- text centred vertically on ycentre
  function K.label(parent, x, ycentre, s, align, t)
    t = t or text
    return t:text(parent, x, cy(t, ycentre), s, align or 'center')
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
  function K.button(parent, y, str, fn, kind, min_w)
    kind = kind or 'main'
    local glyph = kind == 'back' and 'g_left' or 'g_play'
    local gw, gh = K.size(glyph)
    local tw = big:width(str)
    -- BACK hugs its word (owner v0.6.19): a narrower margin, so the 120 class fits it
    local need = math.max(min_w or 0, (kind == 'back' and 24 or 36) + gw + 8 + tw)
    local w = BTN[#BTN]
    for _, c in ipairs(BTN) do if c >= need then w = c break end end
    local b = P.box(parent, (W - w) // 2, y, w, K.ph)
    local img = P.image(b, 0, 0, 'f_btn_' .. kind .. '_' .. w)
    local x0 = (w - (gw + 8 + tw)) // 2
    P.image(b, x0, (K.ph - gh) // 2, glyph)
    local l = K.label(b, x0 + gw + 8 + tw // 2, K.ph // 2, str, 'center', big)
    P.on(b, 'clicked', fn)
    return b, img, l
  end
  --- the BACK button at the foot of every screen
  function K.plaque(parent, y, str, fn) return K.button(parent, K.BACK_Y, str, fn, 'back') end
  --- section header (reference boards): the section icon left of its name, the pair centred,
  --- a thin rule below
  function K.header(parent, iconName, title)
    local iw, ih = K.size(iconName)
    -- icon above the title, both centred (owner v0.6.14)
    local img = P.image(parent, (W - iw) // 2, M.HEAD_Y - 18 - ih, iconName) -- (owner v0.6.24: a wider gap)
    local l = K.label(parent, W // 2, M.HEAD_Y, title, 'center', big)
    P.box(parent, 24, M.HEAD_Y + 22, W - 48, 1, RIM, 100)
    return l, img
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
    if opts.count then o.n = K.label(t, CELL - 2, CELL - 8, '', 'right', K.small) end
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
      local gw, gh = K.size(glyph)
      local g = P.image(b, (bw - gw) // 2, (bh - gh) // 2, glyph)
      P.on(b, 'clicked', function()
        local p = pg.page + d
        if p >= 1 and p <= pg.pages then pg.page = p fn(p) end
      end)
      return g -- (LVGL objects are userdata: no extra fields on them)
    end
    pg.prev = button(W // 2 - 44 - bw, 'g_tri_l', -1)
    pg.next = button(W // 2 + 44, 'g_tri_r', 1)
    pg.text = K.label(row, W // 2, bh // 2, '1 / 1')
    pg.row = row
    function pg.set(page, pages)
      pg.page, pg.pages = page, pages
      P.visible(row, pages > 1)
      pg.text:set(page .. ' / ' .. pages)
      -- image opacity only (a box's opa would need a layer on the band)
      P.opa(pg.prev, page > 1 and 255 or M.DIM)
      P.opa(pg.next, page < pages and 255 or M.DIM)
    end
    return pg
  end
  function K.show(r)
    for _, s in ipairs(K.screens) do P.visible(s, s == r) end
  end
  return K
end

--- Pages needed for n entries, per entries a page (at least one page).
function M.pages(n, per) return math.max(1, (n + per - 1) // per) end

return M
