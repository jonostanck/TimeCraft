"""Package size budget (ADR 0007). The whole .face must fit the band's ~3.5 MB practical limit
(docs/research/band10-platform.md). Prints the total, the share per group and fails when the face
passes the ceiling or a group passes its own allowance.
usage: python3 -I tools/size_budget.py <face> <bundle_dir>"""
import os, sys

LIMIT = 3_500_000        # practical band limit (empirical, community)
CEILING = 3_000_000      # hard build failure: keeps 0.5 MB reserve for unknowns
# group allowances (bytes), the plan for the full game (ADR 0007 table)
GROUPS = [
    ('code', 150_000,  # stripped bundle (ADR 0008)
     lambda n: n.endswith('.lua')),
    ('item icons', 700_000, lambda n: n.startswith('icons')),
    ('backgrounds', 1_950_000,  # eleven worlds (plains + ten), cut per ADR 0008; +50 KB v0.6.13: underground rock reaches the screen bottom
     lambda n: n.startswith(('l_', 'bg_', 'sky', 'w_'))),
    ('characters', 450_000, lambda n: n.startswith(('hero', 'wf_', 'pet_', 'dog', 'cabin', 'post', 'armor_'))),
    ('fonts and digits', 200_000, lambda n: n.startswith(('font', 'dig_'))),
    ('ui', 400_000, lambda n: True),
]
face, bundle = sys.argv[1], sys.argv[2]
total = os.path.getsize(face)
use = {g[0]: 0 for g in GROUPS}
for n in sorted(os.listdir(bundle)):
    if not (n.endswith('.bin') or n == 'main.lua'):
        continue
    size = os.path.getsize(os.path.join(bundle, n))
    for name, _, match in GROUPS:
        if match(n):
            use[name] += size
            break
bad = []
print(f'size budget: {total / 1e6:.2f} MB of {LIMIT / 1e6:.1f} MB ({100 * total / LIMIT:.0f} %), ceiling {CEILING / 1e6:.1f} MB')
for name, cap, _ in GROUPS:
    flag = ' OVER' if use[name] > cap else ''
    print(f'  {name:17s} {use[name] / 1e3:7.0f} KB / {cap / 1e3:4.0f} KB{flag}')
    if flag:
        bad.append(name)
if total > CEILING or bad:
    sys.exit(f'size budget exceeded: {total} bytes; groups over: {", ".join(bad) or "-"}')
