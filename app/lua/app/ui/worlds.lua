-- World screen (v0.6.10): the worlds the hero can live in, four a page. The chosen world is the
-- watchface backdrop (owner: what the game holds shows on the watchface). Open worlds by the
-- hero's level (app.domain.game, content world_list); a locked world is dimmed and says from
-- which level it opens. Tap an open world to move there.
local Game = require('app.domain.game')
local Widgets = require('app.ui.widgets')
local M = {}

local PER = 4
local ROW_STEP, TOP = 58, 116

function M.new(ctx)
  local K, P, loc, state, game = ctx.K, ctx.P, ctx.loc, ctx.state, ctx.game
  local W = P.W
  local self = { page = 1 }
  local scr = K.screen()
  self.screen = scr
  K.header(scr, 'h_home', loc.world)
  -- rows in the reference style (PETS / PARENT PANEL boards): framed, the badge left, the name
  -- and a small line under it, a chevron right; the current world has a gold ring
  local RW, ROW_H = K.size('f_row')
  local cw, ch = K.size('g_chev')
  local lw, lh = K.size('ui_lock')
  self.rows = {}
  for j = 1, PER do
    local y = TOP + (j - 1) * ROW_STEP
    local row = K.panel(scr, 12, y, 'f_row')
    local badge = P.image(row, 10, 0, 'badge_plains')
    local name = K.label(row, 56, ROW_H // 2, '', 'left')
    local sub = K.label(row, 56, ROW_H // 2 + 10, '', 'left', K.small)
    local dot = P.box(row, 56, ROW_H // 2 + 6, 7, 7, 0x55D224, 100, 4)
    local lock = P.image(row, RW - 12 - lw // 2 - 6, (ROW_H - lh) // 2, 'ui_lock')
    local chev = P.image(row, RW - 12 - cw, (ROW_H - ch) // 2, 'g_chev')
    local ring = P.image(row, 0, 0, 'f_row_sel')
    self.rows[j] = { box = row, badge = badge, name = name, sub = sub, dot = dot, lock = lock, chev = chev, ring = ring }
    P.on(row, 'clicked', function() self:choose(j) end)
  end
  self.pager = K.pager(scr, TOP + PER * ROW_STEP + 2, function(p) self.page = p self:paint() end)
  K.plaque(scr, 420, loc.back, function() game:show_hub() end)

  local function put(t, ycentre, s, font)
    local y = ycentre - font.cap[1] - font.cap[2] // 2
    t.y = y
    t.str = nil
    P.guard(function() t.holder:set({ y = y }) end)
    t:set(s)
  end

  function self:paint()
    local list = Game.worlds(state)
    self.list = list
    local pages = Widgets.pages(#list, PER)
    self.page = math.min(self.page, pages)
    local first = (self.page - 1) * PER
    for j, r in ipairs(self.rows) do
      local w = list[first + j]
      P.visible(r.box, w ~= nil)
      if w then
        local bw, bh = K.size(w.badge)
        P.src(r.badge, w.badge)
        P.move(r.badge, 10 + (36 - bw) // 2, (ROW_H - bh) // 2)
        P.opa(r.badge, w.open and 255 or Widgets.DIM)
        -- name on top, a small line under it: where the hero lives, or the level that opens it
        local sub = w.current and loc.world_here or (not w.open and string.format(loc.world_locked, w.level)) or nil
        put(r.name, sub and ROW_H // 2 - 8 or ROW_H // 2, loc['world_' .. w.id] or w.id, K.text)
        P.visible(r.dot, w.current)
        r.sub.x = w.current and 67 or 56
        put(r.sub, ROW_H // 2 + 10, sub or '', K.small)
        P.visible(r.lock, not w.open)
        P.visible(r.chev, w.open and not w.current)
        P.visible(r.ring, w.current)
      end
    end
    self.pager.set(self.page, pages)
  end

  function self:open()
    -- start on the page of the current world
    for i, w in ipairs(Game.worlds(state)) do if w.current then self.page = (i - 1) // PER + 1 end end
    self:paint()
    ctx.show(scr)
  end

  function self:choose(j)
    if not game.playing or game:debounced() then return end
    local w = self.list and self.list[(self.page - 1) * PER + j]
    if not w or not w.open or w.current then return end
    if Game.set_world(state, w.id) then
      ctx.persist()
      self:paint()
    end
  end

  return self
end

return M
