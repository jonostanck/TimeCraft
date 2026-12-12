"""Cut the full-set grid sheets (art/source/v06/<sheet>_0.png + <sheet>.json) into sprites at their
native pixel grid. Each cell's subject is sampled back to big square pixels: the most common
colour in each grid cell, so there is no blur. The build doubles them (2-px strokes; 1-px detail
smears on the band).
- The grid size per group is fixed below as the longest side in pixels.
- Animation frames and pet pairs share the scale of their first frame.
- A later sheet wins for the same id (itemfix_*, eggs_* replace the first drawings).
Writes art/sprites/v06/<group>/<id>.png.
usage: python3 -I tools/cut_grid.py [sheet ...]"""
import glob, json, os, subprocess, sys

SRC, OUT = 'art/source/v06', 'art/sprites/v06'
# group: (longest side of the subject in pixels, 'h' = height instead of longest side)
GROUP = {'items': (21, None), 'itemfix': (21, None), 'eggs': (21, None), 'icons': (21, None),
         'fx': (18, None), 'pets': (18, 'h'), 'mobs': (26, 'h'), 'outfits': (65, 'h')}
DIR = {'itemfix': 'items', 'eggs': 'items'}


def run(*a, **k): return subprocess.run(a, check=True, capture_output=True, **k).stdout


# sheets the AI drew on a regular grid other than the asked one, where loose particles between
# frames confuse the shape finder: (cols, rows) as drawn
LAYOUT = {'fx_03': (8, 3)}


