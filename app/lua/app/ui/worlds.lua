-- ŚWIATY (owner's sections package v3, art/source/sections, board worlds_pl_1): the worlds the hero
-- can live in, four rows a page. The chosen world is the watchface backdrop. A row: the world's badge,
-- its name; the current world's row gold with "TU MIESZKASZ"; a locked one dimmed, the padlock on
-- its badge, its name kept and the level that opens it in the top right corner (owner 2026-12-17).
-- Tap an open world to move there, a locked one for its window (the level, the XP bar to it).
local Game = require('app.domain.game')
local Widgets = require('app.ui.widgets')
local M = {}

local PER, TOP, STEP = 4, 102, 64

function M.new(ctx)
  local K, P, loc, state, game = ctx.K, ctx.P, ctx.loc, ctx.state, ctx.game
  local self = { page = 1 }
  local scr = K.screen()
  self.screen = scr
  K.header(scr, 'm_worlds', loc.tiles.worlds)
  local RW = K.size('f_row_56')
  self.rows = {}
  for j = 1, PER do
    local row = P.box(scr, 12, TOP + (j - 1) * STEP, RW, 56)
    local r = { box = row, frame = P.image(row, 0, 0, 'f_row_56'), badge = P.image(row, 8, 6, 'badge_plains'),
      lock = P.image(row, 37, 34, 'm_lock'), name = K.label(row, 64, 28, '', 'left'),
      sub = K.label(row, 64, 39, '', 'left'), lv = K.label(row, RW - 10, 14, '', 'right') }
    self.rows[j] = r
    P.on(row, 'clicked', function() self:choose(j) end)
    K.press(row, r.frame, function() return r.look, r.open and 'f_row_56_on' end) -- (a locked one stays)
  end
  self.pager = K.pager(scr, 384, function(p) self.page = p self:paint() end)
  K.plaque(scr, 420, loc.back, function() game:show_hub() end)
  self.window = K.locked(scr, loc) -- last: over everything

  -- a label's centre line moved (the name sits higher when a line goes under it)
  local function put(t, ycentre, s, font)
    t.y, t.str = ycentre - font.cap[1] - font.cap[2] // 2, nil
    P.guard(function() t.holder:set({ y = t.y }) end)
    t:set(s)
  end

  function self:paint()
    local list = Game.worlds(state)
    self.list = list
    local pages = Widgets.pages(#list, PER)
    self.page = math.min(self.page, pages)
    for j, r in ipairs(self.rows) do
      local w = list[(self.page - 1) * PER + j]
      P.visible(r.box, w ~= nil)
      if w then
        r.look, r.open = w.current and 'f_row_56_gold' or w.open and 'f_row_56' or 'f_row_56_locked', w.open
        P.src(r.frame, r.look)
        P.src(r.badge, w.badge)
        P.opa(r.badge, w.open and 255 or 140)
        P.visible(r.lock, not w.open)
        put(r.name, w.current and 19 or 28, loc['world_' .. w.id] or w.id, K.text)
        r.name:opa(w.open and 255 or 200)
        r.sub:set(w.current and loc.world_here or '')
        r.lv:set(w.open and '' or tostring(w.level))
      end
    end
    self.pager.set(self.page, pages)
  end

  function self:open()
    for i, w in ipairs(Game.worlds(state)) do if w.current then self.page = (i - 1) // PER + 1 end end -- its page
    P.visible(self.window.box, false)
    self:paint()
    ctx.show(scr)
  end

  function self:choose(j)
    if not game.playing or game:debounced() then return end
    local w = self.list and self.list[(self.page - 1) * PER + j]
    if not w or w.current then return end
    if not w.open then
      self.window.show(w.badge, loc['world_' .. w.id] or w.id, w.level, state.xp, Game.xp_for(w.level))
    elseif Game.set_world(state, w.id) then
      require('app.domain.parent').visit(state.parent, Game.world_index(state), P.now())
      ctx.persist()
      self:paint()
    end
  end

  return self
end

return M
