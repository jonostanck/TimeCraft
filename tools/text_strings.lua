-- Print every string of the given Lua content files (locale, city and item names), one per line:
-- tools/font_chars.py turns them into the bitmap fonts' character set. Lower-case ids (warsaw, north_america)
-- are skipped: they are never shown.
local function walk(t) for _, v in pairs(t) do if type(v) == 'string' then if not v:match('^[%l%d_]+$') then print(v) end elseif type(v) == 'table' then walk(v) end end end
for i = 1, #arg do local v = dofile(arg[i]) if type(v) == "string" then print(v) else walk(v) end end
