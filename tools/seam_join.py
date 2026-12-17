"""Join a picture's middle into its extension along the least visible cut.

usage: seam_join.py <ext.png> <middle.png> <x0> <x1> <band> <grid> <out.png>

Both pictures are the same size. Columns x0..x1 of <middle.png> are kept, the rest comes from
<ext.png>; inside each band (band px wide, just inside x0 and x1) the cut runs down the path where
the two pictures differ least (dynamic programming over the grid-px cells, so the cut follows the
pixel grid), e.g. through foliage both have or the background both have, never across a trunk.
"""
import subprocess
import sys


def load(path, w, h):
    raw = subprocess.check_output(['magick', path, '-alpha', 'off', '-sample', f'{w}x{h}!', '-depth', '8', 'rgb:-'])
    return [raw[i * w * 3:(i + 1) * w * 3] for i in range(h)]


def seam(a, b, c0, c1, h):
    """The column (per row) of the cheapest top-to-bottom path in columns c0..c1-1."""
    def cost(y, x):
        p, q = a[y][x * 3:x * 3 + 3], b[y][x * 3:x * 3 + 3]
        return sum(abs(p[i] - q[i]) for i in range(3))
    n = c1 - c0
    acc = [[cost(0, c0 + i) for i in range(n)]]
    back = []
    for y in range(1, h):
        row, br = [], []
        for i in range(n):
            j = min((k for k in (i - 1, i, i + 1) if 0 <= k < n), key=lambda k: acc[-1][k])
            row.append(acc[-1][j] + cost(y, c0 + i))
            br.append(j)
        acc.append(row)
        back.append(br)
    i = min(range(n), key=lambda k: acc[-1][k])
    path = [i]
    for br in reversed(back):
        i = br[i]
        path.append(i)
    return [c0 + i for i in reversed(path)]


def main():
    ext, mid, x0, x1, band, grid, out = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:7]), sys.argv[7]
    W, H = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', ext], text=True).split())
    w, h = W // grid, H // grid
    a, b = load(ext, w, h), load(mid, w, h)
    left = seam(a, b, x0 // grid, (x0 + band) // grid, h)
    right = seam(a, b, (x1 - band) // grid, x1 // grid, h)
    rects = ' '.join(f"rectangle {l * grid},{y * grid} {r * grid + grid - 1},{y * grid + grid - 1}"
                     for y, (l, r) in enumerate(zip(left, right)))
    subprocess.check_call(['magick', '-size', f'{W}x{H}', 'xc:black', '-fill', 'white', '-draw', rects, out + '.mask.png'])
    subprocess.check_call(['magick', ext, mid, out + '.mask.png', '-compose', 'over', '-composite', out])
    subprocess.check_call(['rm', out + '.mask.png'])


main()
