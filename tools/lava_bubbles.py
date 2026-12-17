"""Bubbling lava: 4 frames of small bright bubbles on a lava glow picture (its opaque pixels), the
strip of the glow's bounding box. Two sets of bubbles take turns: one swells (1 px, then 2x2), pops
(a ring of 4 px) and is gone, the other half a cycle later; their places fixed (seeded).
usage: python3 -I tools/lava_bubbles.py <glow.png> <out.png> <count> [<x0>-<x1>: columns left out] [pixel size]
  -> prints the box's x y"""
import random, subprocess, sys

src, out, count = sys.argv[1], sys.argv[2], int(sys.argv[3])
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', src], text=True).split())
raw = subprocess.check_output(['magick', src, '-depth', '8', 'RGBA:-'])
skip = range(*map(int, sys.argv[4].split('-'))) if len(sys.argv) > 4 else () # columns left out (a lava fall)
s = int(sys.argv[5]) if len(sys.argv) > 5 else 1 # the bubbles' pixel size
lava = [(x, y) for y in range(1, h - 2) for x in range(1, w - 2)
        if x not in skip and all(raw[((y + j) * w + x + i) * 4 + 3] > 128 for i in (0, 1) for j in (0, 1))]
x0, y0 = min(p[0] for p in lava) - 2 * s, min(p[1] for p in lava) - 2 * s
bw, bh = max(p[0] for p in lava) - x0 + 4 * s, max(p[1] for p in lava) - y0 + 4 * s
random.seed(7)
spots = random.sample(lava, min(count, len(lava)))
core, ring = (255, 246, 170, 255), (255, 200, 60, 255)
shapes = [[((0, 0), core)], [((0, 0), core), ((1, 0), core), ((0, 1), core), ((1, 1), core)],
          [((-1, 0), ring), ((2, 1), ring), ((1, -1), ring), ((0, 2), ring)], []]
strip = bytearray(4 * bw * bh * 4)
for k in range(4):
    for i, (x, y) in enumerate(spots):
        for (dx, dy), c in shapes[(k + 2 * (i % 2)) % 4]:
            for sx in range(s):
                for sy in range(s):
                    px, py = x - x0 + dx * s + sx, y - y0 + dy * s + sy
                    if 0 <= px < bw and 0 <= py < bh:
                        o = (py * 4 * bw + k * bw + px) * 4
                        strip[o:o + 4] = bytes(c)
subprocess.run(['magick', '-size', f'{4 * bw}x{bh}', '-depth', '8', 'RGBA:-', 'PNG32:' + out], input=bytes(strip), check=True)
print(x0, y0)
