-- Pixel-font text: one clip box per glyph showing a window of the font atlas image.
-- Glyph boxes are reused when the text changes.
-- Atlas and metrics come from tools/ttf2atlas.py (a pixel TTF rasterized at its own grid size):
-- every glyph keeps the font's advance width and left side bearing, so spacing is the designer's.
local M = {}
M.__index = M

-- The band's Lua has no `utf8` library (seen on fw 3.2.8): iterate UTF-8 characters by pattern.
local CHAR = '[%z\1-\127\194-\244][\128-\191]*'
local function chars(s) return s:gmatch(CHAR) end
M.chars = chars

--- @param P table platform
--- @param font table metrics { file, h, cap = { top, height }, glyphs = { [ch] = { atlas_x, w, advance, bearing } } }
--- @param atlas string packaged image name (without .bin)
--- @param track integer|nil extra pixels between letters (default 0)
function M.new(P, font, atlas, track)
  return setmetatable({ P = P, font = font, atlas = atlas, track = track or 0, cap = font.cap }, M)
end

-- Lay out a string: calls fn(glyph, x) for each inked glyph, x relative to the ink's left edge.
-- Returns the ink width (first ink pixel to last ink pixel, shadow included).
function M:layout(str, fn)
  local pen, first, right = 0, nil, 0
  for ch in chars(str) do
    local g = self.font.glyphs[ch]
    if g then
      if g[2] > 0 then
        local x = pen + g[4]
        first = first or x
        if fn then fn(g, x - first) end
        right = x + g[2]
      end
      pen = pen + g[3] + self.track
    end
  end
  return first and (right - first) or 0
end

function M:width(str) return self:layout(str) end

--- The same font with its letters n px further apart.
function M:spaced(n) return setmetatable({ P = self.P, font = self.font, atlas = self.atlas, track = n, cap = self.cap }, M) end

function M:height() return self.font.h end

--- Create a text object. align: 'left' (x is the ink's left edge), 'center' (x is its centre)
--- or 'right' (x is its right edge). max: a text wider than that is drawn with its letters closer
--- (no extra spacing) so it still fits.
function M:text(parent, x, y, str, align, max)
  local t = { base = self, r = self, parent = parent, x = x, y = y, align = align or 'left', glyphs = {}, max = max }
  t.holder = self.P.box(parent, x, y, 1, self:height())
  -- glyph boxes are pooled and reused (only move/resize/hide: no object deletion on device)
  function t:set(s)
    if s == self.str then return end
    self.str = s
    local r, P = self.base, self.base.P
    if self.max and r.track > 0 and r:width(s) > self.max then r = r:spaced(0) end
    self.r = r
    local w = r:width(s)
    local left = self.align == 'center' and (self.x - w // 2) or self.align == 'right' and (self.x - w) or self.x
    P.guard(function() self.holder:set({ x = left, w = math.max(1, w) }) end)
    local n = 0
    r:layout(s, function(g, gx)
      n = n + 1
      local slot = self.glyphs[n]
      if not slot then
        local clip = P.box(self.holder, gx, 0, g[2], r:height())
        slot = { clip = clip, img = P.image(clip, -g[1], 0, r.atlas) }
        self.glyphs[n] = slot
      else
        P.guard(function() slot.clip:set({ x = gx, w = g[2] }) end)
        P.move(slot.img, -g[1])
        P.visible(slot.clip, true)
      end
    end)
    for i = n + 1, #self.glyphs do P.visible(self.glyphs[i].clip, false) end
    if self.o then self:opa(self.o) end
  end
  function t:opa(v)
    self.o = v
    for _, g in ipairs(self.glyphs) do self.r.P.opa(g.img, v) end
  end
  t:set(str)
  return t
end

return M
