-- AKADEMIA (docs/content/academy-volume.md, owner decisions 2026-12-18): 16 learning games of 6 levels,
-- rounds of 5 tasks made by code (generators: no stored task lists), the age band that sets where a child
-- starts, XP. Pure Lua, no UI: a task is data the screen draws (app.ui.academy).
--
-- A task: { q = prompt, q2 = small line above it, board = 'green' | 'purple', scene = nil | 'meadow' |
--   'market', show = what the board shows (kind + fields), ans = { answer, ... }, right = index,
--   mode = 'choose' (tap an answer; default) | 'odd' (tap the odd one of show.list) | 'clock' (set the
--   hands) | 'pairs' (memory) | 'path' (walk to the flag) }
-- A picture: { 'lex', i } (the 500 lexicon pictures), { 'shape', s, c }, { 'wool', i }, { 'emo', i },
--   { 'sit', i }, { 'time', i }, { 'clue', i }. An answer: { t = text } or { p = picture }.
local R = require('app.content.rules')
local M = {}

M.GAMES = { 'count', 'math', 'coins', 'clock', 'calendar', 'patterns', 'shapes', 'letters', 'reading', 'colors',
  'memory', 'logic', 'nature', 'riddles', 'feelings', 'words' }
M.ARCADE = { 'cart', 'balance', 'compass' }
M.LEVELS, M.TASKS = 6, 5
M.AGES = { '4-5', '6', '7-8', '9-10' }
M.PER_LEVEL = 3 -- good rounds (4 of 5 right) that finish a level and open the next

-- ---- state ------------------------------------------------------------------------------------------
function M.check(a)
  if type(a) ~= 'table' or type(a.n) ~= 'table' or type(a.best) ~= 'table' or type(a.good) ~= 'table' then
    return { seed = math.random(1, 1000000), n = {}, best = {}, good = {} } -- (each child its own rounds)
  end
  if math.type(a.seed) ~= 'integer' or a.seed < 1 then a.seed = 1 end
  if type(a.done) ~= 'table' then a.done = {} end -- levels finished (their +20 paid once)
  if type(a.seen) ~= 'table' then a.seen = {} end -- the tasks lately seen, a bit set a game and level
  return a
end

