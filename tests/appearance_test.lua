-- Unit test of app.domain.appearance (pure Lua). Usage: lua5.4 tests/appearance_test.lua
package.path = 'app/lua/?.lua;' .. package.path
local A = require('app.domain.appearance')
local a = A.merge({ pet = 'cat_ginger' })
assert(a.pet == 'cat_ginger' and a.outfit == 'default' and a.emeralds == 0 and a.hearts == 5, 'merge keeps defaults')
assert(A.DEFAULT.pet == 'wolf_white', 'defaults untouched')
print('appearance tests OK')
