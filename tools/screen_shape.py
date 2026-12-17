"""The band's screen is a pill (measured on the owner's photo, 2026-12-17): the full width only between
y 100 and 420, above and below half-ellipses 100 px high (x radius 106). Fails when a game screen draws
something (image or filled box, by its box) into the cut-off corners, more than TOL px.
Only what lies over the game screen's own background (the last full-screen box) is checked.
usage: python3 -I tools/screen_shape.py <assets.lua> <dump.txt>...   (tests/face_render.lua dumps)"""
import re, subprocess, sys

W, H, RY, TOL = 212, 520, 100, 3


def edge(y):  # first visible x at row y (and W - edge the last)
    dy = max(0, RY - y, y - (H - RY))
    return 0 if dy == 0 else W / 2 - W / 2 * max(0, 1 - (dy / RY) ** 2) ** 0.5


size = {n: (int(w), int(h)) for n, w, h in re.findall(r"^\s*(\w+) = \{ (\d+), (\d+)", open(sys.argv[1]).read(), re.M)}
bad, ink = [], {}
pngs = sys.argv[1].rsplit('/', 2)[0] + '/png/'  # <build>/gen/assets.lua -> <build>/png/
for f in sys.argv[2:]:
    lines = open(f).read().splitlines()
    top = max([i for i, l in enumerate(lines) if l.startswith(f'rect 0 0 {W} {H} ')] or [0])
    for line in lines[top + 1:]:
        p = line.split()
        if p[0] == 'rect':
            x, y, w, h = map(int, p[1:5])
            if (x, y, w, h) == (0, 0, W, H) or int(p[6]) == 0:
                continue
            name = f'box {w}x{h}'
        else:
            x, y, name = int(p[1]), int(p[2]), p[3].rsplit('/', 1)[-1]
            w, h = size.get(name[:-4], (0, 0))
        c = list(map(int, p[-4:] if p[0] == 'rect' else p[5:9]))
        if p[0] == 'img' and c[0] <= x and c[1] <= y and c[2] >= x + w and c[3] >= y + h:  # whole: its pixels
            if name not in ink:
                g = subprocess.run(['magick', 'identify', '-format', '%@', pngs + name], capture_output=True, text=True).stdout
                ink[name] = tuple(map(int, re.findall(r'\d+', g))) if g else (w, h, 0, 0)
            tw, th, tx, ty = ink[name]
            x, y, w, h = x + tx, y + ty, tw, th
        x0, y0, x1, y1 = max(x, c[0]), max(y, c[1]), min(x + w, c[2]), min(y + h, c[3])
        if x1 <= x0 or y1 <= y0:
            continue
        for cx, cy in ((x0, y0), (x1 - 1, y0), (x0, y1 - 1), (x1 - 1, y1 - 1)):
            e = edge(cy)
            if cx < e - TOL or cx > W - 1 - e + TOL:
                bad.append(f'{f.rsplit("/", 1)[-1]}: {name} at {x0},{y0}-{x1},{y1} reaches the cut-off corner')
                break
if bad:
    sys.exit('\n'.join(sorted(set(bad))))
print(f'screen shape OK ({len(sys.argv) - 2} screens)')
