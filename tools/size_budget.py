"""Package size budget (ADR 0007). The whole .face must fit the band's ~3.5 MB practical limit
(docs/research/band10-platform.md). Prints the total, the share per group and fails when the face
passes the ceiling or a group passes its own allowance.
usage: python3 -I tools/size_budget.py <face> <bundle_dir>"""
import os, sys

LIMIT = 3_500_000        # practical band limit (empirical, community)
CEILING = 3_000_000      # hard build failure: keeps 0.5 MB reserve for unknowns
# group allowances (bytes), the plan for the full game (ADR 0007 table)
GROUPS = [
    ('code', 380_000,  # the bundle (ADR 0008) without its data modules; 150 KB until 2026-12-18 (owner: room for the 18 sections);
     # 300 KB until 2026-12-18 evening: the package carries Lua 5.4.0 bytecode, ~20 % bigger than the stripped source
     lambda n: n.endswith('.lua')),
    # data modules inside the bundle (owner 2026-12-17: the Academy's banks get their own allowance,
    # ~140 KB; the world's capitals for the city picker are data too)
    ('data', 160_000, lambda n: n == 'data'),
    ('item icons', 700_000, lambda n: n.startswith('icons')),
    ('backgrounds', 1_950_000,  # eleven worlds (plains + ten), cut per ADR 0008; +50 KB v0.6.13: underground rock reaches the screen bottom
     lambda n: n.startswith(('l_', 'bg_', 'sky', 'w_', 'mountain', 'tree', 'ground', 'cloud', 'sun', 'moon',
                              'stars', 'cave', 'torch', 'sparkle', 'snow_', 'jungle_', 'vine', 'firefly', 'temple_', 'desert_', 'gust', 'tongue', 'bush', 'ocean_', 'surf', 'seaweed', 'fish', 'bubble', 'cherry_', 'petal', 'never_', 'endless_', 'lava_', 'lush_', 'forest_', 'sleep_', 'meteor', 'lantern'))),
    ('characters', 450_000, lambda n: n.startswith(('hero', 'wf_', 'pet_', 'dog', 'cabin', 'post', 'armor_', 'face_band', 'love_'))),
    ('fonts and digits', 200_000, lambda n: n.startswith(('font', 'dig_', 'digits', 'colon'))),
    ('ui', 520_000, lambda n: True), # 400 KB until 2026-12-18: the owner's 500 lexicon pictures at 44 px and 22 px; 480 KB until
    # 2026-12-18 evening: the lexicon in strips of ten and the clock hands an hour a strip (the band decodes a strip
    # whole, 4 bytes a pixel: 450 KB a strip and 576 KB a hand were too much memory, the band reset)
]
face, bundle = sys.argv[1], sys.argv[2]
source = sys.argv[3] if len(sys.argv) > 3 else bundle # (the bundle's source: the package's main.lua is bytecode)
total = os.path.getsize(face)
use = {g[0]: 0 for g in GROUPS}
for n in sorted(os.listdir(bundle)):
    if not (n.endswith(('.bin', '.png')) or n == 'main.lua'):
        continue
    size = os.path.getsize(os.path.join(bundle, n))
    for name, _, match in GROUPS:
        if match(n):
            use[name] += size
            break
# the data modules' share of main.lua (their package.preload chunks) is counted as data, not code
DATA = ('app.content.places', 'app.content.money', 'app.content.academy_pl', 'app.content.academy_en') # (the Academy's text banks: data, owner 2026-12-17)
src = open(os.path.join(source, 'main.lua'), encoding='utf-8').read()
scale = os.path.getsize(os.path.join(bundle, 'main.lua')) / len(src.encode('utf-8')) # (the bytecode's size to the source's)
for m in DATA:
    i = src.find('package.preload["%s"]' % m)
    if i >= 0:
        j = src.find('package.preload[', i + 1)
        n = int(len(src[i:j if j > 0 else len(src)].encode('utf-8')) * scale)
        use['data'] += n
        use['code'] -= n
bad = []
print(f'size budget: {total / 1e6:.2f} MB of {LIMIT / 1e6:.1f} MB ({100 * total / LIMIT:.0f} %), ceiling {CEILING / 1e6:.1f} MB')
for name, cap, _ in GROUPS:
    flag = ' OVER' if use[name] > cap else ''
    print(f'  {name:17s} {use[name] / 1e3:7.0f} KB / {cap / 1e3:4.0f} KB{flag}')
    if flag:
        bad.append(name)
if total > CEILING or bad:
    sys.exit(f'size budget exceeded: {total} bytes; groups over: {", ".join(bad) or "-"}')
