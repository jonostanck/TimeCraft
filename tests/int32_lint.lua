-- The browser simulator runs the face on Fengari, whose integers are 32-bit: a decimal integer
-- literal above 2^31-1 becomes a float there and breaks bitwise operations ("number has no
-- integer representation", v0.6.0). Fails on such literals in the bundle (comments and strings
-- skipped). Products that overflow 32 bits cannot be found this way: keep arithmetic below 2^31
-- (see app/lua/app/domain/save.lua checksum). usage: lua5.4 tests/int32_lint.lua <bundle.lua>
local src = assert(io.open(arg[1] or 'tmp/app_build_classic/lua/main.lua')):read('a')
-- drop long strings/comments, line comments and quoted strings
src = src:gsub('%-%-%[(=*)%[.-%]%1%]', ''):gsub('%[(=*)%[.-%]%1%]', '""')
src = src:gsub('%-%-[^\n]*', '')
src = src:gsub('"[^"\n]*"', '""'):gsub("'[^'\n]*'", "''")
local bad = {}
for num in src:gmatch('%f[%w_%.]%d+%f[^%w_%.]') do
  if tonumber(num) > 2147483647 then bad[#bad + 1] = num end
end
assert(#bad == 0, 'integer literals beyond 32 bits (break the browser simulator): ' .. table.concat(bad, ' '))
print('int32 lint OK')
