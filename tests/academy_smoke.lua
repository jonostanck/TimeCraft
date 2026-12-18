-- AKADEMIA: every game's every level played through the screen under the mock (right answers, a wrong one
-- first on some), the round's end reached, XP given. usage: lua5.4 tests/academy_smoke.lua <bundle.lua>
package.path = 'sim/mock/?.lua;' .. package.path
TC_TEST = true
utf8 = nil
SCRIPT_PATH = 'tmp/app_build/lua/'
local lvgl = require('lvgl')
dofile(arg[1] or 'tmp/app_build_classic/lua/main.lua')
lvgl.tick(10)
TC_APP.face.play:fire(lvgl.EVENT.CLICKED)
local g = TC_APP.game
g.debounced = function() return false end
local ac = g.academy
local Academy = require('app.domain.academy')
g.state.parent.age = 4
local rounds = 0
for _, id in ipairs(Academy.GAMES) do
  for lv = 1, Academy.LEVELS do
    ac:open()
    ac:levels_of(id)
    ac:start(lv)
    for n = 1, Academy.TASKS do
      local t = ac.task
      assert(t, id .. lv .. ' no task ' .. n)
      if t.mode == 'missing' then ac.wait = 1 ac:tick() end
      if t.mode == 'pairs' then
        local seen = {}
        for i, p in ipairs(t.show.list) do
          local k = p[2]
          if seen[k] then ac:flip(seen[k]) ac:flip(i) else seen[k] = i end
        end
      elseif t.mode == 'clock' then
        local step = t.show.step
        for _ = 1, (t.goal.h % 12 * 60 + t.goal.m) // step do ac:answer(2) end
        ac:answer(3)
      elseif t.mode == 'path' then -- walk the shortest way (search)
        local prev, q, goal = { [t.show.start] = 0 }, { t.show.start }, t.show.goal
        local D = { -1, -4, 4, 1 }
        while #q > 0 do
          local c = table.remove(q, 1)
          for i, d in ipairs(D) do
            local nx = c + d
            if nx >= 1 and nx <= 16 and not prev[nx] and t.show.grid[nx] == 'grass' and not ((d == 1 or d == -1) and (nx - 1) // 4 ~= (c - 1) // 4) then
              prev[nx] = { c, i } q[#q + 1] = nx
            end
          end
        end
        local way, c = {}, goal
        while c ~= t.show.start do table.insert(way, 1, prev[c][2]) c = prev[c][1] end
        for _, i in ipairs(way) do ac:answer(i) end
      else
        if t.ans and #t.ans > 2 and n == 2 then ac:answer(t.right % #t.ans + 1) end
        ac:answer(t.right)
      end
      assert(ac.wait, id .. lv .. ' task ' .. n .. ' (' .. tostring(t.mode) .. ') not solved')
      ac.wait = 1
      ac:tick()
    end
    assert(ac.mode == 'done', id .. lv .. ' no end')
    rounds = rounds + 1
  end
end
assert(g.state.xp > 0 and next(g.state.academy.good), 'no XP or progress')
print('academy smoke OK (' .. rounds .. ' rounds, ' .. g.state.xp .. ' XP)')
-- counting shows pictures of one thing each (a picture of three marbles counted as one looked like nine)
local X = { L = require('app.content.academy_pl'), lang = 'pl', index = require('app.content.academy_index'), up = string.upper,
  lex = Academy.lexicon(require('app.content.academy_words'), require('app.content.academy_index')) }
for k = 1, 400 do
  for _, lv in ipairs({ 1, 2, 3 }) do
    local t = Academy.G.count(Academy.rng(k), lv, X)
    local w = X.lex[t.show.pic[2]]
    assert(not w.many, 'counting a picture of many: ' .. w.pl)
  end
end
print('academy counting pictures OK')
