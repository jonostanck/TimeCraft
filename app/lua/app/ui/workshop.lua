-- Workshop screen: two tabs under the header (v0.6.12, owner: the reference WORKSHOP_SCREEN).
--   CRAFT: the recipes the player has unlocked, four rows a page: the result's icon and name, the
--          ingredients as small icons with the count needed, a chevron; a tapped row gets a gold
--          ring and the green MAKE button under the list makes it (OWNED for a tool already owned).
--   REPAIR: only things that wear (the tools the player owns) with their wear bars; a selected tool
--          shows the material one repair uses and how many the player has, and REPAIR (or FULL).
local Game = require('app.domain.game')
local Workshop = require('app.domain.workshop')
local Parent = require('app.domain.parent')
local C = require('app.content.mine_blocks')
local Widgets = require('app.ui.widgets')
local M = {}

local CELL, STEP = Widgets.CELL, Widgets.STEP
local PER, ROW_STEP, TOP = 4, 54, 146
local SMALL = 22 -- ingredient icon cell (icons_s)

function M.new(ctx)
  local K, P, loc, state, game = ctx.K, ctx.P, ctx.loc, ctx.state, ctx.game
  local W = P.W
  local names = ctx.names or {}
  local self = { tab = 1, page = 1 }
  local scr = K.screen()
  self.screen = scr
  self.title = K.header(scr, 'm_workshop', loc.workshop)
  self.tabs = K.tabs(scr, { 'h_workshop', 'hdr_repair' }, function(k) self:set_tab(k) end)
  local X0 = (W - (4 * STEP - 2)) // 2

  -- ---- craft list --------------------------------------------------------------------------------
  local list = P.box(scr, 0, TOP, W, 300)
  self.list = list
  local RW, RH = K.size('f_row')
  local cw, ch = K.size('g_chev')
  self.rows = {}
  for j = 1, PER do
    local row = K.panel(list, 12, (j - 1) * ROW_STEP, 'f_row')
    local _, icon = K.cell(row, 4, (RH - CELL) // 2, 'dirt')
    local name = { K.label(row, 50, 16, '', 'left'), K.label(row, 50, 16, '', 'left', K.text:spaced(0)) }
    local ing = {}
    for k = 1, 3 do
      local clip = P.box(row, 0, RH - SMALL - 5, SMALL, SMALL)
      ing[k] = { clip = clip, img = P.image(clip, 0, 0, 'icons_s'), n = K.label(row, 0, RH - 5 - SMALL // 2, '', 'left') }
    end
    local chev = P.image(row, RW - 10 - cw, RH - 5 - (SMALL + ch) // 2, 'g_chev')
    self.rows[j] = { box = row, icon = icon, name = name, ing = ing, chev = chev }
    P.on(row, 'clicked', function() self:open_recipe(j) end)
  end
  self.ring = P.image(list, 12, 0, 'f_row_sel')
  self.pager = K.pager(list, PER * ROW_STEP, function(p) self.page = p self:paint() end)
  self.btn, self.btnImg, self.btnText = K.button(list, PER * ROW_STEP + 32, loc.craft, function() self:craft() end, 'main', 150)
  self.flash = P.box(list, 16, 4, CELL - 4, CELL - 4, 0xFFFFFF, 0, 3)
  P.visible(self.flash, false)

  -- ---- repair ----------------------------------------------------------------------------------
  local rep = P.box(scr, 0, TOP, W, 290)
  self.rep = rep
  self.repTiles = {}
  for j = 1, 12 do
    local col, row = (j - 1) % 4, (j - 1) // 4
    self.repTiles[j] = K.tile(rep, X0 + col * STEP, 4 + row * STEP, { bar = true, flash = true, fn = function() self:pick_tool(j) end })
  end
  self.repSel = K.highlight(rep)
  self.repEmpty = K.label(rep, W // 2, 60, loc.empty)
  -- material for one repair: its icon with the player's count, an arrow, the tool with its bar
  local aw2, ah2 = K.size('arrow_r')
  local MX = (W - (2 * CELL + aw2 + 16)) // 2
  -- (this row and the button sit under the last row of tools: self:paint moves the box)
  local mrow = P.box(rep, 0, 0, W, CELL + 70)
  self.mrow = mrow
  self.mat = K.tile(mrow, MX, 0, { count = true })
  self.matArrow = P.image(mrow, MX + CELL + 8, (CELL - ah2) // 2, 'arrow_r')
  self.matTool = K.tile(mrow, MX + CELL + aw2 + 16, 0, { bar = true })
  self.repBtn, self.repBtnImg, self.repBtnText = K.button(mrow, CELL + 18, loc.repair, function() self:repair() end, 'main', 150)

  K.plaque(scr, 420, loc.back, function() game:show_hub() end)

  -- ---- behaviour --------------------------------------------------------------------------------
  local function open_recipes()
    local out = {}
    for _, r in ipairs(C.recipes) do if Workshop.unlocked(state, r) then out[#out + 1] = r end end
    return out
  end
  local function message(s)
    self.title:set(s)
    self.msgUntil = game.tick + 22
  end
  -- how many of each input a recipe needs (its grid letters counted), in input order
  local function needs(r)
    local n = {}
    for g = 1, #r.grid do
      local c = r.grid:sub(g, g)
      if c ~= '.' then local k = c:byte() - 64 n[k] = (n[k] or 0) + 1 end
    end
    return n
  end
  local function set_main_button(img, txt, str, can)
    txt:set(str)
    P.opa(img, can and 255 or Widgets.DIM)
  end
  -- a label moved to a new left edge (text objects keep their x and lay out on the next set)
  local function place(t, x, s)
    t.x, t.str = x, nil
    t:set(s)
  end

  function self:paint()
    local crafting = self.tab ~= 2
    P.visible(list, crafting)
    P.visible(rep, not crafting)
    self.tabs.set(crafting and 1 or 2)
    if crafting then
      local rs = open_recipes()
      self.shown = rs
      local pages = Widgets.pages(#rs, PER)
      self.page = math.min(self.page, pages)
      local first = (self.page - 1) * PER
      local selRow
      for j, row in ipairs(self.rows) do
        local r = rs[first + j]
        P.visible(row.box, r ~= nil)
        if r then
          if r == self.recipe then selRow = j end
          local out = Workshop.result(r)
          local action, can = Workshop.offer(state, r)
          K.set_icon(row.icon, out)
          P.opa(row.icon, (can or action == 'owned') and 255 or Widgets.DIM)
          local s = names[out] or out
          if (r.qty or 1) > 1 then s = s .. ' ×' .. r.qty end
          local fits = K.text:width(s) <= RW - 54 -- (letters closer together when a long name would not fit)
          row.name[1]:set(fits and s or '')
          row.name[2]:set(fits and '' or s)
          -- ingredients: small icon + count needed; one the bag cannot cover is dimmed
          local n, x = needs(r), 50
          for k, slot in ipairs(row.ing) do
            local inp = r.inputs[k]
            P.visible(slot.clip, inp ~= nil)
            if inp then
              P.move(slot.clip, x, RH - SMALL - 5)
              P.move(slot.img, -(C.icon_index[inp[1]] or 0) * SMALL)
              P.opa(slot.img, (state.bag[inp[1]] or 0) >= n[k] and 255 or Widgets.DIM)
              place(slot.n, x + SMALL + 2, tostring(n[k]))
              x = x + SMALL + 2 + K.text:width(tostring(n[k])) + 8
            else
              slot.n:set('')
            end
          end
        end
      end
      P.visible(self.ring, selRow ~= nil)
      if selRow then P.move(self.ring, 12, (selRow - 1) * ROW_STEP) end
      self.pager.set(self.page, pages)
      local r = self.recipe
      if r then
        local action, can = Workshop.offer(state, r)
        set_main_button(self.btnImg, self.btnText, action == 'owned' and loc.owned or loc.craft, can)
      else
        set_main_button(self.btnImg, self.btnText, loc.craft, false)
      end
    else
      local tools = {}
      for _, t in ipairs(state.tools) do tools[#tools + 1] = t end
      table.sort(tools, function(a, b)
        local A, B = C.tools[a.id], C.tools[b.id]
        if A.tier ~= B.tier then return A.tier > B.tier end
        return A.kind < B.kind
      end)
      self.repList = tools
      local sel
      for j, tl in ipairs(self.repTiles) do
        local t = tools[j]
        P.visible(tl.box, t ~= nil)
        if t then
          K.set_icon(tl.img, t.id)
          K.set_bar(tl.bar, t)
          P.opa(tl.img, t.dur == 0 and Widgets.DIM or 255)
          if t.uid == self.repUid then sel = j end
        end
      end
      if not sel then
        -- preselect the most worn tool
        for j, t in ipairs(tools) do
          if not sel or t.dur / C.tools[t.id].durability < tools[sel].dur / C.tools[tools[sel].id].durability then sel = j end
        end
        self.repUid = sel and tools[sel].uid
      end
      P.visible(self.repEmpty.holder, #tools == 0)
      K.put_highlight(self.repSel, sel and self.repTiles[sel])
      local t = sel and tools[sel]
      P.visible(self.mrow, t ~= nil)
      P.move(self.mrow, 0, 4 + math.max(1, (#tools + 3) // 4) * STEP + 16)
      if t then
        local what, can, mat = Workshop.repair_offer(state, t)
        K.set_icon(self.mat.img, mat)
        local have = state.bag[mat] or 0
        self.mat.n:set(tostring(have))
        P.opa(self.mat.img, have > 0 and 255 or Widgets.DIM)
        K.set_icon(self.matTool.img, t.id)
        K.set_bar(self.matTool.bar, t)
        set_main_button(self.repBtnImg, self.repBtnText, what == 'full' and loc.full or loc.repair, can)
      end
    end
  end

  function self:open()
    self.title:set(loc.workshop)
    self:paint()
    ctx.show(scr)
  end

  function self:set_tab(k)
    self.tab = k
    self:paint()
  end

  --- choose the j-th row of the current page (gold ring; MAKE makes it)
  function self:open_recipe(j)
    local r = self.shown and self.shown[(self.page - 1) * PER + j]
    if not r then return end
    self.recipe = r
    self:paint()
  end

  function self:craft()
    if not game.playing or game:debounced() then return end
    local r = self.recipe
    if not r then return end
    local id = r.tool or r.armor or r.output
    local new = id ~= 'wallet' and not state.discoveries[id]
    local done, made, ups = Game.craft(state, r)
    if not done then return end
    -- the parent's counters (POSTĘPY): things made, armour and tools, new encyclopedia cards
    for k, yes in pairs({ crafted = true, gear = r.tool or r.armor, entries = new }) do
      if yes then Parent.count(state.parent, k, P.now()) end
    end
    ctx.persist() -- crafting is atomic and saved at once
    for j = 1, PER do
      if self.shown[(self.page - 1) * PER + j] == r then P.move(self.flash, 16, (j - 1) * ROW_STEP + 4) end
    end
    game:flash(self.flash)
    message(loc.done) -- (a new level shows on the hero screen; LEVEL UP! is too wide for the header)
    if made.id == 'wallet' or ups > 0 then game.wallet_changed() end
    self:paint()
  end

  function self:pick_tool(j)
    local t = self.repList and self.repList[j]
    if not t then return end
    self.repUid = t.uid
    self:paint()
  end

  function self:repair()
    if not game.playing or game:debounced() then return end
    local t
    for _, x in ipairs(state.tools) do if x.uid == self.repUid then t = x end end
    if not t then return end
    local done, ups = Game.repair(state, t)
    if not done then return end
    ctx.persist()
    for j, x in ipairs(self.repList) do if x == t then game:flash(self.repTiles[j].flash) end end
    message(loc.repaired)
    if ups > 0 then game.wallet_changed() end
    self:paint()
  end

  function self:tick(k)
    if self.msgUntil and k >= self.msgUntil then
      self.msgUntil = nil
      self.title:set(loc.workshop)
    end
  end

  return self
end

return M