--- the games a child sees: the parent's switched-off ones out; WORDS (English) only in the Polish version
function M.games(p, lang)
  local list = {}
  for _, g in ipairs(M.GAMES) do
    local reads = g == 'reading' or g == 'words' -- (age 4-5 reads nothing: those two hidden)
    if not (p.aoff and p.aoff[g]) and (g ~= 'words' or lang == 'pl') and not (reads and p.age == 1) then list[#list + 1] = g end
  end
  for _, g in ipairs(M.ARCADE) do if not (p.aoff and p.aoff[g]) then list[#list + 1] = g end end -- (the skill games last)
  return list
end

--- every level is open (owner 2026-12-18: the age band never locks); the one to play next: one past the
--- best finished; the age band's top (a level above it shows paler)
-- the level to play next: the first not passed (the gold frame); all passed: the top one
function M.next(a, g)
  for i = 1, M.LEVELS do if not (a.done or {})[g .. i] then return i end end
  return M.LEVELS
end
--- open: the first level, then each once the one before is passed, at any age (owner 2026-12-18: a younger
--- child may go on to harder tasks after proving the easier ones)
function M.open(a, g, lv) return lv == 1 or (a.done or {})[g .. (lv - 1)] == true end
-- the age each level is meant for (shown on its tile, a suggestion only): the age bands' levels
M.LV_AGE = { 4, 4, 6, 7, 7, 9 }

--- a finished round: XP (rules: round, first finish of a level), the level's good rounds; returns xp, done
function M.finish(a, g, lv, right)
  local key, xp, done = g .. lv, R.academy.round_xp, false
  a.done = a.done or {}
  if right >= M.TASKS - 1 then
    a.good[key] = (a.good[key] or 0) + 1
    if a.good[key] >= M.PER_LEVEL and not a.done[key] then -- (each level's first finish pays, in any order)
      a.done[key], xp, done = true, xp + R.academy.level_xp, true
      a.best[g] = math.max(a.best[g] or 0, lv)
    end
  end
  return xp, done
end

-- ---- random numbers: Park-Miller (32-bit safe: the browser simulator has 32-bit integers) -------------
local function rng(seed)
  local x = seed % 2147483646 + 1
  local r = {}
  function r.next()
    local hi, lo = x // 127773, x % 127773
    x = 16807 * lo - 2836 * hi
    if x <= 0 then x = x + 2147483647 end
    return x
  end
  function r.int(a, b) return a + r.next() % (b - a + 1) end
  function r.pick(t) return t[r.int(1, #t)] end
  function r.shuffle(t) for i = #t, 2, -1 do local j = r.int(1, i) t[i], t[j] = t[j], t[i] end return t end
  return r
end
M.rng = rng

-- three answers: the right one and two others drawn by `other` until distinct; returns ans, right
local function three(r, right, other, key)
  key = key or function(v) return v end
  local list, seen = { right }, { [key(right)] = true }
  for _ = 1, 40 do
    if #list == 3 then break end
    local v = other()
    if v ~= nil and not seen[key(v)] then seen[key(v)] = true list[#list + 1] = v end
  end
  r.shuffle(list)
  for i, v in ipairs(list) do if key(v) == key(right) then return list, i end end
end
local function texts(list) local t = {} for i, v in ipairs(list) do t[i] = { t = tostring(v) } end return t end
local function pics(list) local t = {} for i, v in ipairs(list) do t[i] = { p = v } end return t end
local function near(r, n, lo, hi, spread)
  return function() return math.max(lo, math.min(hi, n + r.int(-spread, spread))) end
end

-- ---- the lexicon: 500 pictures, "pl|en" a line, 14 categories (index.lex: pictures a category) -------
-- words that are plural (they take plural verbs in reading sentences): Polish by the list, English by its 's'
local PLURAL, EN_PLURAL, EN_SINGLE = {}, {}, {}
local function set(t, s) for w in s:gmatch('%S+') do t[w] = true end end
set(PLURAL, 'dżinsy szorty skarpetki rajstopy rękawiczki buty kalosze sandały kapcie trampki okulary ogrodniczki '
  .. 'klocki puzzle bańki sanki kręgle kulki karty sanie narty łyżwy płetwy szachy marakasy cymbałki skrzypce '
  .. 'nożyczki farby rzęsy wargi usta plecy grabie kombinerki płatki frytki lody rolki')
set(EN_PLURAL, 'jeans pyjamas scissors binoculars trousers shorts glasses sunglasses tights pliers')
set(EN_SINGLE, 'chess glass bus dress grass octopus walrus cactus hippopotamus rhinoceros asparagus compass mattress '
  .. 'goose tortoise lettuce horse house mouse juice cheese rose nurse purse vase sauce princess actress waitress hamster')
local function en_plural(en)
  local last = en:match('(%S+)$')
  return EN_PLURAL[last] or (last:sub(-1) == 's' and not last:find('ss$') and not EN_SINGLE[last] and not last:find('us$'))
end
-- words with two pictures (homonyms) or near ones: never one for the other in yes / no and find-it tasks
local SIMILAR = { ['samochód'] = 'samochodzik', ['samochodzik'] = 'samochód', sanki = 'sanie', sanie = 'sanki',
  ['wózek dziecięcy'] = 'wózek dla lalek', ['wózek dla lalek'] = 'wózek dziecięcy' }
local function alike(a, b, lang)
  return a[lang] == b[lang] or a.pl:match('^%S+') == b.pl:match('^%S+') or SIMILAR[a.pl] == b.pl
    or a[lang]:match('^%S+') == b[lang]:match('^%S+')
end
-- pictures that also look like another category (a teddy bear is a bear): never in odd-one-out tasks
local AMBIG = {}
set(AMBIG, 'miś dinozaur konik samochodzik hulajnoga rolki deskorolka sanki wózek gwizdek piłka frisbee rower '
  .. 'sanie balon latawiec tamburyn cymbałki bęben marakasy mikrofon skakanka łyżwy narty sól kostka szachy gra lupa '
  .. 'lornetka teleskop mikroskop parasol termometr latarka bateria miotła szufelka mop gąbka odkurzacz konewka')
local function ambig(w) return AMBIG[w.pl] or AMBIG[w.pl:match('^%S+')] end
-- pictures showing several things (a bunch, a pair, a pile): never counted (owner 2026-12-18: three marbles
-- pictures looked like nine marbles)
local MANY = {}
for w in ('wiśnia fasola makaron ryż popcorn puzzle gra lornetka płatki kulki klocki kręgle karty bańki'):gmatch('%S+') do MANY[w] = true end
-- a word's plural forms worked out when asked, not kept (500 words: the band's memory, owner 2026-12-18)
local WORD = { __index = function(w, k)
  local pl, first = w.pl, w.pl:match('^%S+')
  if k == 'plural' then return PLURAL[pl] or PLURAL[first]
  elseif k == 'plural_en' then return en_plural(w.en)
  elseif k == 'many' then return PLURAL[pl] or PLURAL[first] or MANY[pl] or MANY[first] or pl == 'winogrono' or pl == 'groszek' or nil end
end }
function M.lexicon(words, index)
  local list, cat, k, n, at = {}, 1, 0, 0, {}
  for line in words:gmatch('[^\n]+') do
    local pl, en = line:match('^(.-)|(.*)$')
    if pl then
      k = k + 1
      while k > (index.lex[cat] or 0) do k, cat = k - (index.lex[cat] or 0), cat + 1 end
      en = en:gsub('%s*%(.-%)', '')
      n = n + 1
      local w = setmetatable({ pl = pl:lower(), en = en:lower(), cat = cat, i = n }, WORD)
      at[n] = w
      list[#list + 1] = w
    end
  end
  local by = {}
  for _, w in ipairs(at) do by[w.pl] = w end
  list.by, list.at = by, at
  return list
end

-- ---- words: letters, syllables, rhymes (UTF-8 aware: the band has no utf8 library) -------------------
local CH = '[%z\1-\127\194-\244][\128-\191]*'
local function letters(s) local t = {} for c in s:gmatch(CH) do t[#t + 1] = c end return t end
M.letters = letters
local VOWEL = { a = 1, ['ą'] = 1, e = 1, ['ę'] = 1, i = 1, o = 1, ['ó'] = 1, u = 1, y = 1 }
--- Polish syllables: groups of vowels ("ia", "io" … one nucleus)
local SYL = { zoo = 2, teatr = 2, ['słoik'] = 2, koala = 3, muzeum = 3, akordeon = 4, naukowiec = 4 }
function M.syllables(s)
  if SYL[s] then return SYL[s] end
  local n, prev = 0, false
  for _, c in ipairs(letters(s)) do
    local v = VOWEL[c] ~= nil
    if v and not prev then n = n + 1 end
    prev = v
  end
  return n
end
local function single(w, lang) return not w[lang]:find('[ %-]') end
local function tail(s, n) local t = letters(s) return table.concat(t, '', math.max(1, #t - n + 1)) end
--- the part of a Polish word that rhymes: from the vowel of the last but one syllable (stress) to the end;
--- an i before a vowel only softens (it is no syllable)
local function rhyme(s)
  local t = letters(s)
  local starts, prev = {}, false
  for i, c in ipairs(t) do
    local v = VOWEL[c] ~= nil and not (c == 'i' and t[i + 1] and VOWEL[t[i + 1]])
    if v and not prev then starts[#starts + 1] = i end
    prev = v
  end
  local at = starts[math.max(1, #starts - 1)] or 1
  return table.concat(t, '', at)
end
M.rhyme = rhyme
-- English rhymes (spelling cannot tell): pairs of lexicon words
local EN_RHYMES = { 'spoon moon balloon', 'fork stork', 'jeans beans', 'tram pram', 'crane plane train', 'shirt skirt',
  'dress chess', 'vest nest', 'ear pear', 'nose hose rose', 'dice rice mice', 'chair hair bear pear', 'cat hat bat', 'fox box socks',
  'snail nail', 'cake snake rake lake', 'frog log dog', 'clock sock lock rock', 'bee tree key knee', 'star car jar', 'goat boat coat',
  'bed sled', 'fish dish', 'moon spoon', 'king ring swing wing', 'mouse house', 'whale snail', 'egg leg peg' }

-- ---- the games -----------------------------------------------------------------------------------------
-- each: function(r, lv, X) -> task; X = { L = locale strings, lang, lex, index }
local G = {}
local FOOD, ANIMALS = 7, 14

local function lexpic(w) return { 'lex', w.i } end
local function of_cat(X, cat, filter)
  local t = {}
  for _, w in ipairs(X.lex) do if w.cat == cat and (not filter or filter(w)) then t[#t + 1] = w end end
  return t
end
local function word(X, w) return w[X.lang] end
-- a word too wide for an answer button (X.fits: the screen's measure; none: all fit)
local function wide(X, w, lang) return X.fits and not X.fits(X.up(w[lang or X.lang])) end

function G.count(r, lv, X)
  local L = X.L
  local thing = lexpic(r.pick(of_cat(X, r.pick({ FOOD, ANIMALS, 3 }), function(w) return not w.many end)))
  if lv <= 2 then
    local n = r.int(1, lv == 1 and 5 or 10)
    local a, k = three(r, n, near(r, n, 1, lv == 1 and 5 or 10, 2))
    return { q = L.how_many, board = 'green', show = { kind = 'pics', pic = thing, n = n }, ans = texts(a), right = k }
  elseif lv == 3 then -- more / fewer: two numbers of things, which is bigger
    local x, y = r.int(1, 9), r.int(1, 9) -- (3 x 3 a group at most: room under a two-line question)
    while y == x do y = r.int(1, 9) end
    local a, k = three(r, math.max(x, y), function() return r.int(1, 10) end)
    return { q = L.bigger, board = 'green', show = { kind = 'pairs_n', pic = thing, a = x, b = y }, ans = texts(a), right = k }
  elseif lv == 4 then -- 11-20: counted (to 15), 10 + n or n + 10 (owner 2026-12-18: many questions)
    local form = r.int(1, 3)
    local n = r.int(11, form == 3 and 15 or 20)
    local a, k = three(r, n, near(r, n, 10, 20, 3))
    if form == 3 then return { q = L.how_many, board = 'green', show = { kind = 'pics', pic = thing, n = n }, ans = texts(a), right = k } end
    local t = form == 1 and '10 + ' .. (n - 10) .. ' = ?' or (n - 10) .. ' + 10 = ?'
    return { q = L.result, board = 'green', show = { kind = 'text', t = t }, ans = texts(a), right = k }
  elseif lv == 5 then
    local n, d = r.int(2, 98), r.pick({ -1, 1 })
    local a, k = three(r, n + d, near(r, n, 1, 99, 3))
    return { q = d > 0 and L.after or L.before, board = 'green', show = { kind = 'text', t = tostring(n) }, ans = texts(a), right = k }
  end
  local x, y = r.int(10, 99), r.int(10, 99)
  if r.int(1, 4) == 1 then y = x end
  local s = x < y and '<' or x > y and '>' or '='
  local a = { { t = '<' }, { t = '=' }, { t = '>' } }
  return { q = L.compare, board = 'green', show = { kind = 'text', t = x .. ' ? ' .. y }, ans = a,
    right = s == '<' and 1 or s == '=' and 2 or 3 }
end

function G.math(r, lv, X)
  local L = X.L
  if lv == 6 then -- times tables, division, a piece of a pizza, the balance scale (owner 2026-12-18)
    local kind = r.int(1, 4)
    if kind == 1 then
      local x, y = r.int(2, 9), r.int(2, 9)
      local a, k = three(r, x * y, function() return x * y + r.pick({ -x, x, -y, y, 1, -1 }) end)
      return { q = L.result, board = 'green', show = { kind = 'text', t = x .. ' × ' .. y .. ' = ?' }, ans = texts(a), right = k }
    elseif kind == 2 then
      local x, y = r.int(2, 9), r.int(2, 9)
      local a, k = three(r, y, near(r, y, 1, 10, 2))
      return { q = L.result, board = 'green', show = { kind = 'text', t = (x * y) .. ' : ' .. x .. ' = ?' }, ans = texts(a), right = k }
    elseif kind == 3 then
      local n = r.pick({ 2, 3, 4, 8 })
      local all = { '1/2', '1/3', '1/4', '1/8' } -- (board pl:fractions: one piece of the pizza left on the plate)
      local right = '1/' .. n
      local a, k = three(r, right, function() return r.pick(all) end)
      return { q = L.left_over, board = 'green', icon = 'fractions', show = { kind = 'pizza', n = n }, ans = texts(a), right = k }
    end
    local x, y = r.int(1, 9), r.int(1, 9)
    local a, k = three(r, x + y, near(r, x + y, 2, 18, 2))
    return { q = L.balance, board = 'green', icon = 'weight', show = { kind = 'scale', a = x, b = y }, ans = texts(a), right = k }
  end
  local cap = ({ 5, 10, 20, 100, 100 })[lv]
  local x, y, op = 0, 0, r.int(1, 2)
  if lv == 4 then x, y = r.int(1, 9) * 10, r.int(1, 9) elseif lv == 5 then x = r.int(10, 90) y = r.int(1, 2) == 1 and r.int(1, math.min(9, 100 - x)) or r.int(1, math.max(1, (100 - x) // 10)) * 10 end
  if lv <= 3 then x = r.int(1, cap - 1) y = r.int(1, cap - x) end
  if op == 2 and lv ~= 4 then x, y = x + y, y end
  local res = op == 1 and x + y or x - y
  if res < 0 then op, res = 1, x + y end
  local sign = op == 1 and ' + ' or ' - '
  if (lv == 2 or lv == 3) and r.int(1, lv) == 1 then -- the missing number
    local a, k = three(r, y, near(r, y, 0, 20, 3))
    return { q = L.missing, board = 'green', show = { kind = 'text', t = x .. sign .. '? = ' .. res }, ans = texts(a), right = k }
  end
  local a, k = three(r, res, near(r, res, 0, cap * 2, lv >= 4 and 10 or 2))
  if lv == 1 then
    local thing = lexpic(r.pick(of_cat(X, FOOD, function(w) return not w.many end)))
    return { q = op == 1 and L.together or L.left_over, board = 'green', show = { kind = 'sum', pic = thing, a = x, b = y, op = op, t = x .. sign .. y .. ' = ?' },
      ans = texts(a), right = k }
  end
  return { q = L.result, board = 'green', show = { kind = 'text', t = x .. sign .. y .. ' = ?' }, ans = texts(a), right = k }
end

-- money (owner 2026-12-18): a thing with its price in digits; which coins pay it. Coins 1, 2, 5 at levels
-- 1-2, then banknotes 10, 20, 50 too (no currency); at most four pieces
local MONEY = { { 5, 2, 1 }, { 5, 2, 1 }, { 10, 5, 2, 1 }, { 20, 10, 5, 2, 1 }, { 50, 20, 10, 5, 2, 1 }, { 50, 20, 10, 5, 2, 1 } }
local PRICES = { { 1, 5 }, { 3, 10 }, { 6, 20 }, { 11, 40 }, { 21, 70 }, { 31, 99 } }
local function money_sets(n, d, from, left, acc, out) -- every way to pay n with up to `left` pieces, largest first
  if n == 0 then out[#out + 1] = { table.unpack(acc) } return out end
  if left == 0 then return out end
  for i = from, #d do
    if d[i] <= n then acc[#acc + 1] = d[i] money_sets(n - d[i], d, i, left - 1, acc, out) acc[#acc] = nil end
  end
  return out
end
M.money_sets = money_sets
function G.coins(r, lv, X)
  local L = X.L
  local thing = lexpic(r.pick(of_cat(X, r.pick({ FOOD, 3 }))))
  local d, pr = MONEY[lv], PRICES[lv]
  local price, good
  repeat price = r.int(pr[1], pr[2]) good = money_sets(price, d, 1, 4, {}, {}) until #good > 0
  local right = r.pick(good)
  local key = function(s) return table.concat(s, ',') end
  local a, k = three(r, right, function()
    local bad = money_sets(math.max(1, price + r.pick({ -5, -2, -1, 1, 2, 5 })), d, 1, 4, {}, {})
    return #bad > 0 and r.pick(bad) or nil
  end, key)
  local ans = {}
  for i, s in ipairs(a) do ans[i] = { coins = s } end
  -- (owner 2026-12-18: can I buy it? the change; each one a task in five or six, not every other one)
  local kind = r.int(1, lv >= 3 and 6 or lv == 2 and 5 or 1)
  kind = kind == 5 and 2 or kind == 6 and 3 or 1
  if kind == 2 then -- can I buy it with what I have?
    local have, sets -- (owner 2026-12-18: the money shown, not its number)
    repeat have = math.max(1, price + r.pick({ -3, -2, -1, 0, 1, 2, 3 })) sets = money_sets(have, d, 1, 4, {}, {}) until #sets > 0
    return { q = L.afford, scene = 'market', show = { kind = 'price', pic = thing, price = price, have = r.pick(sets) },
      ans = { { t = L.yes }, { t = L.no } }, right = have >= price and 1 or 2 }
  elseif kind == 3 then -- the change from a banknote
    local note = price < 10 and 10 or price < 20 and 20 or price < 50 and 50 or 100
    local ch = note - price
    a, k = three(r, ch, near(r, ch, 0, 99, 3))
    return { q = L.change, scene = 'market', show = { kind = 'price', pic = thing, price = price, have = { note }, pay = true }, ans = texts(a), right = k }
  end
  return { q = L.which_coins, scene = 'market', show = { kind = 'price', pic = thing, price = price }, ans = ans, right = k }
end

local function hhmm(h, m) return string.format('%d:%02d', h, m) end
-- a dial says nothing of the morning or the afternoon: 5:00 is 17:00 too, so with the watch on 24 hours a time
-- read off it is written either way, at random (on 12 hours 1-12 only; owner 2026-12-18)
local function either(r, a, X)
  if X.h12 then return a end
  for i, t in ipairs(a) do
    local h, m = t:match('^(%d+):(%d+)$')
    if tonumber(h) < 12 and r.int(1, 2) == 2 then a[i] = hhmm(h + 12, tonumber(m)) end
  end
  return a
end
function G.clock(r, lv, X)
  local L = X.L
  local step = ({ 60, 30, 15, 5, 5, 15 })[lv]
  local h, m = r.int(1, 12), r.int(0, 60 // step - 1) * step
  if lv == 5 then -- the 24-hour time: the part of the day says which (owner 2026-12-18)
    local pm = r.int(1, 2) == 2
    h = pm and r.int(1, 9) or r.int(6, 11)
    local h24 = pm and h + 12 or h
    local part = h24 >= 18 and L.eve or pm and L.pm or h >= 10 and L.noon or L.am
    local a, k = three(r, hhmm(h24, m), function()
      return hhmm(r.pick({ h24, (h24 + 12) % 24, (h24 + 1) % 24 }), r.pick({ m, (m + 30) % 60 }))
    end)
    return { q = L.what_time, q2 = part, board = 'purple', show = { kind = 'clock', h = h, m = m }, ans = texts(a), right = k }
  end
  if lv == 6 then -- how long until: a clock and a time later
    local d = r.pick({ 15, 30, 45, 60, 90, 120 })
    local t = h * 60 + m + d
    local a, k = three(r, hhmm((t // 60 - 1) % 12 + 1, t % 60), function()
      local t2 = h * 60 + m + r.pick({ 15, 30, 45, 60, 90, 120 })
      return hhmm((t2 // 60 - 1) % 12 + 1, t2 % 60)
    end)
    return { q = L.later:format(d), board = 'purple', show = { kind = 'clock', h = h, m = m }, ans = texts(either(r, a, X)), right = k }
  end
  if lv <= 3 and r.int(1, 3) == 1 then -- an hour later or an hour ago (owner 2026-12-18: many questions)
    local d = r.pick({ 1, -1 })
    local h2 = (h - 1 + d) % 12 + 1
    local a, k = three(r, hhmm(h2, m), function() return hhmm(r.pick({ h, (h - 1 - d) % 12 + 1, (h + 1) % 12 + 1, h2 }), r.pick({ m, (m + 30) % 60 })) end)
    return { q = d > 0 and L.hour_later or L.hour_ago, board = 'purple', show = { kind = 'clock', h = h, m = m }, ans = texts(either(r, a, X)), right = k }
  end
  if lv >= 2 and r.int(1, 3) == 1 then -- set the hands
    return { q = L.set:format(either(r, { hhmm(h, m) }, X)[1]), board = 'purple', mode = 'clock', show = { kind = 'clock', h = 12, m = 0, step = step },
      goal = { h = h, m = m } }
  end
  local a, k = three(r, hhmm(h, m), function()
    return hhmm(r.pick({ h, h % 12 + 1, (h + 10) % 12 + 1, m // 5 == 0 and 12 or m // 5 }), r.pick({ m, (m + step) % 60, 0, 30 }))
  end)
  return { q = L.what_time, board = 'purple', show = { kind = 'clock', h = h, m = m }, ans = texts(either(r, a, X)), right = k }
end

-- the calendar (owner 2026-12-18): 1 parts of the day, 2 seasons (pictures: no reading), 3 days of the
-- week and the days off, 4 two days on or back and days to the weekend, 5 months, their seasons and days,
-- 6 all of it further
local MONTH_DAYS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local MONTH_SEASON = { 4, 4, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4 }
-- the subject of a task (a shape, a season) dealt from a shuffled 1..n: none again before all came (owner
-- 2026-12-19: the triangle twice in a row); a task tried again keeps its card (the retries skewed the deal)
local function deal(r, X, name, n)
  X.deck, X.dealt = X.deck or {}, X.dealt or {}
  if X.dealt[name] then return X.dealt[name] end
  local d = X.deck[name]
  if not d or #d == 0 then
    local last = d and d.last
    d = {} for i = 1, n do d[i] = i end r.shuffle(d)
    if d[#d] == last and n > 1 then d[1], d[#d] = d[#d], d[1] end -- (not the last card again across the shuffle)
    X.deck[name] = d
  end
  local v = table.remove(d)
  d.last, X.dealt[name] = v, v
  return v
end
-- a season (base 4) or a part of the day (base 0) as a question: the right one dealt from a shuffled four, so
-- each comes as often; three pictures of the four, spring and summer too (owner 2026-12-18: summer again and
-- again, and the only green picture was always right)
local function seasons(r, X, base)
  local q = deal(r, X, 'time' .. base, 4)
  local a, k = three(r, q, function() return r.int(1, 4) end)
  local ans = {}
  for i, v in ipairs(a) do ans[i] = { p = { 'time', base + v } } end
  return q, ans, k
end
function G.calendar(r, lv, X)
  local L = X.L
  if lv == 1 then -- the parts of the day: pictures
    local q, ans, k = seasons(r, X, 0)
    return { q = r.pick(L.daypart[q]), board = 'purple', show = { kind = 'none' }, ans = ans, right = k }
  end
  if lv == 2 then -- the seasons: pictures
    local q, ans, k = seasons(r, X, 4)
    return { q = r.pick(L.season[q]), board = 'purple', show = { kind = 'none' }, ans = ans, right = k }
  end
  local kind = r.int(1, 4)
  if lv == 3 and kind == 1 then -- a day off: Saturday or Sunday among working days
    local off = r.int(6, 7)
    local a, k = three(r, off, function() return r.int(1, 5) end)
    local t = {}
    for i, v in ipairs(a) do t[i] = L.days[v] end
    return { q = L.weekend, board = 'purple', show = { kind = 'none' }, ans = texts(t), right = k, words = true }
  end
  if lv == 4 and kind == 1 then -- days from the marked one to Saturday or Sunday
    local to = r.int(1, 2)
    local i = r.int(1, 4 + to)
    local n = 5 + to - i
    local a, k = three(r, n, near(r, n, 1, 7, 2))
    return { q = L.days_to[to], board = 'purple', show = { kind = 'week', i = i, t = L.days[i] }, ans = texts(a), right = k }
  end
  if lv >= 5 and kind == 1 then -- a month's season
    local m = r.int(1, 12)
    local a, k = three(r, MONTH_SEASON[m], function() return r.int(1, 4) end)
    local ans = {}
    for i, v in ipairs(a) do ans[i] = { p = { 'time', 4 + v } } end
    return { q = L.which_season, board = 'purple', show = { kind = 'week', i = m, t = L.months[m], months = true }, ans = ans, right = k }
  end
  if lv >= 5 and kind == 2 then -- days in a month
    local m = r.int(1, 12)
    local a, k = three(r, MONTH_DAYS[m], function() return r.pick({ 28, 30, 31 }) end)
    return { q = L.month_days, board = 'purple', show = { kind = 'week', i = m, t = L.months[m], months = true }, ans = texts(a), right = k }
  end
  if lv == 6 and kind == 3 then -- months to December
    local m = r.int(1, 11)
    local a, k = three(r, 12 - m, near(r, 12 - m, 1, 11, 2))
    return { q = L.to_december, board = 'purple', show = { kind = 'week', i = m, t = L.months[m], months = true }, ans = texts(a), right = k }
  end
  local list = (lv == 5 or lv == 6 and kind == 4) and X.L.months or X.L.days
  local n = #list
  local i = r.int(1, n)
  local d = lv == 3 and 1 or lv == 4 and r.pick({ 1, 2 }) or lv == 5 and r.pick({ 1, 2, 3 }) or r.pick({ 2, 3, 7 })
  local back = r.int(1, 3) == 1
  local j = (i - 1 + (back and -d or d)) % n + 1
  local a, k = three(r, list[j], function() return list[(j - 1 + r.pick({ -1, 1, 2 })) % n + 1] end)
  local mo = list == X.L.months and 2 or 1
  -- the board: the day named in the question (JAKI DZIEŃ / PO WTORKU?) when it fits the board's line;
  -- else, and n days on, the card's marked day is the one to count from
  local q, q2 = back and L.before_x or L.after_x, nil
  if d > 1 then q = (back and L.before_n or L.after_n)[mo]:format(d)
  else
    local named = (back and L.before_day or L.after_day):format(((back and L.forms_before or L.forms_after) or {})[mo] and
      (back and L.forms_before or L.forms_after)[mo][i] or list[i])
    if not X.fits or X.fits(X.up(named), 160) then q, q2 = named, L.which_day[mo] end
  end
  return { q = q, q2 = q2, board = 'purple', show = { kind = 'week', i = i, t = list[i], months = mo == 2 }, ans = texts(a), right = k,
    words = true }
end

function G.patterns(r, lv, X)
  local L = X.L
  if lv == 5 and r.int(1, 2) == 1 or lv == 6 and r.int(1, 3) > 1 then -- (owner plan: the 3 x 3 magic square)
    local toks = {}
    while #toks < 3 do
      local t = { 'shape', r.int(1, 6), r.int(1, 7) }
      local dup = false
      for _, o in ipairs(toks) do if o[2] == t[2] or o[3] == t[3] then dup = true end end
      if not dup then toks[#toks + 1] = t end
    end
    local rows, cols = r.shuffle({ 0, 1, 2 }), r.shuffle({ 0, 1, 2 })
    local grid = {}
    for y = 1, 3 do for x = 1, 3 do grid[(y - 1) * 3 + x] = toks[(rows[y] + cols[x]) % 3 + 1] end end
    local hole = r.int(1, 9)
    local k = r.int(1, 3)
    local ans = {}
    local others = {}
    for _, t in ipairs(toks) do if t ~= grid[hole] then others[#others + 1] = t end end
    for i = 1, 3 do ans[i] = i == k and grid[hole] or table.remove(others) end
    return { q = L.square, board = 'purple', show = { kind = 'square', grid = grid, hole = hole }, ans = pics(ans), right = k }
  end
  local rules = ({ { 'AB' }, { 'AB', 'AAB', 'ABB' }, { 'AAB', 'ABB', 'ABC' }, { 'ABC', 'AABB' }, { 'ABC', 'AABB', 'ABCC' }, { 'ABCD', 'AABB', 'ABAC' } })[lv]
  local rule = r.pick(rules)
  local toks = {}
  local function tok()
    local s, c = r.int(1, 6), r.int(1, 7)
    return { 'shape', s, c }
  end
  local key = function(p) return p[2] * 10 + p[3] end
  local same = lv <= 2 and function(p) return p[2] end or key -- (levels 1-2: the shapes differ, any colours; owner 2026-12-18)
  for ch in rule:gmatch('.') do
    if not toks[ch] then
      local t
      repeat t = tok() local dup = false for _, o in pairs(toks) do if same(o) == same(t) then dup = true end end until not dup
      toks[ch] = t
    end
  end
  local seq = {}
  local len = lv <= 2 and 5 or 6
  for i = 1, len do local ch = rule:sub((i - 1) % #rule + 1, (i - 1) % #rule + 1) seq[i] = toks[ch] end
  local nxt = toks[rule:sub(len % #rule + 1, len % #rule + 1)]
  local pool = {}
  for _, t in pairs(toks) do pool[#pool + 1] = t end
  local a, k = three(r, nxt, function() return #pool > 1 and r.pick(pool) or tok() end, same)
  if #a < 3 then a, k = three(r, nxt, tok, same) end
  return { q = L.next, board = 'purple', show = { kind = 'seq', list = seq }, ans = pics(a), right = k }
end

local CORNERS = { 0, 4, 3, 4 } -- circle, square, triangle, rectangle
-- lexicon pictures of a clear shape (owner 2026-12-18: many questions): round, square, triangular, rectangular
local SHAPE_THINGS = { 'piłka,pomarańcza,guzik,talerz,pączek,hula-hop,koło ratunkowe,piłka nożna,piłka do koszykówki,tamburyn',
  'kostka do gry,gniazdko,serwetka,karteczka', 'namiot,pizza,ekierka,góra',
  'telewizor,tablet,telefon,koperta,szuflada,zeszyt,kalkulator' }
local function things(X, s) local t = {} for w in SHAPE_THINGS[s]:gmatch('[^,]+') do t[#t + 1] = assert(X.lex.by[w], w) end return t end
function G.shapes(r, lv, X)
  local L = X.L
  -- one deal for both kinds: not CO JEST TRÓJKĄTNE? and then GDZIE JEST TRÓJKĄT? (owner 2026-12-19)
  local s1 = lv == 1 and deal(r, X, 'shape1', 6) or lv == 2 and deal(r, X, 'shape2', 4)
  if lv <= 2 and s1 <= 4 and r.int(1, 2) == 1 then -- what is round / square / triangular / rectangular
    local s = s1
    local w = r.pick(things(X, s))
    local a, k = three(r, w, function() local o = r.int(1, 4) if o ~= s and o + s ~= 6 then return r.pick(things(X, o)) end end, function(o) return o.i end)
    local p = {}
    for i, o in ipairs(a) do p[i] = lexpic(o) end
    return { q = L.shape_of[s], board = 'purple', show = { kind = 'none' }, ans = pics(p), right = k }
  end
  if lv == 1 then
    local s = s1
    local a, k = three(r, s, function() local v = r.int(1, 6) if not (s + v == 6 and s * v == 8) then return v end end) -- (a square is a rectangle)
    local c = r.int(1, 7)
    local p = {}
    for i, v in ipairs(a) do p[i] = { 'shape', v, c } end
    return { q = L.where_shape:format(L.shape[s]), board = 'purple', show = { kind = 'none' }, ans = pics(p), right = k }
  elseif lv == 2 then
    local s = s1
    local a, k = three(r, CORNERS[s], function() return r.int(0, 6) end)
    return { q = L.corners, board = 'purple', show = { kind = 'pics', pic = { 'shape', s, r.int(1, 7) }, n = 1 }, ans = texts(a), right = k }
  end
  -- finish the mosaic as in a mirror: the left half given, one cell of the right half to choose
  local cols = { 14, 3, 4, 13, 10, 1 } -- red, light blue, yellow, green, purple, orange (wool)
  local nc = lv <= 3 and 2 or lv <= 5 and 3 or 4
  local use = {}
  for i = 1, nc do use[i] = cols[i] end
  r.shuffle(use)
  local grid = {}
  for y = 1, 4 do for x = 1, 2 do local c = r.pick(use) grid[(y - 1) * 4 + x] = c grid[(y - 1) * 4 + 5 - x] = c end end
  local hy, hx = r.int(1, 4), r.int(3, 4)
  local hi = (hy - 1) * 4 + hx
  local right = grid[hi]
  local a, k = three(r, right, function() return r.pick(cols) end)
  local p = {}
  for i, v in ipairs(a) do p[i] = { 'wool', v } end
  return { q = L.mirror, board = 'purple', show = { kind = 'mosaic', grid = grid, hi = hi, upto = lv >= 5 }, ans = pics(p), right = k }
end

function G.letters(r, lv, X)
  local L, lang = X.L, X.lang
  local pool = {}
  for _, w in ipairs(X.lex) do if single(w, lang) and #letters(w[lang]) <= 9 then pool[#pool + 1] = w end end
  local w = r.pick(pool)
  local ls = letters(w[lang])
  local function up(s) return X.up(s) end
  if lv == 1 then -- a capital and its small letter, either way, one letter or a word's first two (owner 2026-12-19:
    -- not the same letter twice in the same font; the wrong ones often shaped alike: b d p, n m u)
    local two = r.int(1, 2) == 1
    local function low(o) local t = letters(o[lang]) if two then return #t >= 2 and t[1] .. t[2] or nil end return r.pick(t) end
    local c = low(w)
    local SAME = { c = 1, k = 1, o = 1, p = 1, s = 1, u = 1, v = 1, w = 1, x = 1, z = 1, ['ó'] = 1, ['ś'] = 1, ['ź'] = 1,
      ['ż'] = 1, ['ć'] = 1 } -- (a small letter only a smaller capital: no question alone)
    while not c or c:find('[^%a\128-\255]') or not two and SAME[c] do w = r.pick(pool) c = low(w) end
    local cl = letters(c)
    local function alike(ch) for set_ in ('bdpqg nmuh aoec iljtf sz vwy kx'):gmatch('%S+') do
      if set_:find(ch, 1, true) then local o = r.int(1, #set_) return set_:sub(o, o) end end end
    local a, k = three(r, c, function()
      if two then local o = low(r.pick(pool)) if r.int(1, 2) == 1 then o = cl[2] .. cl[1] end return o end
      return r.int(1, 2) == 1 and alike(c) or r.pick(letters(r.pick(pool)[lang]))
    end)
    local to_low = r.int(1, 2) == 1 -- the capital asked, the small one answered (else the other way)
    local ans = {}
    for i_, v in ipairs(a) do ans[i_] = to_low and { t = v, low = true } or { t = up(v) } end
    return { q = L.same[(two and 2 or 0) + (to_low and 1 or 2)], board = 'purple',
      show = { kind = 'text', t = to_low and up(c) or c }, ans = ans, right = k }
  elseif lv == 2 then -- the first letter of a picture (Polish: no cz, sz, rz, ch, dz words: one sound, two letters)
    if lang == 'pl' then
      while w.pl:find('^[cdrs][zh]') or w.pl:find('^d[żź]') or w.pl:find('^ch') do w = r.pick(pool) end
      ls = letters(w[lang])
    end
    local c = up(ls[1])
    local a, k = three(r, c, function() return up(letters(r.pick(pool)[lang])[1]) end)
    return { q = L.first, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true }, ans = texts(a), right = k }
  elseif lv == 3 then -- how many syllables (English: letters)
    local n = lang == 'pl' and M.syllables(w.pl) or #ls
    local a, k = three(r, n, near(r, n, 1, 9, 2))
    return { q = lang == 'pl' and L.syllables or L.count_letters, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true },
      ans = texts(a), right = k }
  elseif lv == 4 then -- which word rhymes
    local rh = {}
    local function rhymes(a_, b_)
      local x, y = a_[lang], b_[lang]
      if x == y or x:find(y, 1, true) or y:find(x, 1, true) then return false end
      if lang == 'pl' then return rhyme(x) == rhyme(y) end
      for _, set_ in ipairs(EN_RHYMES) do
        if (' ' .. set_ .. ' '):find(' ' .. x .. ' ', 1, true) and (' ' .. set_ .. ' '):find(' ' .. y .. ' ', 1, true) then return true end
      end
    end
    if lang ~= 'pl' then -- English: only the words of the rhyme sets
      local pool2 = {}
      for _, o in ipairs(pool) do for _, set_ in ipairs(EN_RHYMES) do if (' ' .. set_ .. ' '):find(' ' .. o.en .. ' ', 1, true) then pool2[#pool2 + 1] = o break end end end
      for _ = 1, 20 do if #pool2 == 0 then break end w = r.pick(pool2) local any = false for _, o in ipairs(pool) do if rhymes(w, o) then any = true break end end if any then break end end
    end
    for _, o in ipairs(pool) do
      if #letters(o[lang]) >= 3 and rhymes(w, o) then rh[#rh + 1] = o end
    end
    if #rh > 0 then
      local right = r.pick(rh)
      local a, k = three(r, right, function()
        local o = r.pick(pool)
        if o[lang] == w[lang] or rhymes(w, o) or tail(o[lang], 2) == tail(w[lang], 2) then return nil end
        return o
      end, function(o) return o[lang] end)
      local ans = {}
      for i, o in ipairs(a) do ans[i] = { t = up(o[lang]) } end
      return { q = L.rhyme:format(up(w[lang])), board = 'purple', show = { kind = 'none' }, ans = ans, right = k, words = true }
    end
  end
  if lv <= 5 then -- the missing letter
    local at = r.int(1, #ls)
    local c = up(ls[at])
    local shown = {}
    for i, l in ipairs(ls) do shown[i] = i == at and '_' or up(l) end
    local a, k = three(r, c, function() return up(r.pick(letters(r.pick(pool)[lang]))) end)
    return { q = L.missing_letter, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, t = table.concat(shown) },
      ans = texts(a), right = k }
  end
  -- spelling: the right one of three (a letter swapped or dropped)
  local function wrong()
    local t = { table.unpack(ls) }
    if #t > 3 and r.int(1, 2) == 1 then local i = r.int(1, #t - 1) t[i], t[i + 1] = t[i + 1], t[i]
    else table.remove(t, r.int(2, #t)) end
    return up(table.concat(t))
  end
  local a, k = three(r, up(w[lang]), wrong)
  return { q = L.spelling, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true }, ans = texts(a), right = k, words = true }
end

function G.reading(r, lv, X)
  local L, lang = X.L, X.lang
  local pool = {}
  for _, w in ipairs(X.lex) do if #letters(w[lang]) <= (lv <= 2 and 7 or 12) and not wide(X, w) then pool[#pool + 1] = w end end
  local w = r.pick(pool)
  local idk = function(o) return o.i end
  if lv == 3 then -- two words: two pictures, "A I B" (owner plan)
    local short = {}
    for _, o in ipairs(pool) do if #letters(o[lang]) <= 5 and not o[lang]:find(' ') and not ambig(o) then short[#short + 1] = o end end
    local w1, w2
    repeat w1, w2 = r.pick(short), r.pick(short) until w1 ~= w2 and not alike(w1, w2, lang)
    local function two(a_, b_) return { t = X.up(a_[lang]) .. L.and_ .. X.up(b_[lang]) } end
    local o1, o2
    repeat o1 = r.pick(short) until o1 ~= w1 and o1 ~= w2 and not alike(o1, w2, lang) and not alike(o1, w1, lang)
    repeat o2 = r.pick(short) until o2 ~= w1 and o2 ~= w2 and not alike(o2, w1, lang) and not alike(o2, w2, lang)
    local ans = { two(w1, w2), two(w1, o1), two(o2, w2) }
    local k = r.int(1, 3)
    ans[1], ans[k] = ans[k], ans[1]
    return { q = L.two_words, board = 'purple', show = { kind = 'row', list = { lexpic(w1), lexpic(w2) } }, ans = ans, right = k, words = true }
  end
  if lv == 5 and r.int(1, 2) == 1 then -- a sentence with a gap: which word fits (authored, the locale)
    local c = r.pick(L.cloze) -- { sentence with ___, right, wrong, wrong }
    local a = { c[2], c[3], c[4] }
    local k = r.int(1, 3)
    a[1], a[k] = a[k], a[1]
    local words_ = {}
    for wd in c[1]:gmatch('%S+') do words_[#words_ + 1] = wd end
    local half = #words_ // 2
    local l1, l2 = table.concat(words_, ' ', 1, half), table.concat(words_, ' ', half + 1)
    return { q = L.fits, board = 'purple', show = { kind = 'lines', list = { l1, l2 }, y = 206 }, ans = texts(a), right = k, words = true }
  end
  if lv == 1 then -- picture -> word
    local a, k = three(r, w, function() return r.pick(pool) end, function(o) return o[lang] end)
    local ans = {}
    for i, o in ipairs(a) do ans[i] = { t = X.up(o[lang]) } end
    return { q = L.what_is, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true }, ans = ans, right = k, words = true }
  elseif lv == 2 then -- word -> picture
    local a, k = three(r, w, function() local o = r.pick(pool) if not alike(o, w, lang) then return o end end, idk)
    local p = {}
    for i, o in ipairs(a) do p[i] = lexpic(o) end
    return { q = L.find_it, board = 'purple', show = { kind = 'text', t = X.up(w[lang]) }, ans = pics(p), right = k }
  elseif lv == 4 then -- a sentence -> its picture
    local tpl = w.pl == 'sok' and L.drink or L.sentence[w.cat] or L.sentence[0]
    local pl_ = lang == 'pl' and w.plural or lang ~= 'pl' and w.plural_en
    local s = (pl_ and tpl[2] or tpl[1]):format(X.up(w[lang]))
    local a, k = three(r, w, function() local o = r.pick(pool) if o.cat ~= w.cat then return o end end, idk)
    local p = {}
    for i, o in ipairs(a) do p[i] = lexpic(o) end
    return { q = L.about, board = 'purple', show = { kind = 'bubble', t = s }, ans = pics(p), right = k }
  elseif lv == 5 then -- is it ...? yes / no
    local yes = r.int(1, 2) == 1
    local o = w
    if not yes then repeat o = r.pick(pool) until not alike(o, w, lang) end
    return { q = L.is_it:format(X.up(o[lang])), board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true },
      ans = { { t = L.yes }, { t = L.no } }, right = yes and 1 or 2 }
  end
  -- the odd word out: two of a category, one of another
  while ambig(w) do w = r.pick(pool) end
  local cat = w.cat
  local same = of_cat(X, cat, function(o) return not wide(X, o) and not ambig(o) end)
  local o1 = r.pick(same)
  local odd
  repeat odd = r.pick(X.lex) until odd.cat ~= cat and not wide(X, odd) and not ambig(odd)
  local list = r.shuffle({ w, o1 ~= w and o1 or same[1] ~= w and same[1] or same[2], odd })
  local ans, k = {}, 1
  for i, o in ipairs(list) do ans[i] = { t = X.up(o[lang]) } if o == odd then k = i end end
  return { q = L.odd_word, board = 'purple', show = { kind = 'none' }, ans = ans, right = k, words = true }
end

-- the wool colours with names (index in the wool strip; locale colour names in the same order)
-- lexicon pictures of one clear colour, by wool index (owner 2026-12-18: many questions)
local COLOUR_THINGS = { [14] = 'kanapa,fotel,kubek,pomidor,papryka,truskawka,wóz strażacki', [4] = 'banan,cytryna,kukurydza,taksówka,autobus',
  [13] = 'ogórek,sałata,brokuł,groszek,krokodyl,konewka', [11] = 'borówka,wieloryb,dżinsy,koc,szufelka,hulajnoga',
  [1] = 'pomarańcza,mandarynka,tygrys', [10] = 'śliwka,winogrono,bluza,spódnica,grzebień', [6] = 'sukienka,torebka,gumka,flaming,rolki',
  [12] = 'miś,szafa,niedźwiedź,czekolada,kasztan,portfel', [0] = 'bałwan,poduszka,łabędź,gęś', [8] = 'słoń,mysz,nosorożec,koala,kosz na śmieci' }
local function coloured(X, c) local t = {} for w in (COLOUR_THINGS[c] or ''):gmatch('[^,]+') do t[#t + 1] = assert(X.lex.by[w], w) end return t end
function G.colors(r, lv, X)
  local L = X.L
  local COL = L.colour_wool -- { {wool index, name}, ... }
  if lv >= 2 and lv <= 4 and r.int(1, 2) == 1 then -- a thing's colour: which thing is <colour> (2), what colour (3, 4)
    local cols = {}
    for _, c in ipairs(COL) do if COLOUR_THINGS[c[1]] then cols[#cols + 1] = c end end
    local c = r.pick(cols)
    local w = r.pick(coloured(X, c[1]))
    if lv == 2 then
      local a, k = three(r, w, function() local o = r.pick(cols) if o ~= c then return r.pick(coloured(X, o[1])) end end, function(o) return o.i end)
      local p = {}
      for i, o in ipairs(a) do p[i] = lexpic(o) end
      return { q = L.what_is_colour[c[1]], board = 'purple', show = { kind = 'none' }, ans = pics(p), right = k }
    end
    local a, k = three(r, c, function() return r.pick(cols) end, function(v) return v[1] end)
    local ans = {}
    for i, v in ipairs(a) do ans[i] = { t = v[2] } end
    return { q = L.what_colour, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true }, ans = ans, right = k, words = true }
  end
  if lv == 1 or lv == 6 then -- the odd colour out: tap it
    local base = r.pick(COL)
    local other
    repeat other = r.pick(COL) until other ~= base
    if lv == 6 then -- near hues
      local near_ = { [14] = 6, [6] = 2, [11] = 3, [3] = 9, [13] = 5, [5] = 13, [4] = 1, [1] = 4, [15] = 7, [7] = 8 }
      if near_[base[1]] then other = { near_[base[1]] } end
    end
    local list, k = {}, r.int(1, 4)
    for i = 1, 4 do list[i] = i == k and other[1] or base[1] end
    return { q = L.odd_one, board = 'purple', mode = 'odd', show = { kind = 'wools', list = list, t = L.touch_block }, right = k }
  elseif lv == 2 then -- where is <colour>
    local c = r.pick(COL)
    local a, k = three(r, c, function() return r.pick(COL) end, function(v) return v[1] end)
    local p = {}
    for i, v in ipairs(a) do p[i] = { 'wool', v[1] } end
    return { q = L.where_colour:format(c[2]), board = 'purple', show = { kind = 'none' }, ans = pics(p), right = k }
  elseif lv == 3 then -- what colour is it
    local c = r.pick(COL)
    local a, k = three(r, c, function() return r.pick(COL) end, function(v) return v[1] end)
    local ans = {}
    for i, v in ipairs(a) do ans[i] = { t = v[2] } end
    return { q = L.what_colour, board = 'purple', show = { kind = 'pics', pic = { 'wool', c[1] }, n = 1, big = true }, ans = ans, right = k, words = true }
  elseif lv == 4 then -- mixing two paints
    local mix = r.pick(L.mixes) -- { a, b, result } wool indexes
    local a, k = three(r, mix[3], function() return r.pick(COL)[1] end)
    local p = {}
    for i, v in ipairs(a) do p[i] = { 'wool', v } end
    return { q = L.mix, board = 'purple', show = { kind = 'plus', a = { 'wool', mix[1] }, b = { 'wool', mix[2] } }, ans = pics(p), right = k }
  end
  -- count the blocks of one colour among six
  local c = r.pick(COL)
  local list, n = {}, 0
  for i = 1, 6 do
    local same = r.int(1, 3) == 1
    local o = same and c or r.pick(COL)
    if o[1] == c[1] then n = n + 1 end
    list[i] = { 'wool', o[1] }
  end
  local a, k = three(r, n, near(r, n, 0, 6, 2))
  return { q = L.how_many_colour:format(c[2]), board = 'purple', show = { kind = 'row', list = list }, ans = texts(a), right = k }
end

function G.memory(r, lv, X)
  local L = X.L
  if lv == 4 then -- what is missing: four pictures, then three of them
    local cat = r.pick({ FOOD, ANIMALS, 3, 4 })
    local list = {}
    local seen = {}
    local src = of_cat(X, cat)
    while #list < 4 do local w = r.pick(src) if not seen[w.i] then seen[w.i] = true list[#list + 1] = lexpic(w) end end
    local gone = r.int(1, 4) -- (levels 4: what is missing)
    local others = {}
    for i, p in ipairs(list) do if i ~= gone then others[#others + 1] = p end end
    local a, k = three(r, list[gone], function() return lexpic(r.pick(src)) end, function(p) return p[2] end)
    return { q = L.remember, q_after = L.missing_pic, board = 'purple', mode = 'missing',
      show = { kind = 'row', list = list, after = others, wait = 45 }, ans = pics(a), right = k }
  end
  if lv == 5 or lv == 6 and r.int(1, 2) == 1 then -- remember the order (owner plan): then which was first, second...
    local n = lv == 5 and 3 or 4
    local src = of_cat(X, r.pick({ FOOD, ANIMALS, 3, 4 }))
    local list, seen = {}, {}
    while #list < n do local w = r.pick(src) if not seen[w.i] then seen[w.i] = true list[#list + 1] = lexpic(w) end end
    local at = r.int(1, n)
    local k = r.int(1, 3)
    local others = {}
    for i, p in ipairs(list) do if i ~= at then others[#others + 1] = p end end
    r.shuffle(others)
    local ans = {}
    for i = 1, 3 do ans[i] = i == k and list[at] or table.remove(others) end
    return { q = L.remember, q_after = L.order_q[at], board = 'purple', mode = 'missing',
      show = { kind = 'row', list = list, after = {}, wait = 45 }, ans = pics(ans), right = k }
  end
  local pairs_ = ({ 2, 3, 6, 0, 0, 6 })[lv]
  local cat = r.pick({ FOOD, ANIMALS, 3, 4, 11 })
  local src = of_cat(X, cat)
  local cards, seen = {}, {}
  while #cards < 2 * pairs_ do
    local w = r.pick(src)
    if not seen[w.i] then seen[w.i] = true cards[#cards + 1] = lexpic(w) cards[#cards + 1] = lexpic(w) end
  end
  r.shuffle(cards)
  return { q = L.pairs, board = 'purple', mode = 'pairs', show = { kind = 'cards', list = cards } }
end

-- the path to the flag on a 4 x 4 meadow: arrows move the hero; stones and water stop him
-- a worker and the thing of the work (lexicon words): the analogies of logic level 6 (owner plan)
local WORK = { { 'strażak', 'wóz strażacki' }, { 'kucharz', 'patelnia' }, { 'malarz', 'pędzel' }, { 'rolnik', 'traktor' },
  { 'listonosz', 'koperta' }, { 'marynarz', 'statek' }, { 'muzyk', 'gitara' }, { 'fryzjer', 'grzebień' },
  { 'dentysta', 'szczoteczka' }, { 'astronauta', 'rakieta' }, { 'piekarz', 'bułka' }, { 'ogrodnik', 'konewka' },
  { 'policjant', 'radiowóz' }, { 'budowlaniec', 'kielnia' }, { 'naukowiec', 'mikroskop' }, { 'nauczycielka', 'tablica' },
  { 'mechanik', 'klucz płaski' }, { 'lekarz', 'termometr' }, { 'kierowca', 'autobus' } }
function G.logic(r, lv, X)
  local L = X.L
  if lv == 2 and r.int(1, 2) == 1 or lv == 5 and r.int(1, 2) == 1 then -- what goes with them: three of a kind shown
    local c1 = r.pick({ FOOD, ANIMALS, 3, 4, 11, 2 })
    local same = of_cat(X, c1, function(o) return not ambig(o) end)
    local list, seen = {}, {}
    while #list < 4 do local w = r.pick(same) if not seen[w.i] then seen[w.i] = true list[#list + 1] = w end end
    local function other() local o = r.pick(X.lex) if o.cat ~= c1 and not ambig(o) then return o end end
    local a, k = three(r, list[4], other, function(o) return o.i end)
    local shown, p = {}, {}
    for i = 1, 3 do shown[i] = lexpic(list[i]) end
    for i, o in ipairs(a) do p[i] = lexpic(o) end
    return { q = L.goes_with, scene = 'meadow', show = { kind = 'row', list = shown }, ans = pics(p), right = k }
  end
  if lv == 6 and r.int(1, 2) == 1 then -- an analogy: the first worker and his thing; the second worker's?
    local w1, w2
    repeat w1, w2 = r.pick(WORK), r.pick(WORK) until w1 ~= w2
    local by = X.lex.by
    local a, k = three(r, w2, function() return r.pick(WORK) end, function(o) return o[2] end)
    local p = {}
    for i, o in ipairs(a) do p[i] = lexpic(by[o[2]]) end
    return { q = L.analogy, scene = 'meadow', show = { kind = 'analogy', list = { lexpic(by[w1[1]]), lexpic(by[w1[2]]), lexpic(by[w2[1]]) } },
      ans = pics(p), right = k }
  end
  if lv == 4 or lv == 5 then -- odd one out by kind
    local c1 = r.pick({ FOOD, ANIMALS, 3, 4, 11, 2 })
    local c2
    repeat c2 = r.pick({ FOOD, ANIMALS, 3, 4, 11, 2 }) until c2 ~= c1
    local same = of_cat(X, c1, function(o) return not ambig(o) end)
    local list, seen = {}, {}
    while #list < 3 do local w = r.pick(same) if not seen[w.i] then seen[w.i] = true list[#list + 1] = lexpic(w) end end
    local k = r.int(1, 4)
    table.insert(list, k, lexpic(r.pick(of_cat(X, c2, function(o) return not ambig(o) end))))
    return { q = L.odd_out, scene = 'meadow', mode = 'odd', show = { kind = 'row', list = list }, right = k }
  end
  local grid = {}
  for i = 1, 16 do grid[i] = 'grass' end
  local blocks = ({ 0, 2, 4, 0, 0, 5 })[lv]
  -- a start and a flag far enough apart, and a free way between them (checked by search)
  local start, goal
  local way -- a shortest way as arrows (1 left, 2 up, 3 down, 4 right): the hint after a miss
  local function free_way()
    local seen, q, from = { [start] = 0 }, { start }, {}
    while #q > 0 do
      local c = table.remove(q, 1)
      if c == goal then
        way = {}
        while c ~= start do table.insert(way, 1, from[c][2]) c = from[c][1] end
        return seen[goal]
      end
      local x, y = (c - 1) % 4, (c - 1) // 4
      for _, d in ipairs({ { 1, 0, 4 }, { -1, 0, 1 }, { 0, 1, 3 }, { 0, -1, 2 } }) do
        local nx, ny = x + d[1], y + d[2]
        local n = ny * 4 + nx + 1
        if nx >= 0 and nx < 4 and ny >= 0 and ny < 4 and not seen[n] and grid[n] == 'grass' then
          seen[n], from[n] = seen[c] + 1, { c, d[3] }
          q[#q + 1] = n
        end
      end
    end
  end
  local best
  repeat
    for i = 1, 16 do grid[i] = 'grass' end
    start, goal = r.int(13, 16), r.int(1, 4)
    if lv == 1 then start, goal = r.int(9, 16), r.int(1, 8) end -- (no stones: start low, flag high, owner 2026-12-18)
    for _ = 1, blocks do
      local b = r.int(1, 16)
      if b ~= start and b ~= goal then grid[b] = (lv == 6 and r.int(1, 2) == 1) and 'water' or 'stone' end
    end
    best = free_way()
  until best and best >= 2
  -- (owner 2026-12-18) the whole way is laid out first, then played: only the shortest one wins
  return { q = L.to_flag, scene = 'meadow', mode = 'path', show = { kind = 'grid', grid = grid, start = start, goal = goal, best = best, way = way } }
end

-- relations over the lexicon (Polish keys, comma-separated; owner 2026-12-18: hundreds of questions)
local REL = {
  water = { yes = 'wieloryb,rekin,ośmiornica,krab,meduza,rozgwiazda,foka,konik morski', no = 'słoń,żyrafa,lew,tygrys,zebra,małpa,jeż,wiewiórka,mysz,kangur,koala,niedźwiedź,jeleń' },
  fly = { yes = 'sowa,orzeł,łabędź,kaczka,gęś,bocian,motyl,biedronka,flaming', no = 'słoń,żyrafa,lew,krokodyl,jeż,ślimak,mysz,chomik,hipopotam,nosorożec,kangur' },
  sky = { yes = 'słońce,księżyc,gwiazda,chmura,tęcza,kometa,błyskawica', no = 'rzeka,jezioro,góra,wyspa,łąka,jaskinia,mrowisko,pień' },
  cold = { yes = 'śnieg,bałwan,sopel,płatek śniegu,lody,igloo', no = 'słońce,wulkan,plaża,kuchenka,piekarnik,czajnik,toster' },
  hot = { yes = 'słońce,wulkan,kuchenka,piekarnik,czajnik,toster', no = 'śnieg,bałwan,sopel,lody,igloo,płatek śniegu' },
  big = { yes = 'słoń,żyrafa,wieloryb,hipopotam,nosorożec,niedźwiedź', no = 'mrówka,biedronka,mysz,chomik,ślimak,motyl' },
  small = { yes = 'mrówka,biedronka,mysz,chomik,ślimak,motyl', no = 'słoń,żyrafa,wieloryb,hipopotam,nosorożec,niedźwiedź' },
  tree = { yes = 'gruszka,śliwka,wiśnia,brzoskwinia,pomarańcza,cytryna,mandarynka,żołądź,kasztan,szyszka', no = 'ogórek,cebula,czosnek,kalafior,sałata,kapusta,rzodkiewka,brokuł,pomidor,kukurydza' },
  sweet = { yes = 'czekolada,cukierek,lizak,lody,babeczka,pączek,truskawka,banan,malina', no = 'cebula,czosnek,ser,kiełbaska,ogórek,frytki' },
  eat = { yes = 'banan,gruszka,ser,kanapka,pizza,naleśnik,jogurt,bułka,pomidor,ryż', no = 'krzesło,ołówek,młotek,lalka,mydło,klej,buty,poduszka' },
  wear = { yes = 'koszulka,sweter,kurtka,sukienka,spódnica,dżinsy,czapka,szalik,buty,kalosze,piżama', no = 'krzesło,talerz,młotek,piłka,gitara,lodówka,rower,żarówka' },
  music = { yes = 'bęben,gitara,skrzypce,pianino,trąbka,flet,harfa,saksofon,akordeon,tamburyn,marakasy', no = 'młotek,piła,miotła,lupa,grabie,łyżka,parasol' },
  wheels = { yes = 'samochód,autobus,rower,traktor,tramwaj,pociąg,hulajnoga,karetka,taksówka,ciężarówka,motocykl', no = 'statek,żaglówka,kajak,balon na ogrzane powietrze,łódź podwodna,sanie,sterowiec' },
  kitchen = { yes = 'patelnia,czajnik,talerz,łyżka,widelec,chochla,toster,mikser,kuchenka,piekarnik', no = 'grabie,piła,narty,rower,latawiec,łyżwy,namiot' },
  wash = { yes = 'mydło,ręcznik,szczoteczka,pasta do zębów,grzebień,wanna,prysznic,umywalka,gąbka', no = 'patelnia,młotek,kredka,latawiec,telewizor,traktor' },
  school = { yes = 'ołówek,kredka,długopis,gumka,temperówka,linijka,nożyczki,klej,zeszyt,piórnik,flamaster', no = 'patelnia,poduszka,kalosze,banan,rower,czajnik,wanna' },
  tools = { yes = 'młotek,gwóźdź,śrubokręt,śruba,klucz płaski,piła,wiertarka,kombinerki,miarka,poziomica', no = 'lalka,sukienka,banan,gitara,poduszka,kredka,lizak' },
  garden = { yes = 'grabie,konewka,wąż ogrodowy,kosiarka,taczka', no = 'telewizor,piżama,łyżwy,mikroskop,toster,pianino' },
  air = { yes = 'samolot,helikopter,rakieta,balon na ogrzane powietrze,sterowiec', no = 'samochód,autobus,statek,pociąg,rower,traktor,tramwaj' },
  boat = { yes = 'statek,żaglówka,kajak,łódź podwodna,prom', no = 'samochód,autobus,rower,samolot,traktor,tramwaj,pociąg' },
  heal = { yes = 'lekarz,pielęgniarka,dentysta,weterynarz', no = 'malarz,muzyk,listonosz,astronauta,fryzjer,piekarz,kucharz' },
  siren = { yes = 'wóz strażacki,karetka,radiowóz', no = 'autobus,traktor,taksówka,rower,śmieciarka,koparka' },
  light = { yes = 'słońce,żarówka,latarka,latarnia morska,gwiazda,błyskawica', no = 'poduszka,kubek,krzesło,ręcznik,koc,piłka,buty' },
  round = { yes = 'piłka,słońce,pomarańcza,globus,piłka plażowa,guzik', no = 'ołówek,linijka,banan,młotek,szafa,krawat,ławka' },
  power = { yes = 'telewizor,komputer,lodówka,pralka,odkurzacz,toster,mikser,wentylator,radio,telefon', no = 'miotła,szufelka,krzesło,koc,piłka,skakanka,rower,grabie' },
  winter = { yes = 'sanki,narty,łyżwy,szalik,rękawiczki,bałwan,snowboard,czapka', no = 'strój kąpielowy,okulary przeciwsłoneczne,deska surfingowa,sandały,piłka plażowa,płetwy' },
  beach = { yes = 'strój kąpielowy,okulary przeciwsłoneczne,piłka plażowa,deska surfingowa,sandały,płetwy,zamek z piasku,koło ratunkowe', no = 'sanki,narty,łyżwy,szalik,rękawiczki,bałwan' },
  wet = { yes = 'rzeka,jezioro,morze,wodospad,kałuża,fala,basen', no = 'góra,łąka,jaskinia,wulkan,park' },
  sport = { yes = 'piłka nożna,rakieta tenisowa,łyżwy,narty,kij hokejowy,hantel,deska surfingowa,kij golfowy,piłka do koszykówki', no = 'patelnia,poduszka,kredka,szczoteczka,telewizor,krawat,czajnik' },
  toys = { yes = 'piłka,lalka,miś,klocki,puzzle,bączek,jojo,latawiec,skakanka,robot,samochodzik', no = 'młotek,patelnia,odkurzacz,szczoteczka,widelec,śrubokręt' },
  sleep = { yes = 'poduszka,koc,piżama,kołyska', no = 'młotek,rower,piłka,widelec,grabie,trąbka' },
  night = { yes = 'księżyc,gwiazda,kometa,sowa', no = 'słońce,tęcza,motyl,biedronka' },
  face = { yes = 'oko,nos,usta,brew,rzęsy,czoło,policzek,broda,wargi', no = 'kolano,stopa,pięta,łokieć,brzuch,plecy,pępek,nadgarstek' },
  rain = { yes = 'parasol,kalosze,płaszcz przeciwdeszczowy', no = 'okulary przeciwsłoneczne,strój kąpielowy,sandały,szorty,piłka plażowa' },
  fruit = { yes = 'banan,gruszka,śliwka,wiśnia,truskawka,malina,borówka,winogrono,pomarańcza,cytryna,ananas,kiwi', no = 'ogórek,cebula,czosnek,brokuł,kapusta,kalafior,sałata,rzodkiewka,groszek' },
  veg = { yes = 'ogórek,cebula,czosnek,brokuł,kapusta,kalafior,sałata,rzodkiewka,groszek,papryka,kukurydza', no = 'banan,gruszka,śliwka,wiśnia,truskawka,malina,winogrono,ananas,kiwi' },
  write = { yes = 'ołówek,kredka,długopis,flamaster,kreda,pędzel', no = 'widelec,grzebień,łyżka,młotek,szczoteczka,klucz płaski' },
  park = { yes = 'huśtawka,zjeżdżalnia,piaskownica,ławka w parku,fontanna', no = 'wanna,lodówka,pralka,kanapa,zmywarka' },
  soft = { yes = 'poduszka,koc,miś,ręcznik,sweter,szalik,kapcie', no = 'młotek,gwóźdź,krzesło,patelnia,klucz płaski,kostka do gry' },
  forest = { yes = 'jeż,wiewiórka,sowa,jeleń,niedźwiedź,mrówka', no = 'wieloryb,rekin,pingwin,kangur,flaming,krab' },
  bird = { yes = 'sowa,orzeł,łabędź,kaczka,gęś,indyk,paw,flaming,bocian,pingwin', no = 'motyl,biedronka,mysz,jeż,foka,krokodyl,mrówka' },
  insect = { yes = 'motyl,biedronka,mrówka', no = 'ślimak,mysz,jeż,krab,ośmiornica,kaczka' },
  clean = { yes = 'miotła,szufelka,odkurzacz,mop,gąbka,zmywarka,pralka', no = 'lalka,gitara,latawiec,ser,kredka,piłka' },
  build = { yes = 'koparka,dźwig,betoniarka,spychacz,kielnia,taczka', no = 'wanna,lalka,flaming,kanapa,lizak,skrzypce' },
  hand = { yes = 'palec,kciuk,paznokieć,nadgarstek,łokieć', no = 'nos,ucho,kolano,pięta,stopa,oko' },
  cook = { yes = 'kucharz,piekarz,rolnik', no = 'dentysta,astronauta,listonosz,fryzjer,policjant,malarz' },
  africa = { yes = 'słoń,żyrafa,lew,zebra,hipopotam,nosorożec,małpa,krokodyl', no = 'pingwin,foka,niedźwiedź,jeż,wiewiórka,kangur,koala,jeleń' },
  ice = { yes = 'pingwin,foka', no = 'lew,zebra,żyrafa,małpa,krokodyl,kangur,flaming' },
  egg = { yes = 'kaczka,gęś,sowa,orzeł,bocian,pingwin,krokodyl,indyk,paw', no = 'słoń,małpa,mysz,kangur,foka,niedźwiedź,żyrafa,koala' },
  hibernate = { yes = 'niedźwiedź,jeż', no = 'wiewiórka,foka,pingwin,sowa,jeleń,lew,zebra' },
  rescue = { yes = 'strażak,policjant,lekarz,pielęgniarka', no = 'malarz,muzyk,fryzjer,piekarz,listonosz,sprzedawca' },
  sharp = { yes = 'nożyczki,piła,gwóźdź,pinezka,widelec', no = 'poduszka,piłka,koc,miś,ręcznik,balon' },
  danger = { yes = 'gniazdko,kuchenka,piekarnik,piła,wulkan,błyskawica', no = 'miś,poduszka,banan,kubek,koc' },
  shell = { yes = 'ślimak,krab', no = 'mysz,jeż,lew,kaczka,motyl,foka' },
  stripes = { yes = 'zebra,tygrys', no = 'lew,słoń,hipopotam,żyrafa,małpa,foka' },
}
local function rel_words2(X, s)
  local t = {}
  for w in s:gmatch('[^,]+') do t[#t + 1] = assert(X.lex.by[w], w) end
  return t
end
-- the relations a level asks about: the plainest first, all of them from level 5
local REL_LV = { 'water fly sky cold hot big small toys sleep night face rain', 'tree sweet eat wear music wheels fruit veg write park soft', 'kitchen wash school tools garden wet forest bird insect clean build hand cook',
  'air boat heal siren light round power winter beach sport africa ice egg hibernate rescue sharp danger shell stripes' }
function G.nature(r, lv, X)
  local L = X.L
  local keys = {}
  for l = 1, math.min(lv, 4) do -- (a level's own relations and, less often, the earlier ones)
    for k in REL_LV[l]:gmatch('%S+') do keys[#keys + 1] = k if l == lv or lv >= 5 then keys[#keys + 1] = k end end
  end
  if lv == 3 and r.int(1, 2) == 1 or lv == 6 and r.int(1, 2) == 1 then -- seasons and weather
    local q, ans, k = seasons(r, X, 4)
    return { q = r.pick(L.season[q]), scene = 'meadow', show = { kind = 'none' }, ans = ans, right = k }
  end
  local key = r.pick(keys)
  local yes, no = rel_words2(X, REL[key].yes), rel_words2(X, REL[key].no)
  if lv >= 5 then -- true or false
    local truth = r.int(1, 2) == 1
    local w = r.pick(truth and yes or no)
    return { q = L.rel_tf[key]:format(X.up(w[X.lang])), scene = 'meadow', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true },
      ans = { { t = L.yes }, { t = L.no } }, right = truth and 1 or 2 }
  end
  local w = r.pick(yes)
  local list = { w }
  local seen = {}
  while #list < 3 do local o = r.pick(no) if not seen[o.i] then seen[o.i] = true list[#list + 1] = o end end
  r.shuffle(list)
  local p, k = {}, 1
  for i, o in ipairs(list) do p[i] = lexpic(o) if o == w then k = i end end
  return { q = L.rel_q[key], scene = 'meadow', show = { kind = 'none' }, ans = pics(p), right = k }
end

-- things a riddle's clues would fit too: never offered as its wrong answers
local LOOKALIKE = { gitara = 'ukulele skrzypce wiolonczela harfa', lekarz = 'pielęgniarka weterynarz dentysta',
  samolot = 'helikopter sterowiec rakieta', mysz = 'chomik', parasol = 'płaszcz kalosze', rower = 'hulajnoga', kangur = 'koala',
  ['żyrafa'] = 'łabędź flaming', wieloryb = 'słoń', lew = 'zebra', latawiec = 'balon', szczoteczka = 'pasta' }
-- picture riddles for children who do not read yet (levels 1-2; board pl:riddles: "KTO TO?", three clue
-- pictures, "3 WSKAZÓWKI", three animals): the animal (a lexicon word) and its clues, each a clue picture
-- (sound tail paw wing fin drop size) or a lexicon word
local CLUE = { sound = 1, tail = 2, paw = 3, drop = 4 }
local PIC_RIDDLES = { -- (owner 2026-12-18) every clue a thing at a glance: no wing, fin, size marks, no body parts
  { 'wieloryb', 'morze', 'fala', 'statek' }, { 'pingwin', 'płatek śniegu', 'sopel', 'igloo' },
  { 'sowa', 'księżyc', 'gwiazda', 'gałąź' }, { 'małpa', 'tail', 'banan', 'drzewo' },
  { 'kangur', 'paw', 'torebka', 'skakanka' }, { 'żyrafa', 'zoo', 'drzewo', 'gałąź' },
  { 'słoń', 'zoo', 'cyrk', 'sound' }, { 'lew', 'paw', 'sound', 'cyrk' },
  { 'krab', 'plaża', 'nożyczki', 'drop' }, { 'wiewiórka', 'tail', 'żołądź', 'drzewo' },
  { 'kaczka', 'jezioro', 'sound', 'bułka' }, { 'ślimak', 'deszcz', 'kałuża', 'dom' },
  { 'motyl', 'łąka', 'słońce', 'krzak' }, { 'rekin', 'morze', 'ząb', 'fala' },
  { 'mysz', 'tail', 'ser', 'dom' }, { 'bocian', 'gniazdo', 'łąka', 'stodoła' },
  { 'krokodyl', 'rzeka', 'ząb', 'tail' }, { 'foka', 'płatek śniegu', 'piłka', 'morze' },
  { 'niedźwiedź', 'paw', 'jaskinia', 'miś' }, { 'orzeł', 'góra', 'gniazdo', 'chmura' },
  { 'biedronka', 'krzak', 'gałąź', 'lupa' }, { 'mrówka', 'mrowisko', 'pień', 'lupa' }, { 'flaming', 'jezioro', 'zoo', 'słońce' },
  -- (owner 2026-12-18: more of them) people and things: CO TO? for a thing
  { 'strażak', 'wóz strażacki', 'drop', 'remiza' }, { 'lekarz', 'szpital', 'termometr', 'karetka' },
  { 'kucharz', 'patelnia', 'chochla', 'kuchenka' }, { 'piekarz', 'bułka', 'rogalik', 'piekarnia' },
  { 'rolnik', 'traktor', 'stodoła', 'kukurydza' }, { 'listonosz', 'koperta', 'znaczek', 'poczta' },
  { 'marynarz', 'statek', 'port', 'morze' }, { 'astronauta', 'rakieta', 'gwiazda', 'księżyc' },
  { 'malarz', 'pędzel', 'farby', 'sztaluga' }, { 'muzyk', 'gitara', 'nuta', 'mikrofon' },
  { 'fryzjer', 'grzebień', 'nożyczki', 'szczotka do włosów' }, { 'dentysta', 'ząb', 'szczoteczka', 'pasta do zębów' },
  { 'ogrodnik', 'konewka', 'grabie', 'krzak' }, { 'policjant', 'radiowóz', 'gwizdek', 'sygnalizacja świetlna' },
  { 'naukowiec', 'mikroskop', 'lupa', 'teleskop' },
  { 'bałwan', 'śnieg', 'płatek śniegu', 'czapka', thing = true }, { 'parasol', 'deszcz', 'chmura', 'kałuża', thing = true },
  { 'latarnia morska', 'morze', 'statek', 'żarówka', thing = true }, { 'lokomotywa', 'dworzec', 'most', 'chmura', thing = true },
  -- (owner 2026-12-18: many questions)
  { 'zebra', 'przejście dla pieszych', 'konik na biegunach', 'zoo' },
  { 'niemowlę', 'kołyska', 'wózek dziecięcy', 'mama' },
  { 'nauczycielka', 'tablica', 'kreda', 'szkoła' },
  { 'mechanik', 'klucz płaski', 'garaż', 'śrubokręt' },
  { 'budowlaniec', 'kielnia', 'betoniarka', 'taczka' },
  { 'sprzedawca', 'sklep', 'wózek sklepowy', 'portfel' },
  { 'kierowca', 'autobus', 'taksówka', 'ciężarówka' },
  { 'tęcza', 'deszcz', 'słońce', 'chmura', thing = true },
  { 'latawiec', 'wiatr', 'wiatrak', 'park', thing = true },
  { 'lodówka', 'masło', 'jogurt', 'lody', thing = true },
  { 'wanna', 'mydło', 'gąbka', 'ręcznik', thing = true },
  { 'poduszka', 'piżama', 'koc', 'kapcie', thing = true },
  { 'piórnik', 'ołówek', 'temperówka', 'gumka', thing = true },
  { 'piłka nożna', 'bramka', 'trampki', 'gwizdek', thing = true },
  { 'plac zabaw', 'huśtawka', 'zjeżdżalnia', 'piaskownica', thing = true },
  { 'szafa', 'wieszak', 'kurtka', 'sweter', thing = true },
  { 'lalka', 'domek dla lalek', 'wózek dla lalek', 'sukienka', thing = true },
  { 'samolot', 'lotnisko', 'helikopter', 'chmura', thing = true },
  { 'burza', 'błyskawica', 'chmura', 'deszcz', thing = true },
  { 'basen', 'okulary pływackie', 'płetwy', 'strój kąpielowy', thing = true },
  { 'sok', 'pomarańcza', 'cytryna', 'dzbanek', thing = true },
  { 'śmieciarka', 'kosz na śmieci', 'miotła', 'szufelka', thing = true },
  { 'popcorn', 'kino', 'kukurydza', 'telewizor', thing = true },
  { 'rękawiczki', 'szalik', 'czapka', 'płatek śniegu', thing = true },
  { 'kostka do gry', 'gra planszowa', 'karty', 'szachy', thing = true },
  { 'młotek', 'gwóźdź', 'piła', 'skrzynka na narzędzia', thing = true },
  { 'latarka', 'bateria', 'namiot', 'jaskinia', thing = true },
  { 'pompka', 'balon', 'rower', 'piłka', thing = true },
  { 'kajak', 'wiosło', 'rzeka', 'jezioro', thing = true },
  { 'medal', 'podium', 'stoper', 'stadion', thing = true },
}
M.PIC_RIDDLES = PIC_RIDDLES
local function clue_pic(X, c) return CLUE[c] and { 'clue', CLUE[c] } or lexpic(X.lex.by[c]) end
local function pic_riddle(r, X)
  local rd = r.pick(PIC_RIDDLES)
  local w = X.lex.by[rd[1]]
  local mine = {}
  for i = 2, 4 do mine[rd[i]] = true end
  local others = {} -- animals whose clues share at most one with this one's: never also an answer
  for _, o in ipairs(PIC_RIDDLES) do
    local same = 0
    for i = 2, 4 do if mine[o[i]] then same = same + 1 end end
    if o ~= rd and same <= 1 then others[#others + 1] = X.lex.by[o[1]] end
  end
  local a, k = three(r, w, function() return r.pick(others) end, function(o) return o.i end)
  local p = {}
  for i, o in ipairs(a) do p[i] = lexpic(o) end
  local clues = {}
  for i = 2, 4 do clues[i - 1] = clue_pic(X, rd[i]) end
  return { q = rd.thing and X.L.what_this or X.L.who_is, scene = 'meadow', show = { kind = 'row', list = clues, y = 229, t = X.L.n_clues },
    ans = pics(p), right = k }
end

function G.riddles(r, lv, X)
  local L = X.L
  if lv <= 2 then return pic_riddle(r, X) end
  local list = L.riddles -- { { lexicon word, clue lines (the first one alone names it) }, ... }
  local rd = r.pick(list)
  local w = X.lex.by[rd[1]]
  local like = ' ' .. (LOOKALIKE[rd[1]] or '') .. ' '
  local src = of_cat(X, w.cat, function(o) return not like:find(' ' .. o.pl:match('^%S+') .. ' ', 1, true) end)
  local a, k = three(r, w, function() return r.pick(src) end, function(o) return o.i end)
  local p = {}
  for i, o in ipairs(a) do p[i] = lexpic(o) end
  local n = math.min(#rd - 1, ({ 4, 4, 4, 3, 2, 1 })[lv]) -- (more clues are easier; levels 1-2: picture riddles)
  local clues = {}
  for i = 1, n do clues[i] = rd[i + 1] end
  return { q = L.who, scene = 'meadow', show = { kind = 'lines', list = clues }, ans = pics(p), right = k }
end

-- feelings: the hero's eight faces (disgust instead of pride, owner 2026-12-18) and eight situations
-- the situation pictures ('sit' 1-8): present (joy), lost toy (sad), fallen tower, dark room, new friend (joy), sleep
-- (tired), win (joy), argument (anger)
-- each feeling's pictures: the situations that read at a glance (not the dark room, the fallen tower) and lexicon
-- pictures of one feeling (owner 2026-12-18: too many presents and cups, too much joy); a feeling is drawn first
local SIT_PICS = { { { 'sit', 1 }, { 'sit', 5 }, { 'sit', 7 }, 'lody', 'balon', 'huśtawka', 'plac zabaw' }, { { 'sit', 2 }, 'deszcz' }, { { 'sit', 8 } },
  { 'burza', 'błyskawica', 'trąba powietrzna', 'wulkan', 'rekin', 'krokodyl' }, nil, { { 'sit', 6 }, 'poduszka', 'kołyska', 'koc' },
  nil, { 'kosz na śmieci' } }
local SIT_FEEL = { 1, 2, 3, 4, 6, 8 } -- (the feelings with pictures)
-- the feelings near each one: never offered as a wrong answer for it
local NEAR = { { 5, 7 }, { 3, 6 }, { 2, 8 }, { 5 }, {}, { 7 }, {}, { 3 } }
-- opposites (feeling -> its opposite) and the wrong answers that cannot be argued for: the same side
local OPP = { [1] = { 2, 1, 5 }, [2] = { 1, 2, 6 }, [3] = { 7, 3, 8 }, [4] = { 7, 4, 2 } }
-- the feeling of each told scene and the feelings too near it to be wrong (owner 2026-12-18)
local SCENE_BASIC = { { 1, 5 }, { 2, 3 }, { 3, 2 }, { 4, 5 }, { 5, 1, 4 }, { 6, 1 }, { 7, 1, 6 }, { 8, 4, 5 }, { 2, 4 }, { 1, 5 }, { 4, 5 }, { 3, 2, 4, 5 }, { 6, 7 }, { 5, 1, 4, 8 }, { 1, 5 }, { 1, 5 }, { 1, 5 }, { 2, 5, 4 }, { 2, 3, 5 }, { 2, 3 }, { 3, 2 }, { 3, 2 }, { 3, 2 }, { 3, 2, 5 }, { 4, 5 }, { 4, 2 }, { 4, 3 }, { 4, 5 }, { 5, 4, 1 }, { 5, 1 }, { 5, 1 }, { 5, 1, 4 }, { 6, 7 }, { 6 }, { 6, 7 }, { 6, 1 }, { 7, 1, 6 }, { 7, 1 }, { 7, 1 }, { 7, 1, 6 }, { 8, 2 }, { 8, 3 }, { 8 }, { 8, 3 }}
local SCENE_SUBTLE = { { 1 }, { 1 }, { 1, 7 }, { 4, 9 }, { 4, 9 }, { 4, 9, 6 }, { 3, 6 }, { 5, 6, 9 }, { 6, 5 }, { 6, 5 }, { 7 }, { 7 }, { 2 }, { 2 }, { 8 }, { 8 }, { 9, 5, 6, 4 }, { 10 }, { 1 }, { 1, 10 }, { 2, 6 }, { 2 }, { 3, 6 }, { 3, 9, 6 }, { 4, 9 }, { 4, 9 }, { 5, 6 }, { 5, 6 }, { 6, 5 }, { 6 }, { 7 }, { 7, 8 }, { 8, 1 }, { 8, 7 }, { 9, 6 }, { 9, 4 }, { 10 }, { 10 }}
function G.feelings(r, lv, X)
  local L = X.L
  local e = r.int(1, 8)
  local function faces(a) local p = {} for i, v in ipairs(a) do p[i] = { 'emo', v } end return pics(p) end
  local function names(a) local t = {} for i, v in ipairs(a) do t[i] = { t = L.emotion[v] } end return t end
  local closed = { [1] = true, [6] = true, [7] = true } -- joy, tired, calm: eyes closed, alike
  local other = function() local v = r.int(1, 8) if not (closed[v] and closed[e]) then return v end end
  -- a scene told in words: its feeling (basic on level 4, subtler on 5 and 6), or what to do (6)
  local function told(list, data, names_)
    local s = r.int(1, #list)
    local near = {}
    for j = 2, #data[s] do near[data[s][j]] = true end
    local a, k = three(r, data[s][1], function() local v = r.int(1, #names_) if not near[v] then return v end end)
    local t = {}
    for i, v in ipairs(a) do t[i] = { t = names_[v] } end
    return { q = list[s], q3 = L.feel_tell, board = 'purple', show = { kind = 'none' }, ans = t, right = k, words = true }
  end
  local pick = r.int(1, 3)
  if lv == 4 then return told(L.scene_basic, SCENE_BASIC, L.emotion) end
  if lv == 5 and pick == 1 or lv == 6 and pick == 2 then return told(L.scene_subtle, SCENE_SUBTLE, L.emotion2) end
  if lv == 6 and pick == 3 then
    local d = r.pick(L.scene_do)
    local a, k = three(r, 3, function() return r.int(4, 5) end)
    return { q = d[1], q3 = d[2], board = 'purple', show = { kind = 'none' }, ans = texts({ d[a[1]], d[a[2]], d[a[3]] }), right = k, words = true }
  end
  -- levels 1-2 read nothing (owner 2026-12-18, age 4-5): a scene -> its face; a face -> its scene
  if lv == 1 or lv == 2 or lv == 5 then
    local function pic(f) local v = r.pick(SIT_PICS[f]) return type(v) == 'table' and v or lexpic(X.lex.by[v]) end
    e = r.pick(SIT_FEEL)
    local bad = {}
    for _, v in ipairs(NEAR[e]) do bad[v] = true end
    if lv == 2 then -- the face; which picture makes it (each answer a different feeling)
      local a, k = three(r, e, function() local v = r.pick(SIT_FEEL) if not bad[v] then return v end end)
      local p = {}
      for i, v in ipairs(a) do p[i] = pic(v) end
      return { q = L.when_face, board = 'purple', show = { kind = 'pics', pic = { 'emo', e }, n = 1, big = true }, ans = pics(p), right = k }
    end
    local a, k = three(r, e, function() local v = r.int(1, 8) if not bad[v] then return v end end)
    return { q = L.feel_when, board = 'purple', show = { kind = 'pics', pic = pic(e), n = 1, big = true },
      ans = lv == 1 and faces(a) or names(a), right = k, words = lv ~= 1 }
  elseif lv == 3 then -- who feels it; a face's feeling; a picture's feeling (owner 2026-12-18: many questions)
    local kind = r.int(1, 3)
    if kind == 1 then
      local a, k = three(r, e, other)
      return { q = L.who_feels:format(L.emotion[e]), board = 'purple', show = { kind = 'none' }, ans = faces(a), right = k }
    end
    local pic = { 'emo', e }
    if kind == 3 then e = r.pick(SIT_FEEL) local v = r.pick(SIT_PICS[e]) pic = type(v) == 'table' and v or lexpic(X.lex.by[v]) end
    local bad = {}
    for _, v in ipairs(NEAR[e]) do bad[v] = true end
    local a, k = three(r, e, function() local v = r.int(1, 8) if not bad[v] and not (kind == 2 and closed[v] and closed[e]) then return v end end)
    return { q = kind == 2 and L.feels or L.feel_when, board = 'purple', show = { kind = 'pics', pic = pic, n = 1, big = true }, ans = names(a), right = k, words = true }
  end
  e = r.int(1, 4)
  local o = OPP[e]
  local a, k = three(r, o[1], function() return r.pick({ o[2], o[3] }) end)
  return { q = L.opposite:format(L.emotion[e]), board = 'purple', show = { kind = 'none' }, ans = faces(a), right = k }
end

-- English words in the Polish version (owner 2026-12-18)
function G.words(r, lv, X)
  local L = X.L
  local pool = {}
  for _, w in ipairs(X.lex) do if #letters(w.en) <= 10 and not w.en:find(' ') and not wide(X, w, 'pl') then pool[#pool + 1] = w end end
  local w = r.pick(pool)
  local idk = function(o) return o.i end
  if #L.en_numbers > 0 and (lv == 5 or lv == 6 and r.int(1, 2) == 1) then -- numbers and colours
    local list = r.pick({ L.en_numbers, L.en_colours, L.en_days }) -- (and the days, owner 2026-12-18: many questions)
    local i = r.int(1, #list)
    local a, k = three(r, list[i][2], function() return r.pick(list)[2] end)
    return { q = L.in_english, board = 'purple', show = { kind = 'text', t = list[i][1] }, ans = texts(a), right = k, words = true }
  end
  local a, k = three(r, w, function() return r.pick(pool) end, function(o) return o.en .. '|' .. o.pl end)
  if lv == 1 or lv == 3 then
    a, k = three(r, w, function() return r.pick(pool) end, function(o) return o.en end)
    local ans = {}
    for i, o in ipairs(a) do ans[i] = { t = o.en:upper() } end
    return { q = L.in_english, board = 'purple', show = { kind = 'pics', pic = lexpic(w), n = 1, big = true }, ans = ans, right = k, words = true }
  elseif lv == 2 then
    local p = {}
    for i, o in ipairs(a) do p[i] = lexpic(o) end
    return { q = L.find_it, board = 'purple', show = { kind = 'text', t = w.en:upper() }, ans = pics(p), right = k }
  end
  a, k = three(r, w, function() return r.pick(pool) end, function(o) return o.pl end)
  local ans = {}
  for i, o in ipairs(a) do ans[i] = { t = X.up(o.pl) } end
  return { q = L.in_polish, board = 'purple', show = { kind = 'text', t = w.en:upper() }, ans = ans, right = k, words = true }
end
M.G = G

--- a round: five tasks of a game's level; the counter of the game-level moves on, so the next round
--- differs (the seed and the counter make each task: the same save gives the same tasks)
function M.round(a, g, lv, X)
  local key = g .. lv
  local n = a.n[key] or 0
  a.n[key] = n + 1
  local tasks = {}
  local gi = 0
  for i, id in ipairs(M.GAMES) do if id == g then gi = i end end
  local r = rng(a.seed * 7919 % 1000003 + gi * 104729 % 1000003 + lv * 1299709 % 1000003 + n * 7907)
  for _ = 1, 3 + n % 7 do r.next() end
  -- never the same task twice in a round, nor one seen in the last few hundred of this game and level
  -- (owner 2026-12-18: the same questions again): a bit set of 528 bits (22 x 24) kept in the save; full
  -- past 60 %, it starts again
  local seen = {}
  a.seen = a.seen or {}
  local bits = a.seen[key]
  if type(bits) ~= 'table' or #bits ~= 22 then bits = {} for i = 1, 22 do bits[i] = 0 end a.seen[key] = bits end
  local function slot(k)
    local h = 5381
    for i = 1, #k do h = (h * 33 + k:byte(i)) % 1000003 end
    h = h % 528
    return h // 24 + 1, 1 << (h % 24)
  end
  local count = 0
  for i = 1, 22 do local v = bits[i] while v > 0 do count = count + (v & 1) v = v >> 1 end end
  if count > 316 then for i = 1, 22 do bits[i] = 0 end end
  local function key(v) if type(v) ~= 'table' then return tostring(v) end local t = {} for k, x in pairs(v) do t[#t + 1] = tostring(k) .. '=' .. key(x) end table.sort(t) return '{' .. table.concat(t, ',') .. '}' end
  for t = 1, M.TASKS do
    local ok, task, k, fresh
    if X then X.dealt = {} end
    for _ = 1, 12 do
      ok, task = pcall(G[g], r, lv, X)
      if not ok then task = G.count(r, 1, X) end -- (a generator fault: the tests catch it, the band never stops)
      local an = {}
      for i, x in ipairs(task.ans or {}) do an[i] = key(x) end
      table.sort(an) -- (the answers' order is not another task)
      k = tostring(task.q) .. key(task.show) .. table.concat(an, ';')
      local w, b = slot(k)
      fresh = not seen[k] and bits[w] & b == 0
      if fresh then break end
    end
    if not fresh then for i = 1, 22 do bits[i] = 0 end end -- (all of a small level seen: it starts again)
    seen[k] = true
    local w, b = slot(k)
    bits[w] = bits[w] | b
    tasks[t] = task
  end
  return tasks
end

return M
