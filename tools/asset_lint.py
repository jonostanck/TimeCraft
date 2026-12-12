"""Every packaged file must be used (owner, v0.8: the .face weighs only what it absolutely must;
ADR 0008). An image <name>.bin is used when the bundled code names it: the string literal 'name',
or a literal prefix joined with `..` ('armor_' .. slot). Fails on unused files.
usage: python3 -I tools/asset_lint.py <bundle_dir>"""
import os, re, sys
d = sys.argv[1]
code = open(os.path.join(d, 'main.lua'), encoding='utf-8').read()
lits = set(re.findall(r"'([A-Za-z0-9_.]+)'", code))
prefixes = set(re.findall(r"'([A-Za-z0-9_]+)'\s*\.\.", code))
# a name made of parts: prefix .. '_band_' .. slot (hero_figure) -> the parts joined are a prefix
prefixes |= {a + b for a in lits for b in re.findall(r"\.\.\s*'(_[A-Za-z0-9_]+)'\s*\.\.", code)}
unused = []
for n in sorted(os.listdir(d)):
    if n == 'main.lua': continue
    base = n[:-4] if n.endswith('.bin') else n
    if base in lits or n in lits or any(base.startswith(p) for p in prefixes):
        continue
    unused.append(n)
if unused:
    sys.exit('unused packaged files (remove them from app/build.sh): ' + ' '.join(unused))
print('asset lint OK (%d files, all used)' % (len(os.listdir(d)) - 1))
