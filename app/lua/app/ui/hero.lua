-- Hero screen (v0.6, ADR 0005): the hero's level and XP bar, the hero wearing the chosen armour,
-- four armour slots on the left (helmet, chestplate, leggings, boots), the three carried tools on
-- the right (they fill the mine's tool bar). (v0.6.2-0.6.3: armour cut from the icon drawings, hair hidden
-- under a helmet; the unclear counters row was removed.)
-- A slot opens a picker with the owned pieces that fit it (12 a page; armour can be taken off).
local Game = require('app.domain.game')
local C = require('app.content.mine_blocks')
local Widgets = require('app.ui.widgets')
local BANDS = require('app.content.hero_bands')
local M = {}

local CELL, STEP = Widgets.CELL, Widgets.STEP
local XP_GREEN = 0x7BD84A
local PER = 12
local EMPTY_OPA = 56
local LAYERS = { 'helmet', 'chestplate', 'leggings', 'boots' } -- bands top to bottom (masks do not overlap)

function M.new(ctx)
  local K, P, loc, state, game = ctx.K, ctx.P, ctx.loc, ctx.state, ctx.game
  local W = P.W
  local self = { page = 1 }
  local scr = K.screen()
  self.screen = scr
  K.header(scr, 'h_face', loc.hero)
  -- the level in the smaller font, as the depth in the mine (owner v0.6.12)
  self.level = K.label(scr, W // 2 + 12, 120, '', 'center')
  local _, oh = K.size('xp_orb')
  self.orb = P.image(scr, 0, 120 - oh // 2, 'xp_orb') -- the XP orb sits left of the level text
  self.xpBar = K.progress(scr, 16, 138, W - 32, 9, XP_GREEN)

  -- ---- overview -------------------------------------------------------------------------------
  local ov = P.box(scr, 0, 158, W, 260)
  self.ov = ov
  -- the hero without the hair a helmet hides, that hair, and the armour layers (each cropped to
  -- its box on the hero; art/fx/armor_layers.py draws them after the armour icons)
  -- the hero in four bands (head, torso and arms, legs, feet), each a strip of frames: plain, then
  -- one per armour tier, drawn on him by art/fx/hero_armor.py (owner v0.6.4: armour that fits)
  local HX, HY = (W - BANDS.w) // 2, 20
  self.layers = {}
  for _, slot in ipairs(LAYERS) do
    local b = BANDS[slot]
    local clip = P.box(ov, HX, HY + b[1], BANDS.w, b[2])
    self.layers[slot] = { clip = clip, img = P.image(clip, 0, 0, 'hero_band_' .. slot) }
  end
  self.slots = {}
  for k, slot in ipairs(C.slots) do
    self.slots[slot] = K.tile(ov, 12, 6 + (k - 1) * 50, { id = 'wooden_' .. slot, fn = function() self:pick(slot) end })
  end
  for k, kind in ipairs(C.kinds) do
    self.slots[kind] = K.tile(ov, W - 12 - CELL, 6 + (k - 1) * 50, { id = 'wooden_' .. kind, bar = true, fn = function() self:pick(kind) end })
  end

  -- ---- picker -----------------------------------------------------------------------------------
  local pk = P.box(scr, 0, 158, W, 260)
  self.pk = pk
  self.pkTiles = {}
  local X0 = (W - (4 * STEP - 2)) // 2
  for j = 1, PER do
    local col, row = (j - 1) % 4, (j - 1) // 4
    self.pkTiles[j] = K.tile(pk, X0 + col * STEP, 10 + row * STEP, { bar = true, fn = function() self:choose(j) end })
  end
  self.pkSel = K.highlight(pk) -- gold ring, above the slots
  self.pager = K.pager(pk, 200, function(p) self.page = p self:paint() end)

  K.plaque(scr, 420, loc.back, function()
    if self.slot then self.slot = nil self:paint() else game:show_hub() end
  end)

  -- ---- behaviour --------------------------------------------------------------------------------
  local function set_tile(t, what, armor_slot)
    -- what: a tool instance, an armour id, or nil (an empty armour slot: a faint outline)
    if type(what) == 'table' then
      K.set_icon(t.img, what.id)
      P.opa(t.img, what.dur == 0 and Widgets.DIM or 255)
      if t.bar then K.set_bar(t.bar, what) end
    else
      K.set_icon(t.img, what or 'wooden_' .. armor_slot)
      P.opa(t.img, what and 255 or EMPTY_OPA)
      if t.bar then K.set_bar(t.bar, nil) end
    end
  end

  function self:paint()
    local lv, into, need = Game.level(state.xp)
    local s = string.format(loc.level, lv)
    self.level:set(s)
    P.move(self.orb, W // 2 + 12 - K.text:width(s) // 2 - K.size('xp_orb') - 6)
    K.set_progress(self.xpBar, into, need)
    P.visible(ov, self.slot == nil)
    P.visible(pk, self.slot ~= nil)
    if not self.slot then
      for _, slot in ipairs(C.slots) do
        local id = state.equip[slot]
        set_tile(self.slots[slot], id, slot)
        P.move(self.layers[slot].img, -(id and C.armor[id].tier or 0) * BANDS.w)
      end
      for _, kind in ipairs(C.kinds) do
        local t = Game.active(state, kind)
        set_tile(self.slots[kind], t, kind)
        P.visible(self.slots[kind].img, t ~= nil)
      end
      return
    end
    local slot = self.slot
    local armor = Game.is_armor_slot(slot)
    local list = Game.choices(state, slot)
    if armor then table.insert(list, 1, false) end -- "take it off"
    self.list = list
    local pages = Widgets.pages(#list, PER)
    self.page = math.min(self.page, pages)
    local first = (self.page - 1) * PER
    local cur = armor and state.equip[slot] or Game.active(state, slot)
    local sel
    for j, t in ipairs(self.pkTiles) do
      local what = list[first + j]
      P.visible(t.box, what ~= nil)
      if what ~= nil then
        set_tile(t, what or nil, slot)
        if (what or nil) == cur then sel = t end
      end
    end
    K.put_highlight(self.pkSel, sel)
    self.pager.set(self.page, pages)
  end

  function self:open()
    self.slot = nil
    self:paint()
    ctx.show(scr)
  end

  function self:pick(slot)
    self.slot = slot
    self.page = 1
    self:paint()
  end

  function self:choose(j)
    if not game.playing or game:debounced() then return end
    local what = self.list and self.list[(self.page - 1) * PER + j]
    if what == nil then return end
    if Game.equip(state, self.slot, what or nil) then
      ctx.persist()
      self.slot = nil
      self:paint()
    end
  end

  return self
end

return M
