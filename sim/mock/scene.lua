-- What the mock LVGL tree would draw, as a flat list of draw commands (back to front),
-- plus hit testing for clicks. Shared by tests/face_render.lua and the browser simulator.
--   rect x y w h RRGGBB opa(0-255) radius cx0 cy0 cx1 cy1
--   img  x y src opa cx0 cy0 cx1 cy1 [recolor RRGGBB, recolor opa 0-255]
--   zimg the same, drawn zoomed: its integer factor last
local M = {}
local F = math.floor

local function walk(lvgl, o, ax, ay, clip, visit)
  if o.flags[lvgl.FLAG.HIDDEN] or o.deleted then return end
  local p = o.props
  local x, y = ax + (p.x or 0), ay + (p.y or 0)
  local inner = clip
  if o.kind == 'object' then
    local w, h = p.w or 0, p.h or 0
    visit(o, x, y, w, h, clip)
    inner = { math.max(clip[1], x), math.max(clip[2], y), math.min(clip[3], x + w), math.min(clip[4], y + h) }
  elseif o.kind == 'image' then
    visit(o, x, y, nil, nil, clip)
  end
  for _, c in ipairs(o.children) do walk(lvgl, c, x, y, inner, visit) end
end

local function each_root(lvgl, fn)
  for _, o in ipairs(lvgl.objects) do
    if rawget(o, 'parent') == nil and o.kind ~= 'timer' then fn(o) end
  end
end

function M.dump(lvgl, W, H)
  local lines = {}
  each_root(lvgl, function(root)
    walk(lvgl, root, 0, 0, { 0, 0, W or 212, H or 520 }, function(o, x, y, w, h, c)
      local p = o.props
      if o.kind == 'object' then
        if (p.bg_opa or 0) > 0 then
          lines[#lines + 1] = string.format('rect %d %d %d %d %06X %d %d %d %d %d %d', F(x), F(y), F(w), F(h), F(p.bg_color or 0),
            F(p.bg_opa * 255 // 100), F(p.radius or 0), F(c[1]), F(c[2]), F(c[3]), F(c[4]))
        end
      else
        local z = (p.zoom or 256) // 256 -- zimg: a zoomed picture, its factor last
        local line = string.format('%s %d %d %s %d %d %d %d %d', z > 1 and 'zimg' or 'img', F(x), F(y), p.src, F(p.opa or 255), F(c[1]), F(c[2]), F(c[3]), F(c[4]))
        -- image recolor (night tint): colour and strength appended when set
        local ro = p.image_recolor_opa or p.img_recolor_opa or 0
        if ro > 0 then line = line .. string.format(' %06X %d', F(p.image_recolor or p.img_recolor or 0), F(ro)) end
        if z > 1 then line = line .. ' ' .. z end
        lines[#lines + 1] = line
      end
    end)
  end)
  return lines
end

--- Topmost visible object with event handlers under (px, py), or nil.
function M.hit(lvgl, px, py)
  local found
  each_root(lvgl, function(root)
    walk(lvgl, root, 0, 0, { 0, 0, 212, 520 }, function(o, x, y, w, h, c)
      if o.kind == 'object' and next(o.handlers) and px >= math.max(x, c[1]) and py >= math.max(y, c[2])
        and px < math.min(x + w, c[3]) and py < math.min(y + h, c[4]) then
        found = o
      end
    end)
  end)
  return found
end

return M
