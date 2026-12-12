"""Procedural effect sprites (stdlib only): sky gradients, light glows, stars.
Output: art/sprites/fx/*.png. Run: python3 -I art/fx/gen_fx.py"""
import struct, zlib, math, os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sprites', 'fx')
os.makedirs(OUT, exist_ok=True)

def png(name, w, h, px):
    raw = b''.join(b'\x00' + bytes(c for p in px[y*w:(y+1)*w] for c in p) for y in range(h))
    ch = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    open(os.path.join(OUT, name), 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + ch(b'IDAT', zlib.compress(raw, 9)) + ch(b'IEND', b''))

def hexc(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))

def sky(name, stops, h=260, bands=13):
    """Banded (posterized) vertical gradient, 1 px wide strips stretched to 106 texels (shown x2)."""
    w = 106
    px = []
    for y in range(h):
        t = y / (h - 1)
        b = min(bands - 1, int(t * bands))
        tt = b / (bands - 1)
        for i in range(len(stops) - 1):
            p0, c0 = stops[i]; p1, c1 = stops[i + 1]
            if p0 <= tt <= p1:
                k = (tt - p0) / (p1 - p0) if p1 > p0 else 0
                c = tuple(int(c0[j] + (c1[j] - c0[j]) * k) for j in range(3))
                break
        px.extend([c + (255,)] * w)
    png(name, w, h, px)

sky('sky_day.png', [(0, hexc('2F7FD0')), (0.6, hexc('5CBBD8')), (1, hexc('A8E0E8'))])
sky('sky_night.png', [(0, hexc('070B1E')), (0.55, hexc('141F45')), (1, hexc('2A3A6A'))])

def glow(name, r, color, steps=6, peak=200):
    d = r * 2
    px = []
    for y in range(d):
        for x in range(d):
            q = math.hypot(x - r + 0.5, y - r + 0.5) / r
            a = max(0.0, 1 - q) ** 1.6
            lvl = int(a * steps + 0.5)
            px.append(color + (int(peak * lvl / steps),) if lvl else (0, 0, 0, 0))
    png(name, d, d, px)

glow('glow_warm_24.png', 12, hexc('F4BD60'))
glow('glow_warm_40.png', 20, hexc('F4BD60'), peak=150)
glow('glow_moon_48.png', 24, hexc('C8D8FF'), peak=90)
glow('glow_ore_12.png', 6, hexc('7FE8FF'), peak=160)
# tiny star (plus shape) and firefly (2x2 core)
star = [(0,0,0,0)] * 9
for i in (1, 3, 4, 5, 7): star[i] = (255, 250, 220, 255 if i == 4 else 170)
png('star.png', 3, 3, star)
ff = [(0,0,0,0)] * 16
for i in (5, 6, 9, 10): ff[i] = (230, 255, 140, 255)
for i in (1, 2, 4, 7, 8, 11, 13, 14): ff[i] = (230, 255, 140, 90)
png('firefly.png', 4, 4, ff)
print('fx ok')


# chimney smoke puffs (pixel-style soft discs: light top-left, grey bottom-right), three sizes
def puff(name, r):
    d = 2 * r
    px = []
    for y in range(d):
        for x in range(d):
            q = math.hypot(x - r + 0.5, y - r + 0.5) / r
            if q > 1: px.append((0, 0, 0, 0)); continue
            lit = (x + y) < d * 0.8
            c = hexc('F4F4F2') if lit else hexc('C9CDD4')
            px.append(c + (230 if q < 0.75 else 150,))
    png(name, d, d, px)
puff('smoke_s.png', 3); puff('smoke_m.png', 5); puff('smoke_l.png', 7)
print('smoke ok')

# mine crack overlay (v0.4): frames 0 (none) .. 3 (almost broken) side by side, 44 px each;
# 2-px dark strokes (1-px detail smears on the band) with a light edge below-right
def crack_strip(name, size=44):
    paths = [
        [],
        [[(22, 22), (17, 15), (15, 8)], [(22, 22), (29, 26)]],
        [[(22, 22), (17, 15), (15, 8), (10, 4)], [(22, 22), (29, 26), (35, 33)], [(22, 22), (26, 14), (33, 11)],
         [(22, 22), (16, 30)]],
        [[(22, 22), (17, 15), (15, 8), (10, 4)], [(22, 22), (29, 26), (35, 33), (40, 40)], [(22, 22), (26, 14), (33, 11), (39, 5)],
         [(22, 22), (16, 30), (11, 37)], [(17, 15), (8, 17), (4, 23)], [(29, 26), (31, 36)], [(26, 14), (24, 6)]],
    ]
    W = size * len(paths)
    px = [[(0, 0, 0, 0)] * W for _ in range(size)]
    def dot(x, y, c):
        for dx in (0, 1):
            for dy in (0, 1):
                X, Y = x + dx, y + dy
                if 0 <= X < W and 0 <= Y < size: px[Y][X] = c
    for f, segs in enumerate(paths):
        for seg in segs:
            for (x0, y0), (x1, y1) in zip(seg, seg[1:]):
                n = max(abs(x1 - x0), abs(y1 - y0), 1)
                for i in range(n + 1):
                    x = round(x0 + (x1 - x0) * i / n) + f * size; y = round(y0 + (y1 - y0) * i / n)
                    dot(x + 1, y + 1, (235, 228, 210, 150))
        for seg in segs:
            for (x0, y0), (x1, y1) in zip(seg, seg[1:]):
                n = max(abs(x1 - x0), abs(y1 - y0), 1)
                for i in range(n + 1):
                    x = round(x0 + (x1 - x0) * i / n) + f * size; y = round(y0 + (y1 - y0) * i / n)
                    dot(x, y, (26, 20, 16, 235))
    png(name, W, size, [p for row in px for p in row])
crack_strip('crack.png')
print('crack ok')

def arrow(name, w=18, h=26):
    """Pager arrow (v0.6): a cream triangle pointing left with a 2-px dark outline (no 1-px detail)."""
    fill, line = (255, 248, 236, 255), (26, 20, 16, 255)
    px = []
    for y in range(h):
        for x in range(w):
            # triangle: tip at x=0, y=h/2; base at x=w-1
            half = (x + 1) * (h / 2) / w
            d = abs(y + 0.5 - h / 2)
            if d <= half - 2.2 and 2 <= x <= w - 3: px.append(fill)
            elif d <= half: px.append(line)
            else: px.append((0, 0, 0, 0))
    png(name, w, h, px)
arrow('arrow_l.png')
print('arrow ok')
