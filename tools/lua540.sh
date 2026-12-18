#!/bin/sh
# Lua 5.4.0's own compiler (the band runs exactly 5.4.0: docs/research/band10-platform.md), built once into
# tmp/lua-5.4.0 from lua.org, checksum checked. Prints the luac path. Its bytecode does not depend on the word
# size (5.4 dumps sizes as varints; the header names only Instruction, lua_Integer, lua_Number).
set -e
D=tmp/lua-5.4.0
if [ ! -x $D/src/luac ]; then
  mkdir -p tmp
  curl -sSfL -o tmp/lua-5.4.0.tar.gz https://www.lua.org/ftp/lua-5.4.0.tar.gz
  echo 'eac0836eb7219e421a96b7ee3692b93f0629e4cdb0c788432e3d10ce9ed47e28  tmp/lua-5.4.0.tar.gz' | sha256sum -c - >/dev/null
  tar xzf tmp/lua-5.4.0.tar.gz -C tmp
  make -s -C $D linux >/dev/null 2>&1
fi
echo $D/src/luac
