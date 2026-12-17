"""A vertical sky gradient as a narrow strip for the band's 16-bit (RGB565) screen; the face repeats
it across the screen. The colour runs through the stops on a smooth monotone curve (straight
segments kink at every stop, which the eye sees as lines: Mach bands), ordered-dithered (Bayer 8x8)
to RGB565 levels: the face renders at 16 bits and nothing smooths it (owner's on-band A/B test).
Nothing may be blended over the strip: each blend is rounded to 16 bits per channel, which breaks
the dither into bands and hue drifts (so the night sky has no veil, it is drawn dark).
usage: python3 -I tools/sky_strip.py <out.png> <width> <height> <stops: f,RRGGBB,f,RRGGBB,...>"""
import subprocess, sys

out, w, h = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
parts = sys.argv[4].split(',')
stops = [(float(parts[i]), int(parts[i + 1], 16)) for i in range(0, len(parts), 2)]
BAYER = [ # 8x8 ordered-dither thresholds
    [0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38],
    [60, 28, 52, 20, 62, 30, 54, 22], [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
    [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]]

def channel(sh): # monotone cubic (Fritsch-Carlson) through one channel of the stops
    xs, ys = [f for f, _ in stops], [(c >> sh) & 255 for _, c in stops]
    d = [(ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i]) for i in range(len(xs) - 1)]
    m = [d[0]] + [0 if d[i - 1] * d[i] <= 0 else 2 / (1 / d[i - 1] + 1 / d[i]) for i in range(1, len(d))] + [d[-1]]
    def at(f):
        k = max(i for i in range(len(xs) - 1) if xs[i] <= f or i == 0)
        hk, t = xs[k + 1] - xs[k], (f - xs[k]) / (xs[k + 1] - xs[k])
        return ((2 * t**3 - 3 * t**2 + 1) * ys[k] + (t**3 - 2 * t**2 + t) * hk * m[k]
                + (-2 * t**3 + 3 * t**2) * ys[k + 1] + (t**3 - t**2) * hk * m[k + 1])
    return at
CHANNELS = [(channel(sh), top) for sh, top in ((16, 31), (8, 63), (0, 31))]

data = bytearray()
for y in range(h):
    for x in range(w):
        d = (BAYER[y % 8][x % 8] + 0.5) / 64
        for c, top in CHANNELS:
            q = min(top, int(max(0, min(255, c(y / (h - 1)))) / 255 * top + d)) # dithered RGB565 level
            data.append(round(q * 255 / top))
subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'RGB:-', 'PNG24:' + out], input=bytes(data), check=True)
