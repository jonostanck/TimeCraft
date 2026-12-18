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
    g.state.academy.done = g.state.academy.done or {}
    if lv > 1 then -- (a level opens once the one before is passed: shut, its window; then passed)
      g.state.academy.done[id .. (lv - 1)] = nil
      ac:levels_of(id) ac:start(lv)
      assert(ac.mode ~= 'task', id .. lv .. ' should be shut')
      g.state.academy.done[id .. (lv - 1)] = true
    end
    ac:levels_of(id)
    ac:start(lv)
    for n = 1, Academy.TASKS do
      local t = ac.task
      assert(t, id .. lv .. ' no task ' .. n)
      if t.mode == 'missing' then lvgl.tick(50) end -- (the band's timer, not a direct call)
      if t.mode == 'pairs' then
        -- two different cards first: they turn back on the timer; then every pair, which goes from the table
        local seen, a_, b_ = {}, 1, nil
        for i = 2, #t.show.list do if t.show.list[i][2] ~= t.show.list[1][2] then b_ = i break end end
        ac:flip(a_) ac:flip(b_) lvgl.tick(10)
        for i, p in ipairs(t.show.list) do
          local k = p[2]
          if seen[k] then
            ac:flip(seen[k]) ac:flip(i)
            assert(ac.matched[i] and ac.matched[seen[k]], id .. lv .. ' pair not taken')
            if not ac.wait then lvgl.tick(6) assert(not ac.gone, id .. lv .. ' the pair stays on the table') end
          else seen[k] = i end
        end
      elseif t.mode == 'clock' then
        ac:answer(3) -- (12:00 first: wrong unless asked for; then the hint sets the hour hand)
        if not ac.wait then assert(ac.hand // 60 == t.goal.h % 12, id .. lv .. ' the clock hint') end
        for _ = 1, t.goal.m // t.show.step do ac:answer(2) end -- the minute hand
        if not ac.wait then ac:answer(3) end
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
        ac:answer(way[1] % 4 + 1) ac:answer(5) lvgl.tick(40) -- (a wrong way first: played, missed, cleared)
        assert(#ac.way == math.min(1, #way - 1) and not ac.wait, id .. lv .. ' a wrong way: cleared but the hint')
        assert(#t.show.way == #way, id .. lv .. ' the hint way is a shortest one')
        for j = #ac.way + 1, #way do ac:answer(t.show.way[j]) end
        ac:answer(5)
        lvgl.tick(3 * #way + 3) -- (the way walked)
      else
        if t.ans and #t.ans > 2 and n == 2 then ac:answer(t.right % #t.ans + 1) end
        ac:answer(t.right)
      end
      assert(ac.wait, id .. lv .. ' task ' .. n .. ' (' .. tostring(t.mode) .. ') not solved')
      lvgl.tick(8) -- the timer moves to the next task (0.6 s)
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
    local w = X.lex.at[t.show.pic[2]]
    assert(not w.many, 'counting a picture of many: ' .. w.pl)
  end
end
print('academy counting pictures OK')

-- every task of every game and level (many seeds): the right answer is right (checked apart from the
-- generator), the answers differ as shown, every letter is in the fonts, the texts fit their places
local Upper = require('app.content.upper')
local small, big = require('app.content.font'), require('app.content.font_big')
local a19, a22 = require('app.content.a_font19'), require('app.content.a_font22')
local function up(s) return (s:upper():gsub('[\194-\244][\128-\191]+', Upper)) end
X.up = up
X.fits = function(s_) local w = 0 for ch in s_:gmatch('[%z\1-\127\194-\244][\128-\191]*') do w = w + (a22.glyphs[ch] or { 0, 0, 0 })[3] end return w <= 140 end
local function width(f, s)
  local w = 0
  for ch in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    local g = f.glyphs[ch]
    assert(g or ch == ' ' and false, 'letter missing in the font: "' .. ch .. '" in ' .. s)
    w = w + g[3]
  end
  return w
end
local function key(a) return a.t or (a.p and table.concat(a.p, ',')) or table.concat(a.coins or {}, '+') end
local n = 0
for _, id in ipairs(Academy.GAMES) do
  for lv = 1, Academy.LEVELS do
    for k = 1, 150 do
      local t = Academy.G[id](Academy.rng(k * 7 + lv), lv, X)
      n = n + 1
      local where = id .. ' ' .. lv .. ' #' .. k .. ' (' .. tostring(t.q) .. ')'
      local q = up(t.q)
      if width(a22, q) > 156 then -- two lines at the nearest space to the middle (ui/academy ask)
        local best
        for i in q:gmatch('() ') do if not best or math.abs(i - #q // 2) < math.abs(best - #q // 2) then best = i end end
        assert(best and width(a22, q:sub(1, best - 1)) <= 160 and width(a22, q:sub(best + 1)) <= 160, 'question too long: ' .. where)
      end
      if t.ans then
        assert(t.ans[t.right], 'no right answer: ' .. where)
        local seen = {}
        for _, a in ipairs(t.ans) do
          local kk = key(a)
          assert(not seen[kk], 'two answers alike (' .. kk .. '): ' .. where)
          seen[kk] = true
          if a.t then
            local s = up(a.t)
            local w = t.words and width(a22, s) or width(a22, s)
            assert(w <= (t.words and 140 or (width(a22, s) <= 42 and 42 or 999)), 'answer too wide (' .. s .. '): ' .. where)
            if not t.words and width(a22, s) > 42 then assert(width(a19, s) <= 44, 'answer too wide (' .. s .. '): ' .. where) end
          end
        end
      end
      for _, l in ipairs(t.show.list or {}) do if type(l) == 'string' then assert(width(small, up(l)) <= 184, 'clue too long: ' .. l) end end
      if t.show.t then width(big, up(t.show.t)) end
      -- the right answer, worked out apart from the generator
      local right = t.ans and t.ans[t.right]
      local s = t.show
      if id == 'count' and s.kind == 'pics' then assert(tonumber(right.t) == s.n, where)
      elseif id == 'count' and s.kind == 'pairs_n' then assert(tonumber(right.t) == math.max(s.a, s.b) and s.a ~= s.b, where)
      elseif (id == 'math' or id == 'count') and s.kind == 'text' and s.t:find('= ?', 1, true) or s.kind == 'text' and s.t:find('? =', 1, true) then
        local expr = s.t:gsub('×', '*'):gsub(':', '//'):gsub(' = %?', '')
        if expr:find('?', 1, true) then -- a missing number: x op ? = r
          local x, op, r_ = expr:match('^(%d+) ([%+%-]) %? = (%d+)$')
          local v = tonumber(right.t)
          assert(op and (op == '+' and tonumber(x) + v or tonumber(x) - v) == tonumber(r_), where)
        else
          assert(load('return ' .. expr)() == tonumber(right.t), where .. ' = ' .. tostring(load('return ' .. expr)()))
        end
      elseif id == 'count' and s.kind == 'text' and right and (right.t == '<' or right.t == '>' or right.t == '=') then
        local a_, b_ = s.t:match('(%d+) %? (%d+)')
        a_, b_ = tonumber(a_), tonumber(b_)
        assert(right.t == (a_ < b_ and '<' or a_ > b_ and '>' or '='), where)
      elseif id == 'math' and s.kind == 'sum' then assert(tonumber(right.t) == (s.op == 1 and s.a + s.b or s.a - s.b), where)
      elseif id == 'math' and s.kind == 'scale' then assert(tonumber(right.t) == s.a + s.b, where)
      elseif id == 'coins' and right.coins then
        local sum = 0
        for _, c in ipairs(right.coins) do sum = sum + c end
        assert(sum == s.price, where)
        for i, a in ipairs(t.ans) do
          if i ~= t.right then local w = 0 for _, c in ipairs(a.coins) do w = w + c end assert(w ~= s.price, 'two coin answers pay: ' .. where) end
        end
        assert(#right.coins <= 4, 'too many pieces: ' .. where)
      elseif id == 'clock' and s.kind == 'clock' and t.mode ~= 'clock' and not t.q:find('%d') then
        local hh, mm = right.t:match('(%d+):(%d+)')
        local d = t.q == ac.X.L.hour_later and 1 or t.q == ac.X.L.hour_ago and -1 or 0 -- (an hour later or ago)
        assert(tonumber(hh) % 12 == (s.h + d) % 12 and tonumber(mm) == s.m, where)
      elseif id == 'colors' and s.kind == 'wools' then
        local cnt = {}
        for _, v in ipairs(s.list) do cnt[v] = (cnt[v] or 0) + 1 end
        assert(cnt[s.list[t.right]] == 1, 'the odd one is not alone: ' .. where)
      elseif id == 'colors' and s.kind == 'row' then
        local c, m = nil, 0
        for _, cw in ipairs(X.L.colour_wool) do if t.q:find(cw[2], 1, true) then c = cw[1] end end
        for _, p in ipairs(s.list) do if p[2] == c then m = m + 1 end end
        assert(tonumber(right.t) == m, where)
      end
    end
  end
end
print('academy tasks OK (' .. n .. ' checked)')

-- the skill games (app.domain.arcade): an autopilot keeps its hearts and collects coins; idle, the cart
-- loses them; the balance tips without help and holds with it; the compass finds five directions
local Arcade = require('app.domain.arcade')
do
  for seed = 1, 20 do
    local s = Arcade.cart(seed)
    for _ = 1, 3000 do
      local act
      local mid, right = s.x + Arcade.CART_X + Arcade.CART_W // 2, s.x + Arcade.CART_X + Arcade.CART_W
      for k in pairs(s.gaps) do local d = k * Arcade.CELL - mid if d > -12 and d <= s.v * 3 then act = 'jump' end end
      for _, o in ipairs(s.obs) do
        if o.kind == 'beam' and o.x - mid > 0 and o.x - mid <= s.v * 4 then act = 'duck' end
        if (o.kind == 'mob' or o.kind == 'shooter') and o.x - right > 0 and o.x - right < 24 then act = 'sword' end
      end
      for _, a in ipairs(s.shots) do if a.x - right > 0 and a.x - right < 6 + (2 + s.v) * 3 then act = act or 'duck' end end
      Arcade.cart_step(s, act)
    end
    assert(s.hearts == 3, 'cart autopilot lost a heart, seed ' .. seed)
    assert(s.coins > 15 and s.mobs > 0 and Arcade.metres(s) > 300, 'cart ride too short, seed ' .. seed)
    assert(s.stage == 3, 'the ride never reached the third stage, seed ' .. seed)
    local t = Arcade.cart(seed)
    for _ = 1, 5000 do Arcade.cart_step(t) end
    assert(t.hearts == 0, 'an idle cart keeps its hearts')
  end
  local b = Arcade.balance(3) -- (idle: the crystal rolls off and falls before the minute is out; owner 2026-12-18)
  local n = 0
  while not b.over and n < Arcade.BALANCE_T + Arcade.FALL_T do Arcade.balance_step(b, nil) n = n + 1 end
  assert(b.over and b.fall and b.t < Arcade.BALANCE_T, 'the idle balance should fall and end early')
  b = Arcade.balance(3)
  for _ = 1, Arcade.BALANCE_T do Arcade.balance_step(b, math.max(-1, math.min(1, -(b.wind + b.p * 2 + b.v * 30)))) end
  assert(b.over and Arcade.seconds(b) >= 50, 'a steady hand keeps the crystal in the middle')
  local c = Arcade.compass(4)
  for _ = 1, 120 * Arcade.SECOND do
    if c.over then break end
    Arcade.compass_step(c, c.goal * 22.5) -- (the child turns to the goal: the band's heading in degrees)
  end
  assert(c.over and c.found == Arcade.GOALS, 'the compass round never ends')
  local a = Arcade.check()
  local xp, em = Arcade.finish(a, 'cart', 148, 23)
  assert(xp == 5 and em == 2 and a.coins == 3 and a.best.cart == 148, 'cart end')
  xp, em = Arcade.finish(a, 'cart', 100, 7)
  assert(em == 1 and a.coins == 0 and a.best.cart == 148, 'cart coins carried')
  Arcade.finish(a, 'compass', 4) Arcade.finish(a, 'compass', 5)
  assert(a.best.compass == 5, 'the compass: the most directions')
end
print('arcade OK')
