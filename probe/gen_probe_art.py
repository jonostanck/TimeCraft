"""Generate the probe's test images (stdlib only). Throwaway: real art comes from the asset pipeline."""
import struct, zlib, math, os, sys
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'src')
os.makedirs(OUT, exist_ok=True)

def png(name, w, h, px):
    raw = b''.join(b'\x00' + bytes(c for p in px[y*w:(y+1)*w] for c in p) for y in range(h))
    chunk = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    data = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) \
        + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b'')
    open(os.path.join(OUT, name), 'wb').write(data)

T = (0, 0, 0, 0)
def hexc(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)

# 16x16 grass block, front-facing
G1, G2, G3 = hexc('8AC653'), hexc('609B43'), hexc('3F6B2E')
D1, D2, D3 = hexc('9A6A45'), hexc('795338'), hexc('573A26')
grass = []
for y in range(16):
    for x in range(16):
        n = (x * 7 + y * 13 + x * y) % 5
        if y < 4 or (y == 4 and x % 3 != 1) or (y == 5 and x % 5 == 2):
            c = G1 if n == 0 else (G3 if n == 4 else G2)
        else:
            c = D1 if n == 0 else (D3 if n >= 3 else D2)
        grass.append(c)
png('grass.png', 16, 16, grass)

# 4-frame 16x16 strip: a bouncing emerald (frames side by side)
E1, E2, E3 = hexc('B6F5C8'), hexc('36C878'), hexc('1E7A45')
strip = [T] * (64 * 16)
for f, dy in enumerate((0, -1, -2, -1)):
    for y in range(16):
        for x in range(16):
            cx, cy = 7.5, 8.5 + dy
            if abs(x - cx) / 4.5 + abs(y - cy) / 7 <= 1:
                c = E2
                if x < cx and y < cy: c = E1
                if x > cx + 1 and y > cy: c = E3
                strip[y * 64 + f * 16 + x] = c
png('emerald_strip.png', 64, 16, strip)

# 48x48 warm glow with palette alpha (8 alpha steps)
glow = []
for y in range(48):
    for x in range(48):
        d = math.hypot(x - 23.5, y - 23.5) / 24
        a = max(0, 1 - d) ** 2
        glow.append((244, 189, 96, int(round(a * 7)) * 30) if a > 0.02 else T)
png('glow.png', 48, 48, glow)

# torch 16x16
torch = [T] * 256
for y in range(6, 16):
    for x in (7, 8): torch[y * 16 + x] = hexc('78543C')
for y, row in enumerate(['......####......', '.....#YYYY#.....', '.....#YWWY#.....', '......#YY#......', '.......##.......']):
    for x, ch in enumerate(row):
        torch[(y + 1) * 16 + x] = {'#': hexc('E07A1F'), 'Y': hexc('F4BD60'), 'W': hexc('FFF3C4')}.get(ch, torch[(y + 1) * 16 + x])
png('torch.png', 16, 16, torch)

# night sky 212x520 with gradient bands (dithered) and stars
sky = []
top, bot = (12, 18, 40), (35, 52, 92)
for y in range(520):
    t = y / 519
    band = min(7, int(t * 8 + ((y % 2) * 0.5 if (y // 4) % 2 else 0)))
    c = tuple(int(top[i] + (bot[i] - top[i]) * band / 7) for i in range(3)) + (255,)
    for x in range(212):
        s = (x * 73856093 ^ y * 19349663) % 997
        sky.append((255, 255, 230, 255) if s < 2 and y < 300 else c)
png('sky.png', 212, 520, sky)

# far mountains layer 424x96 (wraps), transparent above the ridge
def ridge(x, a, b, c): return a + b * math.sin(x / c) + 6 * math.sin(x / 7.3)
far = []
for y in range(96):
    for x in range(424):
        h = ridge(x * 2 * math.pi / 424 * 12, 40, 18, 1.0)
        far.append(hexc('2B3A63') if y > 96 - h else T)
png('mountains_far.png', 424, 96, far)
near = []
for y in range(64):
    for x in range(424):
        h = 30 + 14 * math.sin(x / 424 * 2 * math.pi * 3) + (6 if (x // 8) % 3 == 0 else 0)
        near.append((hexc('1E3B2C') if (x // 8) % 2 else hexc('24452F')) if y > 64 - h else T)
png('trees_near.png', 424, 64, near)
print('ok')
