"""Losslessly choose the smallest PNG for each image (indexed, or RGB/RGBA past 256 colours), when smaller than the input.

Every visible colour including alpha is kept; fully transparent pixels become one colour (their RGB
never shows). The palette's indices at the fewest bits (1, 2, 4 or 8). Tried: palette orders (by use,
by alpha and lightness), row filters (each of the five for all rows, or chosen per row: smallest
signed sum, or smallest deflated row), zlib strategies (default, filtered, run-length), then the
three best again with zopfli when it is installed (.venv); the candidate must decode to exactly the same (normalised)
RGBA bytes before replacing the build artifact. Images with >256 colours are unchanged.
"""
import hashlib
import struct
import subprocess
import sys
import zlib
try:
    import zopfli.zlib # stronger deflate (.venv: pip install zopfli); without it zlib's best
except ImportError:
    zopfli = None
from pathlib import Path

folder = Path(sys.argv[1])
changed = saved = 0
# results kept by the input's bytes (and this tool's VERSION, and whether zopfli ran): an image packed before is
# not packed again; optional (git-ignored), without it every image is packed
CACHE = Path('tmp/png_cache')
VERSION = 2 # raise it whenever a change here packs some image differently (the cache then starts again)
TOOL = f'v{VERSION}' + ('z' if zopfli else '')


def chunk(kind, data):
    return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))


def paeth(a, b, c):
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    return a if pa <= pb and pa <= pc else b if pb <= pc else c


def row_filter(r, prev, ft, bpp):
    if ft == 0:
        return r
    left = lambda row, i: row[i - bpp] if i >= bpp else 0
    if ft == 1:
        return bytes((r[i] - left(r, i)) & 255 for i in range(len(r)))
    if ft == 2:
        return bytes((a - b) & 255 for a, b in zip(r, prev))
    if ft == 3:
        return bytes((r[i] - (left(r, i) + prev[i]) // 2) & 255 for i in range(len(r)))
    return bytes((r[i] - paeth(left(r, i), prev[i], left(prev, i))) & 255 for i in range(len(r)))


def filtered(rows, ft, bpp=1):
    """ft 0-4: one filter for every row; 5: each row's filter with the smallest sum of signed bytes
    (the usual heuristic); 6: each row's filter whose bytes deflate smallest on their own"""
    out, prev = bytearray(), bytes(len(rows[0]))
    for r in rows:
        if ft < 5:
            best, f = row_filter(r, prev, ft, bpp), ft
        else:
            cands = [(row_filter(r, prev, k, bpp), k) for k in range(5)]
            key = (lambda c: sum(v if v < 128 else 256 - v for v in c[0])) if ft == 5 else (lambda c: len(zlib.compress(c[0], 9)))
            best, f = min(cands, key=key)
        out.append(f)
        out += best
        prev = r
    return bytes(out)


def packed(data, w, h, depth):
    """palette indices packed <depth> bits a pixel, rows padded to a byte"""
    if depth == 8:
        return [data[y * w:(y + 1) * w] for y in range(h)]
    per = 8 // depth
    rows = []
    for y in range(h):
        row = bytearray()
        for x in range(0, w, per):
            v = 0
            for i in range(per):
                v = (v << depth) | (data[y * w + x + i] if x + i < w else 0)
            row.append(v)
        rows.append(bytes(row))
    return rows


def rgba(path):
    return subprocess.check_output(['magick', str(path), '-depth', '8', 'RGBA:-'])


def normalised(raw):
    return b''.join(raw[i:i + 4] if raw[i + 3] else b'\0\0\0\0' for i in range(0, len(raw), 4))


for path in sorted(folder.glob('*.png')):
    original = path.read_bytes()
    if original[:8] != b'\x89PNG\r\n\x1a\n':
        raise SystemExit(f'not a PNG: {path}')
    cached = CACHE / (hashlib.sha256(original).hexdigest()[:32] + TOOL + '.png')
    if cached.exists():
        packed_before = cached.read_bytes()
        if len(packed_before) < len(original):
            path.write_bytes(packed_before)
            changed += 1
            saved += len(original) - len(packed_before)
        continue
    w, h = struct.unpack('>II', original[16:24])
    raw = rgba(path)
    if len(raw) != w * h * 4:
        raise SystemExit(f'incorrect RGBA size: {path}')
    raw = normalised(raw)
    px = [raw[i:i + 4] for i in range(0, len(raw), 4)]
    uses = {}
    for c in px:
        uses[c] = uses.get(c, 0) + 1
    best, streams = original, []
    if len(uses) > 256: # truecolour: RGB when every pixel is opaque, else RGBA, each row's filter as above
        opaque = all(c[3] == 255 for c in uses)
        bpp = 3 if opaque else 4
        data = b''.join(c[:bpp] for c in px)
        rows = [data[y * w * bpp:(y + 1) * w * bpp] for y in range(h)]
        head = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2 if opaque else 6, 0, 0, 0))
        for ft in (0, 1, 2, 4, 5):
            rows_f = filtered(rows, ft, bpp)
            candidate = head + chunk(b'IDAT', zlib.compress(rows_f, 9)) + chunk(b'IEND', b'')
            streams.append((len(candidate), head, rows_f))
            if len(candidate) < len(best):
                best = candidate
    for key in (lambda c: -uses[c], lambda c: (c[3] == 255, c[0] * 3 + c[1] * 6 + c[2])) if len(uses) <= 256 else ():
        palette = sorted(uses, key=key)
        ids = {c: i for i, c in enumerate(palette)}
        data = bytes(ids[c] for c in px)
        depth = 1 if len(palette) <= 2 else 2 if len(palette) <= 4 else 4 if len(palette) <= 16 else 8
        rows = packed(data, w, h, depth)
        alphas = bytes(c[3] for c in palette).rstrip(b'\xff')
        head = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, depth, 3, 0, 0, 0))
                + chunk(b'PLTE', b''.join(c[:3] for c in palette)) + (chunk(b'tRNS', alphas) if alphas else b''))
        for ft in range(7) if w * h <= 200000 else (0, 1, 2, 5):
            rows_f = filtered(rows, ft)
            for strategy in (zlib.Z_DEFAULT_STRATEGY, zlib.Z_FILTERED, zlib.Z_RLE):
                z = zlib.compressobj(9, zlib.DEFLATED, 15, 9, strategy)
                candidate = head + chunk(b'IDAT', z.compress(rows_f) + z.flush()) + chunk(b'IEND', b'')
                streams.append((len(candidate), head, rows_f))
                if len(candidate) < len(best):
                    best = candidate
    if zopfli: # the 3 best filterings again with zopfli
        for _, head, rows_f in sorted(streams, key=lambda t: t[0])[:3]:
            candidate = head + chunk(b'IDAT', zopfli.zlib.compress(rows_f, numiterations=15)) + chunk(b'IEND', b'')
            if len(candidate) < len(best):
                best = candidate
    CACHE.mkdir(parents=True, exist_ok=True)
    if best is original:
        cached.write_bytes(original)
        continue
    temp = path.with_suffix('.png.candidate')
    try:
        temp.write_bytes(best)
        if normalised(rgba(temp)) != raw:
            raise SystemExit(f'repacked PNG failed RGBA verification: {path}')
        temp.replace(path)
        cached.write_bytes(best)
    finally:
        temp.unlink(missing_ok=True)
    changed += 1
    saved += len(original) - len(best)
print(f'lossless PNG (zopfli {"on" if zopfli else "OFF"}): {changed} images, {saved} bytes saved')
