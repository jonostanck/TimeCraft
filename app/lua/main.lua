-- TimeCraft watchface entry (Xiaomi Smart Band 10, Lua 5.4 + luavgl).
-- Built into one file by tools/bundle.lua: modules arrive through package.preload.
local VERSION = '0.7.0'
-- the collector starts a cycle at 110 % of the live heap, not Lua's 200 % (owner 2026-12-18: the band restarted
-- with 1.2 MB free and 1.7 MB live: garbage could grow the heap to twice that; RedBand-GB caps the growth too),
-- and works four times as fast a step
pcall(collectgarbage, 'incremental', 110, 400)
local P = require('app.platform')
local assets = require('app.content.assets')
local font = require('app.content.font')
local loc = require('app.content.locale_pl')
local Text = require('app.ui.pixeltext')
local Face = require('app.ui.watchface')
local GameUI = require('app.ui.game')
local lastRun = P.read_file(P.BOX) -- (the black box: the previous run's lines, before this run writes its own)

local text = Text.new(P, font, 'font', 1) -- letters 1 px apart everywhere: easier to read (owner 2026-12-18)
local layout = require('app.content.layout')
local big = Text.new(P, require('app.content.font_big'), 'font_big')
local date = Text.new(P, require('app.content.font_date'), 'font_date')
local steps = Text.new(P, require('app.content.font_steps'), 'font_steps')
-- the look comes from the save (apply_look below); tests and the simulator may preview other looks through TC_LOOK
local look = rawget(_G, 'TC_LOOK')
local face = Face.new(P, layout, assets, text, loc, { big = big, date = date, steps = steps, look = look })
local anim
local GameD = require('app.domain.game')
-- the face shows what the game holds (owner v0.6.10: the hero's armour, his pet and the world he
-- lives in show everywhere, the watchface first); a preview look (TC_LOOK) wins in tests and the
-- simulator
local function apply_look(g)
  local l = GameD.look(g.state)
  for k, v in pairs(look or {}) do l[k] = v end
  face:set_look(l)
end
local game
-- two text fonts (owner v0.7.0: no third one): Jersey 20 big, Jersey 10
game = GameUI.new(P, assets, text, big, loc, {
  face = face,
  on_open = function() P.pause(anim) end,
  on_covered = function() face:unload() end,
  on_close = function() apply_look(game) P.resume(anim) end,
})
apply_look(game)

P.on(face.play, 'clicked', function() game:open() end)

-- data: dataman on the band; os.date fallback keeps desktop runs alive
local MAP = { dateDay = 'day', dateMonth = 'month', healthStepCount = 'steps', systemStatusBattery = 'batt',
  systemStatusCharge = 'charge' } -- charging: unverified on the band (Mi Band 8 Pro source list)
local raw = {}
local function on_data(name, v)
  raw[name] = v
  local d = {}
  if MAP[name] then d[MAP[name]] = v end
  if raw.timeHourHigh and raw.timeHourLow and raw.timeMinuteHigh and raw.timeMinuteLow then
    d.hour = raw.timeHourHigh * 10 + raw.timeHourLow
    d.min = raw.timeMinuteHigh * 10 + raw.timeMinuteLow
  end
  face:update(d)
  if d.min then game:refresh_face() end -- the break may have ended
end
local subscribed = P.subscribe(face.root, { 'timeHourHigh', 'timeHourLow', 'timeMinuteHigh', 'timeMinuteLow',
  'dateDay', 'dateMonth', 'healthStepCount', 'systemStatusBattery', 'systemStatusCharge' }, on_data)
if not subscribed then
  local t = os.date('*t')
  face:update({ hour = t.hour, min = t.min, day = t.day, month = t.month, year = t.year, steps = 0, batt = 100 })
end

-- the black box (owner 2026-12-18: band restarts): the previous run's last two lines on the face for 20 s, each
-- in three rows (the time and where; the memory; the time our callbacks take)
local boxFrames
if lastRun and lastRun ~= '' then
  local rows = {}
  for l in lastRun:gmatch('[^\n]+') do rows[#rows + 1] = l end
  local b = P.box(face.root, 4, 104, 204, 126, 0x000000, 85, 6)
  for i = 1, 2 do
    local l = rows[#rows - 2 + i]
    if l then
      local where, mem, cpu = l:match('^(.-) (W.-) (C.*)$')
      for j, t in ipairs({ where or l, mem or '', cpu or '' }) do text:text(b, 4, 4 + ((i - 1) * 3 + j - 1) * 20, t, 'left', 196):set(t) end
    end
  end
  boxFrames = { b = b, n = 300 }
end
P.note()
anim = P.timer(66, function()
  face:step()
  if boxFrames then
    boxFrames.n = boxFrames.n - 1
    if boxFrames.n <= 0 then P.visible(boxFrames.b, false) boxFrames = nil end
  end
end)

pageOnPause = function() game:suspend() P.pause(anim) face:tilt_off() end
pageOnResume = function() face:tilt_on() P.resume(anim) end
function ScreenStateChangedCB(_, now)
  if now == 'ON' then pageOnResume() else pageOnPause() end
end

if rawget(_G, 'TC_TEST') then TC_APP = { face = face, game = game, anim = anim, P = P, version = VERSION } end
