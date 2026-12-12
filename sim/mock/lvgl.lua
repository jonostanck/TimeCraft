-- Headless stand-in for the band's luavgl module (desktop smoke tests only).
-- Records objects, properties, flags and event handlers so tests can drive the UI.
-- It does NOT prove hardware behaviour.
local M = { objects = {}, timers = {}, unknown = {} }

local Obj = {}
Obj.__index = function(t, k)
  local m = rawget(Obj, k)
  if m then return m end
  M.unknown[k] = true
  return function() end
end

local function new(kind, parent, props)
  local o = setmetatable({ kind = kind, parent = parent, props = {}, flags = {}, handlers = {}, children = {}, paused = false, deleted = false }, Obj)
  if parent then parent.children[#parent.children + 1] = o end
  for k, v in pairs(props or {}) do o.props[k] = v end
  M.objects[#M.objects + 1] = o
  return o
end

function Obj:set(p) for k, v in pairs(p) do self.props[k] = v end end
function Obj:add_flag(f) self.flags[f] = true end
function Obj:clear_flag(f) self.flags[f] = nil end
function Obj:onevent(ev, fn) self.handlers[ev] = fn end
function Obj:onClicked(fn) self.handlers[M.EVENT.CLICKED] = fn end
function Obj:delete() self.deleted = true end
function Obj:pause() self.paused = true end
function Obj:resume() self.paused = false end
function Obj:fire(ev) local h = self.handlers[ev] if h then h(self, ev) end end

function M.Object(parent, props) return new('object', parent, props) end
function M.Label(parent, props) return new('label', parent, props) end
function M.Image(parent, props) return new('image', parent, props) end
function M.Font(name, size) return { name = name, size = size } end
function M.Timer(p) local t = new('timer', nil, p) M.timers[#M.timers + 1] = t return t end
function M.OPA(v) return v end
function M.PCT(v) return v end
function M.HOR_RES() return 212 end
function M.VER_RES() return 520 end
M.FLAG = { CLICKABLE = 1, HIDDEN = 2, SCROLLABLE = 3, EVENT_BUBBLE = 4 }
M.EVENT = { CLICKED = 1, PRESSED = 2, RELEASED = 3, LONG_PRESSED = 4, PRESS_LOST = 5, SHORT_CLICKED = 6, GESTURE = 7 }
M.ALIGN = { TOP_LEFT = 1, CENTER = 2 }
M.indev = { get_act = function() return { get_point = function() return { x = 10, y = 20 } end,
  get_gesture_dir = function() return 0 end } end }

-- Run every non-paused timer callback `n` times.
function M.tick(n)
  for _ = 1, n or 1 do
    for _, t in ipairs(M.timers) do if not t.paused and t.props.cb then t.props.cb(t) end end
  end
end
return M
