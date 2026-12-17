"""Recover the native pixels of an AI pixel-art sprite (v0.7 art pilot): the AI draws "big pixels" of
some size m (not a whole number, often 9-17 px). m and the grid phase are found from where the colour
changes (edges fall on module borders), separately for x and y; every module is then sampled at its
centre (median of the 3x3 around it), alpha binarized. Needs ImageMagick.
usage: python3 -I tools/degrid.py <in.png> <out.png> [mx[,my][@phx,phy]] [keep]   (force the module size;
       AI modules are often not square, so x and y have their own; @: and the grid's phase too, e.g. a day
       picture's for its night one, so both land on the same grid; keep: not trimmed, the whole canvas)
prints the module size and phase and the native size."""
import math, subprocess, sys

src, dst = sys.argv[1], sys.argv[2]
arg = sys.argv[3].split('@') if len(sys.argv) > 3 else None
force = [float(v) for v in arg[0].split(',')] if arg else None
if force and len(force) == 1: force = force * 2
phase = [float(v) for v in arg[1].split(',')] if arg and len(arg) > 1 else None
keep = 'keep' in sys.argv[4:]
w, h = map(int, subprocess.run(['magick', 'identify', '-format', '%w %h', src], capture_output=True, text=True, check=True).stdout.split())
raw = subprocess.run(['magick', src, '-depth', '8', 'rgba:-'], capture_output=True, check=True).stdout
px = [tuple(raw[i:i + 4]) for i in range(0, len(raw), 4)]
def at(x, y): return px[y * w + x]
def diff(a, b):
    if (a[3] > 127) != (b[3] > 127): return True
    return a[3] > 127 and sum(abs(a[k] - b[k]) for k in range(3)) > 60

# edge positions along x (between column x-1 and x) and along y
ex, ey = [], []
for y in range(0, h, 2):
    for x in range(1, w):
        if diff(at(x - 1, y), at(x, y)): ex.append(x)
for x in range(0, w, 2):
    for y in range(1, h):
        if diff(at(x, y - 1), at(x, y)): ey.append(y)

def fit(edges, lo=6.0, hi=24.0):
    best = []
    m = lo
    while m <= hi:
        c = sum(math.cos(2 * math.pi * e / m) for e in edges)
        s = sum(math.sin(2 * math.pi * e / m) for e in edges)
        r = math.hypot(c, s) / max(1, len(edges))
        best.append((r, m, math.atan2(s, c)))
        m += 0.02
    top = max(b[0] for b in best)
    # the largest module that fits almost as well as the best (m/2, m/3 fit as well: harmonics)
    r, m, ph = max((b for b in best if b[0] >= 0.9 * top), key=lambda b: b[1])
    return m, (ph / (2 * math.pi)) * m % m, r

mx, phx, rx = fit(ex)
my, phy, ry = fit(ey)
if force:
    mx, my = force
    phx, phy = phase or (fit(ex, mx, mx)[1], fit(ey, my, my)[1])
# module borders at phase + k*m; centres half a module later
def centres(ph, n, m):
    c, k = [], math.floor(-ph / m)
    while True:
        v = ph + (k + 0.5) * m
        if v >= n: break
        if v >= 0: c.append(v)
        k += 1
    return c
cx, cy = centres(phx, w, mx), centres(phy, h, my)
out = []
for y in cy:
    for x in cx:
        xs = [min(w - 1, max(0, int(x) + d)) for d in (-1, 0, 1)]
        ys = [min(h - 1, max(0, int(y) + d)) for d in (-1, 0, 1)]
        ss = sorted((at(a, b) for a in xs for b in ys), key=lambda p: sum(p[:3]))
        p = ss[4]
        a = sum(1 for q in ss if q[3] > 127)
        out.append((p[0], p[1], p[2], 255) if a >= 5 else (0, 0, 0, 0))
W, H = len(cx), len(cy)
data = bytes(v for p in out for v in p)
subprocess.run(['magick', '-size', f'{W}x{H}', '-depth', '8', 'rgba:-'] + ([] if keep else ['-trim', '+repage']) + ['PNG32:' + dst], input=data, check=True)
print(f'{src}: module {mx:.2f}/{my:.2f} @{phx:.2f},{phy:.2f} (fit {rx:.2f}/{ry:.2f}) -> {dst}')
