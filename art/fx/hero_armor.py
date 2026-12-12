"""The hero for the hero screen, plain and in every armour tier, from one AI sheet
(art/source/v06/gen_hero_armor_0.png, prompt art/prompts/v06/hero_armor.txt). Owner, v0.6.4:
the armour must fit the hero "as if he was born in it", so it is drawn on him rather than laid
over him.

The sheet shows five copies of the same boy in the same pose: plain, then wooden, stone, iron and
diamond armour. They are aligned on the feet (baseline and centre), downscaled together and cut
into four horizontal bands at the body's seams: head (helmet), torso and arms (chestplate), legs
(leggings), feet (boots). Each band is a strip of five frames (0 = plain, then content
armor_tiers), so any mix of worn pieces is shown band by band.

Writes hero_band_<slot>.png and hero_bands.lua (y, h of each band and the frame width).
Watchface (v0.6.10): the same hero at its native pixel grid (px=1: one AI pixel = one screen
pixel, ~70 px tall, the size of the old watchface hero), files prefixed wf_ (wf_band_<slot>.png,
wf_bands.lua), so the face shows the armour the hero wears in the game.

usage: python3 -I art/fx/hero_armor.py <sheet> <out_dir> [height=130] [px=2] [prefix=hero]"""
import os, re, subprocess, sys

sheet, out = sys.argv[1], sys.argv[2]
HEIGHT = int(sys.argv[3]) if len(sys.argv) > 3 else 130
PX = int(sys.argv[4]) if len(sys.argv) > 4 else 2      # screen pixels per AI pixel
PREFIX = sys.argv[5] if len(sys.argv) > 5 else 'hero'
S = HEIGHT / 130  # the seams and margins below are measured on the 130 px hero
# band seams on the final hero, in rows from the top: below the chin, at the belt, above the shoes
SEAMS = {k: round(v * S) for k, v in {'helmet': 0, 'chestplate': 59, 'leggings': 92, 'boots': 113}.items()}
ORDER = ['helmet', 'chestplate', 'leggings', 'boots']


def run(*a, **k): return subprocess.run(a, check=True, capture_output=True, **k).stdout


os.makedirs(out, exist_ok=True)
tmp = os.path.join(out, '_keyed.png')
run('magick', sheet, '-alpha', 'set', '-fuzz', '24%', '-transparent', '#FF00FF', tmp)
cc = run('magick', tmp, '-alpha', 'extract', '-threshold', '50%', '-morphology', 'Dilate', 'Disk:6',
         '-define', 'connected-components:verbose=true', '-define', 'connected-components:area-threshold=2000',
         '-connected-components', '8', 'null:', text=True)
boxes = sorted((int(x), int(y), int(w), int(h)) for w, h, x, y in
               re.findall(r'\d+: (\d+)x(\d+)\+(\d+)\+(\d+) \S+ \d+ (?:srgb\(255,255,255\)|gray\(255\))', cc))
assert len(boxes) == 5, boxes
SW, SH = map(int, run('magick', 'identify', '-format', '%w %h', tmp, text=True).split())
raw = run('magick', tmp, 'rgba:-')
A = lambda x, y: raw[4 * (y * SW + x) + 3] >= 128

figs = []
for (x, y, w, h) in boxes:
    pts = [(i, j) for j in range(y, y + h) for i in range(x, x + w) if A(i, j)]
    top, bot = min(j for _, j in pts), max(j for _, j in pts)
    feet = [i for i, j in pts if j > bot - (bot - top) * 0.12]
    cx = (min(feet) + max(feet)) / 2
    figs.append(dict(x0=min(i for i, _ in pts), x1=max(i for i, _ in pts), top=top, bot=bot, cx=cx))
