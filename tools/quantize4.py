"""Can this image go to 16 colours (I4, half the bytes of I8) without a visible change? (ADR 0008)
A plain 16-colour quantizer keeps the big areas and drops the small accents (a gem, a flower, a
collar). This one works on the image's own colours (<= 255 after the I8 step), in CIE Lab, and
weighs each colour by the square root of its pixel count, so that a small accent counts nearly as
much as a big area. It then checks the worst colour error over every pixel.
usage: python3 -I tools/quantize4.py <in.png> <out.png> [max_dE=8]
  writes out.png (16 colours) and exits 0 when the image passes, else exits 1 and writes nothing.
  prints: "<name> pass|fail max_dE=<worst> p999=<99.9th percentile>" """
import math, os, subprocess, sys

src, dst = sys.argv[1], sys.argv[2]
LIMIT = float(sys.argv[3]) if len(sys.argv) > 3 else 8.0
K = 16


def run(*a):
    return subprocess.run(a, check=True, capture_output=True).stdout


W, H = map(int, run('magick', 'identify', '-format', '%w %h', src).split())
raw = run('magick', src, '-depth', '8', 'rgba:-')
px = [raw[i:i + 4] for i in range(0, len(raw), 4)]
hist = {}
for p in px:
    hist[p] = hist.get(p, 0) + 1
alphas = {p[3] for p in hist}
name = os.path.basename(src)
if not alphas <= {0, 255}:
    print(f'{name} fail partial-alpha')
    sys.exit(1)


def lab(c):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = lin(c[0]), lin(c[1]), lin(c[2])
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))


opaque = [c for c in hist if c[3] == 255]
slots = K - (1 if 0 in alphas else 0)
if len(opaque) <= slots:
    pal = opaque
else:
    L = {c: lab(c) for c in opaque}
    d2 = lambda a, b: (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2
    best = None
    for power in (0.5, 0.25, 0.0):  # how much big areas count: sqrt, fourth root, not at all
      w = {c: hist[c] ** power for c in opaque}
      # farthest-point start (every distinct hue gets a seed), then weighted k-means in Lab
      cent = [L[max(opaque, key=lambda c: hist[c])]]
      while len(cent) < slots:
          cent.append(L[max(opaque, key=lambda c: min(d2(L[c], m) for m in cent))])
      for _ in range(30):
          groups = [[] for _ in cent]
          for c in opaque:
              groups[min(range(len(cent)), key=lambda i: d2(L[c], cent[i]))].append(c)
          new = []
          for g, m in zip(groups, cent):
              if not g:
                  new.append(m)
                  continue
              s = sum(w[c] for c in g)
              new.append(tuple(sum(w[c] * L[c][k] for c in g) / s for k in range(3)))
          if new == cent:
              break
          cent = new
      # each palette entry: the real colour of its group nearest the centre (no invented colours)
      pal = []
      for g, m in zip(groups, cent):
          if g:
              pal.append(min(g, key=lambda c: d2(L[c], m)))
      LP = [lab(p) for p in pal]
      worst_c = max(min(math.sqrt(d2(L[c], q)) for q in LP) for c in opaque)
      if best is None or worst_c < best[0]:
          best = (worst_c, pal, LP)
    _, pal, LP = best

mapping = {}
errs = []
for c, n in hist.items():
    if c[3] == 0:
        mapping[c] = bytes(4)
        continue
    if len(opaque) <= slots:
        mapping[c] = c
        e = 0.0
    else:
        i = min(range(len(pal)), key=lambda i: d2(L[c], LP[i]))
        mapping[c] = pal[i]
        e = math.sqrt(d2(L[c], LP[i]))
    errs.append((e, n))
errs.sort()
worst = errs[-1][0] if errs else 0.0
total = sum(n for _, n in errs)
acc, p999 = 0, 0.0
for e, n in errs:
    acc += n
    if acc >= 0.999 * total:
        p999 = e
        break
ok = worst <= LIMIT
print(f'{name} {"pass" if ok else "fail"} max_dE={worst:.1f} p999={p999:.1f}')
if ok:
    out = b''.join(mapping[p] for p in px)
    subprocess.run(['magick', '-size', f'{W}x{H}', '-depth', '8', 'rgba:-', 'PNG32:' + dst], input=out, check=True)
sys.exit(0 if ok else 1)
