"""Strip the bundled Lua for the package (v0.8, owner: the .face weighs only what it must): drops
full-line comments, indentation and blank lines. The sources (with comments) stay in the repo;
the stripped bundle is what tests, renders and the simulator run, so it is checked like the rest.
Refuses long strings/comments ([[ ]]), which this line-based strip cannot handle.
usage: python3 -I tools/strip_lua.py <bundle.lua>"""
import re, sys
p = sys.argv[1]
src = open(p, encoding='utf-8').read()
if re.search(r'\[=*\[', src):
    sys.exit('strip_lua: long string or comment found; extend the stripper first')
out = []
for line in src.split('\n'):
    t = line.strip()
    if not t or t.startswith('--'):
        continue
    out.append(t)
res = '\n'.join(out) + '\n'
open(p, 'w', encoding='utf-8').write(res)
print(f'strip_lua: {len(src)} -> {len(res)} bytes')
