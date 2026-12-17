-- The hero wearing his armour, one picture for every place he appears (owner, v0.6.10: what the
-- hero wears shows everywhere, the watchface first). Four bands (head, torso and arms, legs, feet),
-- each a strip of frames: plain, then one per armour tier (art/fx/hero_armor.py); a clip per band
-- shows the frame of the tier worn in that slot. Sizes: hero_* (hero screen, x2 pixels) and wf_*
-- (watchface and small pictures, the hero's own pixels).
local M = {}
M.SLOTS = { 'helmet', 'chestplate', 'leggings', 'boots' } -- top to bottom (masks do not overlap)

--- @param bands table generated <prefix>_bands.lua { w, h, <slot> = { y, h } }
--- @param armor table|nil slot -> tier (0 = none)
--- @param suffix string|nil image name suffix ('_n': the figure's night look)
function M.new(P, parent, x, y, bands, prefix, armor, suffix)
  local self = { w = bands.w, h = bands.h, clips = {}, imgs = {}, y = y, lift = 0, breath = 0 }
  self.box = P.box(parent, x, y, bands.w, bands.h)
  for _, slot in ipairs(M.SLOTS) do
    local b = bands[slot]
    local clip = P.box(self.box, 0, b[1], bands.w, b[2])
    self.clips[slot] = { o = clip, y = b[1] }
    self.imgs[slot] = P.image(clip, 0, 0, prefix .. '_band_' .. slot .. (suffix or ''))
  end
  --- show the worn tiers
  function self:set(a)
    for _, slot in ipairs(M.SLOTS) do P.move(self.imgs[slot], -((a or {})[slot] or 0) * bands.w) end
  end
  --- idle breathing: head and torso sink one pixel (the legs stay)
  function self:breathe(on)
    local d = on and 1 or 0
    if d == self.breath then return end
    self.breath = d
    for _, slot in ipairs({ 'helmet', 'chestplate' }) do
      local c = self.clips[slot]
      P.move(c.o, 0, c.y + d)
    end
  end
  --- hop: the whole hero rises dy pixels (negative = up)
  function self:hop(dy)
    if dy == self.lift then return end
    self.lift = dy
    P.move(self.box, x, y + dy)
  end
  self:set(armor)
  return self
end

return M