def cells_of_grid(sheet):
    meta = json.load(open(f'{SRC}/{sheet}.json'))
    if sheet in LAYOUT: meta['cols'], meta['rows'] = LAYOUT[sheet]
    png = f'{SRC}/{sheet}_0.png'
    W, H = map(int, run('magick', 'identify', '-format', '%w %h', png, text=True).split())
    raw = run('magick', png, '-alpha', 'off', 'rgb:-')
    key = lambda q: q[0] > 150 and q[2] > 150 and q[1] < 110 and abs(q[0] - q[2]) < 90
    cw, ch = W / meta['cols'], H / meta['rows']
    for n, cid in enumerate(meta['ids']):
        cx0, cy0 = int((n % meta['cols']) * cw), int((n // meta['cols']) * ch)
        cx1, cy1 = int(cx0 + cw), int(cy0 + ch)
        # search a margin into the neighbours: the AI does not always keep a drawing in its cell
        mx, my = int(cw * 0.18), int(ch * 0.18)
        sx0, sy0, sx1, sy1 = max(0, cx0 - mx), max(0, cy0 - my), min(W, cx1 + mx), min(H, cy1 + my)
        pts = []
        for y in range(sy0, sy1):
            for x in range(sx0, sx1):
                i = 3 * (y * W + x)
                if not key(raw[i:i + 3]): pts.append((x, y))
        if len(pts) < 200:
            print('  empty cell', sheet, cid); continue

        # the subject: the run of columns / rows (small gaps allowed) holding the most pixels
        # whose middle lies in this cell (drops noise and the neighbours' drawings)
        def span(vals, lo, hi, c0, c1):
            cnt = [0] * (hi - lo)
            for v in vals: cnt[v - lo] += 1
            runs, start, gap = [], None, 0
            for i, c in enumerate(cnt + [0] * 9):
                if c >= 3:
                    if start is None: start = i
                    gap, end = 0, i + 1
                elif start is not None:
                    gap += 1
                    if gap > 8: runs.append((start, end)); start = None
            best = max((r for r in runs if c0 <= lo + (r[0] + r[1]) // 2 < c1),
                       key=lambda r: sum(cnt[r[0]:r[1]]), default=(c0 - lo, c1 - lo))
            return lo + best[0], lo + best[1]
        bx0, bx1 = span([p[0] for p in pts if cy0 <= p[1] < cy1], sx0, sx1, cx0, cx1)
        by0, by1 = span([p[1] for p in pts if bx0 <= p[0] < bx1], sy0, sy1, cy0, cy1)
        box = (bx0, by0, bx1, by1)
        yield cid, box, raw, W, key


def cells_of_rows(sheet):
    """LAYOUT sheets: the drawn rows (horizontal bands holding ink), each split into equal slots
    across its own drawn width, one slot per drawing (LAYOUT cols a row, the last row the rest)"""
    meta = json.load(open(f'{SRC}/{sheet}.json'))
    cols = LAYOUT[sheet][0]
    png = f'{SRC}/{sheet}_0.png'
    W, H = map(int, run('magick', 'identify', '-format', '%w %h', png, text=True).split())
    raw = run('magick', png, '-alpha', 'off', 'rgb:-')
    key = lambda q: q[0] > 150 and q[2] > 150 and q[1] < 110 and abs(q[0] - q[2]) < 90
    ink = lambda x, y: not key(raw[3 * (y * W + x):3 * (y * W + x) + 3])
    rows_ink = [sum(1 for x in range(0, W, 2) if ink(x, y)) for y in range(H)]
    bands, start = [], None
    for y, n in enumerate(rows_ink + [0]):
        if n >= 2 and start is None: start = y
        if n < 2 and start is not None:
            if y - start > 20: bands.append((start, y))
            start = None
    # join bands closer than 12 px (particles above a drawing)
    merged = [list(bands[0])]
    for b in bands[1:]:
        if b[0] - merged[-1][1] < 12: merged[-1][1] = b[1]
        else: merged.append(list(b))
    ids = list(meta['ids'])
    for y0, y1 in merged:
        n = min(cols, len(ids))
        if n == 0: break
        xs = [x for x in range(W) if any(ink(x, y) for y in range(y0, y1, 2))]
        x0, x1 = min(xs), max(xs) + 1
        sw = (x1 - x0) / n
        for k in range(n):
            a, b = int(x0 + k * sw), int(x0 + (k + 1) * sw)
            cx = [x for x in range(a, b) if any(ink(x, y) for y in range(y0, y1, 2))]
            yield ids.pop(0), (min(cx), y0, max(cx) + 1, y1), raw, W, key
    if ids: print(f'  {sheet}: no drawing for', ids)


def cells_of(sheet):
    """the drawings as the AI laid them out: connected shapes (parts closer than ~12 px merge),
    grouped into rows by their vertical position, row-major, matched in order to the sheet's ids.
    The AI does not always keep the asked grid (eggs_01: 5 rows instead of 6), so cutting by the
    asked cells would slice drawings. Falls back to the cells when the count does not match."""
    if sheet in LAYOUT:
        yield from cells_of_rows(sheet); return
    meta = json.load(open(f'{SRC}/{sheet}.json'))
    png = f'{SRC}/{sheet}_0.png'
    W, H = map(int, run('magick', 'identify', '-format', '%w %h', png, text=True).split())
    raw = run('magick', png, '-alpha', 'off', 'rgb:-')
    key = lambda q: q[0] > 150 and q[2] > 150 and q[1] < 110 and abs(q[0] - q[2]) < 90
    B = 4  # coarse blocks
    cw, ch = W // B, H // B
    fg = bytearray(cw * ch)
    for by in range(ch):
        for bx in range(cw):
            n = 0
            for y in range(by * B, by * B + B):
                for x in range(bx * B, bx * B + B):
                    i = 3 * (y * W + x)
                    if not key(raw[i:i + 3]): n += 1
            if n >= 4: fg[by * cw + bx] = 1
    # merge parts closer than R blocks; R is tried around 3 until the count matches the ids
    for R in (3, 2, 4, 1, 5, 6, 8):
        lab = [0] * (cw * ch)
        comps = []
        for start in range(cw * ch):
            if not fg[start] or lab[start]: continue
            k = len(comps) + 1
            stack, box, cnt = [start], [cw, ch, 0, 0], 0
            lab[start] = k
            while stack:
                c = stack.pop(); x, y = c % cw, c // cw; cnt += 1
                box = [min(box[0], x), min(box[1], y), max(box[2], x + 1), max(box[3], y + 1)]
                for yy in range(max(0, y - R), min(ch, y + R + 1)):
                    for xx in range(max(0, x - R), min(cw, x + R + 1)):
                        j = yy * cw + xx
                        if fg[j] and not lab[j]: lab[j] = k; stack.append(j)
            # one block of margin: blocks with only a few edge pixels are not in the mask
            comps.append((cnt, [max(0, box[0] * B - B), max(0, box[1] * B - B), min(W, box[2] * B + B), min(H, box[3] * B + B)]))
        big = max(c[0] for c in comps)
        comps = [c for c in comps if c[0] >= big * 0.04]
        # small loose parts (sparks, crumbs, food) belong to the nearest drawing
        med = sorted(c[0] for c in comps)[len(comps) // 2]
        main = [list(c) for c in comps if c[0] >= med * 0.3]
        for c in comps:
            if c[0] >= med * 0.3: continue
            b = c[1]
            def dist(m):
                mb = m[1]
                return max(0, mb[0] - b[2], b[0] - mb[2]) + max(0, mb[1] - b[3], b[1] - mb[3])
            m = min(main, key=dist)
            mb = m[1]
            m[1] = [min(mb[0], b[0]), min(mb[1], b[1]), max(mb[2], b[2]), max(mb[3], b[3])]
        merged = [m[1] for m in main]
        plain = [c[1] for c in comps]
        comps = plain if len(plain) == len(meta['ids']) else merged
        if len(comps) == len(meta['ids']): break

    # rows: sorted by centre y, a new row when the centre jumps by more than half a median height
    comps.sort(key=lambda b: (b[1] + b[3]) / 2)
    hs = sorted(b[3] - b[1] for b in comps); mh = hs[len(hs) // 2]
    rows, cur = [], [comps[0]]
    for b in comps[1:]:
        if (b[1] + b[3]) / 2 - (cur[-1][1] + cur[-1][3]) / 2 > mh * 0.5: rows.append(cur); cur = [b]
        else: cur.append(b)
    rows.append(cur)
    order = [b for r in rows for b in sorted(r, key=lambda b: b[0])]
    if len(order) != len(meta['ids']):
        print(f'  {sheet}: {len(order)} drawings for {len(meta["ids"])} ids - cutting by the grid cells')
        yield from cells_of_grid(sheet); return
    for cid, b in zip(meta['ids'], order):
        yield cid, tuple(b), raw, W, key


def sample(box, raw, W, key, px):
    x0, y0, x1, y1 = box
    cols, rows = max(1, round((x1 - x0) / px)), max(1, round((y1 - y0) / px))
    sx, sy = (x1 - x0) / cols, (y1 - y0) / rows
    buf = bytearray(cols * rows * 4)
    for r in range(rows):
        for c in range(cols):
            bins, n = {}, 0
            for y in range(int(y0 + r * sy), int(y0 + (r + 1) * sy)):
                for x in range(int(x0 + c * sx), int(x0 + (c + 1) * sx)):
                    n += 1
                    q = raw[3 * (y * W + x):3 * (y * W + x) + 3]
                    if key(q): continue
                    k = (q[0] >> 4, q[1] >> 4, q[2] >> 4)
                    e = bins.setdefault(k, [0, 0, 0, 0]); e[0] += 1; e[1] += q[0]; e[2] += q[1]; e[3] += q[2]
            op = sum(e[0] for e in bins.values())
            if not n or op * 2 < n: continue
            e = max(bins.values(), key=lambda e: e[0])
            j = 4 * (r * cols + c)
            buf[j:j + 4] = bytes((e[1] // e[0], e[2] // e[0], e[3] // e[0], 255))
    return cols, rows, buf


def grid_of(png):
    """the AI's pixel size: the period of colour edges along rows (strongest between 3 and 6.5 px)"""
    import math
    W, H = map(int, run('magick', 'identify', '-format', '%w %h', png, text=True).split())
    b = run('magick', png, '-alpha', 'off', 'rgb:-')
    mag = lambda i: b[i] > 180 and b[i + 2] > 180 and b[i + 1] < 90
    ex = []
    for y in range(0, H, 3):
        for x in range(W - 1):
            i, j = 3 * (y * W + x), 3 * (y * W + x + 1)
            if mag(i) or mag(j): continue
            if abs(b[i] - b[j]) + abs(b[i + 1] - b[j + 1]) + abs(b[i + 2] - b[j + 2]) > 60: ex.append(x + 1)
    best = max((math.hypot(sum(math.cos(2 * math.pi * e / k) for e in ex), sum(math.sin(2 * math.pi * e / k) for e in ex)), k)
               for k in [k10 / 20 for k10 in range(60, 131)])
    return best[1]


sheets = sys.argv[1:] or sorted(os.path.basename(p)[:-5] for p in glob.glob(f'{SRC}/*.json')
                                if os.path.exists(p[:-5] + '_0.png'))
# fixes last so they win
sheets.sort(key=lambda s: (s.startswith(('itemfix', 'eggs')), s))
for sheet in sheets:
    group = sheet.rsplit('_', 1)[0]
    if group not in GROUP: continue
    size, mode = GROUP[group]
    out = f'{OUT}/{DIR.get(group, group)}'
    os.makedirs(out, exist_ok=True)
    cells = list(cells_of(sheet))
    def base_of(cid):
        if group == 'mobs' and cid.endswith('_portrait'): return cid  # portraits: own scale
        return cid.rsplit('_', 1)[0] if group in ('fx', 'pets', 'mobs') else cid
    # one pixel size for the whole sheet: the pixel grid the AI drew it on (1 drawn pixel = 1
    # sprite pixel, so no detail is lost; display size is chosen where the sprite is used)
    px = grid_of(f'{SRC}/{sheet}_0.png')
    px_of = {base_of(c[0]): px for c in cells}
    print(sheet, 'grid', px)
    n = 0
    for cid, box, raw, W, key in cells:
        cols, rows, buf = sample(box, raw, W, key, px_of[base_of(cid)])
        # I8 palette for the band: at most 255 colours, no dithering
        subprocess.run(['magick', '-size', f'{cols}x{rows}', '-depth', '8', 'rgba:-', '+dither', '-colors', '255',
                        'PNG32:' + f'{out}/{cid}.png'],
                       input=bytes(buf), check=True)
        n += 1
    print(sheet, n)