half = max(max(f['cx'] - f['x0'], f['x1'] - f['cx']) for f in figs) + 2
tall = max(f['bot'] - f['top'] for f in figs) + 2
# the AI draws on a ~7 px grid, not quite even; sample it back to its own pixels (the most common
# colour in each cell, so no blur) at half the height, then double: crisp, 2-px strokes (1-px
# detail smears on the band)
ROWS = HEIGHT // PX
cell = tall / ROWS
COLS = int(round(2 * half / cell))
FW = PX * COLS
frames = []
for i, f in enumerate(figs):
    ox, oy = f['cx'] - half, f['bot'] + 1 - tall
    buf = bytearray(FW * HEIGHT * 4)
    for r in range(ROWS):
        for c in range(COLS):
            bins, n = {}, 0
            for y in range(int(oy + r * cell), int(oy + (r + 1) * cell)):
                for x in range(int(ox + c * cell), int(ox + (c + 1) * cell)):
                    n += 1
                    if not (0 <= x < SW and 0 <= y < SH) or not A(x, y): continue
                    q = raw[4 * (y * SW + x):4 * (y * SW + x) + 3]
                    k = (q[0] >> 4, q[1] >> 4, q[2] >> 4)
                    e = bins.setdefault(k, [0, 0, 0, 0]); e[0] += 1; e[1] += q[0]; e[2] += q[1]; e[3] += q[2]
            opaque = sum(e[0] for e in bins.values())
            if not n or opaque * 2 < n: continue
            e = max(bins.values(), key=lambda e: e[0])
            px = bytes((e[1] // e[0], e[2] // e[0], e[3] // e[0], 255))
            for dy in range(PX):
                for dx in range(PX):
                    j = 4 * ((PX * r + dy) * FW + PX * c + dx)
                    buf[j:j + 4] = px
    p = os.path.join(out, f'_fig{i}.png')
    subprocess.run(['magick', '-size', f'{FW}x{HEIGHT}', '-depth', '8', 'rgba:-', 'PNG32:' + p], input=bytes(buf), check=True)
    frames.append(p)
# masks (same for every frame): helmet = head rows; chestplate = torso rows plus the arms down to
# the hands; leggings = the rows between belt and boots, between the arms; boots = the rest
def load(p):
    return bytearray(run('magick', p, 'rgba:-'))
bufs = [load(p) for p in frames]
for b in bufs:  # stray key-colour pixels
    for j in range(0, len(b), 4):
        if b[j + 3] and b[j] > 150 and b[j + 2] > 150 and b[j + 1] < 110: b[j + 3] = 0
op = lambda b, x, y: b[4 * (y * FW + x) + 3] > 0
LEG_ROW = SEAMS['leggings'] + round(16 * S)  # below the hands: only the legs here
HAND_END = SEAMS['boots'] - round(6 * S)
EDGE = max(2, round(6 * S))
def legs_of(b):
    xs = [x for x in range(FW) if op(b, x, LEG_ROW)]
    return min(xs), max(xs)
LEGS = [legs_of(b) for b in bufs]
def skin(b, x, y):
    r, g, bl = b[4 * (y * FW + x):4 * (y * FW + x) + 3]
    return r > 200 and 120 < g < 210 and bl < 150 and 30 < r - g < 110
# a frame's pixel belongs to a slot by its own legs: between belt and HAND_END the arms (outside
# that frame's legs) go with the chestplate, so mixed sets keep whole hands
def slot_of(f, x, y):
    if y < SEAMS['chestplate']: return 'helmet'
    lx0, lx1 = LEGS[f]
    if y < SEAMS['leggings'] or (y < HAND_END and not lx0 <= x <= lx1): return 'chestplate'
    # hands in front of the legs: skin at the legs' outer edges
    if y < HAND_END and (x < lx0 + EDGE or x > lx1 - EDGE) and skin(bufs[f], x, y): return 'chestplate'
    if y < SEAMS['boots']: return 'leggings'
    return 'boots'
lines = []
for slot in ORDER:
    pts = [[(x, y) for y in range(HEIGHT) for x in range(FW) if op(b, x, y) and slot_of(f, x, y) == slot]
           for f, b in enumerate(bufs)]
    allp = [q for ps in pts for q in ps]
    y0, y1 = min(y for _, y in allp), max(y for _, y in allp) + 1
    strip = bytearray(5 * FW * (y1 - y0) * 4)
    for f, b in enumerate(bufs):
        for (x, y) in pts[f]:
            i = 4 * (y * FW + x)
            j = 4 * ((y - y0) * 5 * FW + f * FW + x)
            strip[j:j + 4] = b[i:i + 4]
    subprocess.run(['magick', '-size', f'{5 * FW}x{y1 - y0}', '-depth', '8', 'rgba:-',
                    'PNG32:' + os.path.join(out, f'{PREFIX}_band_{slot}.png')], input=bytes(strip), check=True)
    lines.append(f'  {slot} = {{ {y0}, {y1 - y0} }},')
with open(os.path.join(out, f'{PREFIX}_bands.lua'), 'w') as fo:
    fo.write('-- generated by art/fx/hero_armor.py: frame width, then per slot y and h of its band on the\n'
             '-- hero (frames: plain, then content armor_tiers); do not edit\nreturn {\n'
             f'  w = {FW}, h = {HEIGHT},\n' + '\n'.join(lines) + '\n}\n')
os.makedirs('tmp', exist_ok=True)  # tmp/ is scratch space: never assumed to exist
run('magick', *frames, '+append', 'PNG32:' + os.path.join('tmp', f'{PREFIX}_armor_all.png'))  # review sheet
for p in frames + [tmp]:
    os.remove(p)
print('hero armour bands ok', FW, HEIGHT, 'legs', LEGS)
