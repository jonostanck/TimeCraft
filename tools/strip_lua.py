"""Strip the bundled Lua for the package (v0.8, owner: the .face weighs only what it must): drops
comments (whole lines and the ends of lines: a `--` outside a quoted string), indentation and blank
lines. The sources (with comments) stay in the repo;
the stripped bundle is what tests, renders and the simulator run, so it is checked like the rest.
Refuses long strings/comments ([[ ]]), which this line-based strip cannot handle.
usage: python3 -I tools/strip_lua.py <bundle.lua>"""
import re, sys
p = sys.argv[1]
src = open(p, encoding='utf-8').read()
if re.search(r'\[=*\[', src):
    sys.exit('strip_lua: long string or comment found; extend the stripper first')
def code(line):
    """The line without its trailing comment (quotes and their escapes followed)."""
    q, i = None, 0
    while i < len(line):
        c = line[i]
        if q:
            if c == '\\': i += 1
            elif c == q: q = None
        elif c in '"\'': q = c
        elif line.startswith('--', i): return line[:i]
        i += 1
    return line
PUNCT = set('=,(){}[]+*/<>~#;')
def tight(line):
    """Spaces beside punctuation dropped (outside strings): `x = f(a, b)` -> `x=f(a,b)`. Never beside
    `-` or `.` (`- -x` would become a comment, `1 ..` a bad number)."""
    out, q, i = [], None, 0
    while i < len(line):
        c = line[i]
        if q:
            out.append(c)
            if c == '\\' and i + 1 < len(line): out.append(line[i + 1]); i += 1
            elif c == q: q = None
        elif c in '"\'':
            q = c; out.append(c)
        elif c == ' ' and ((out and out[-1] in PUNCT) or (i + 1 < len(line) and line[i + 1] in PUNCT)):
            pass
        else:
            out.append(c)
        i += 1
    return ''.join(out)
out = []
for line in src.split('\n'):
    t = tight(code(line).strip())
    if t:
        out.append(t)
res = '\n'.join(out) + '\n'
open(p, 'w', encoding='utf-8').write(res)
print(f'strip_lua: {len(src)} -> {len(res)} bytes')
