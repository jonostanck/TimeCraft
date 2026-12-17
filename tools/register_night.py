"""Lay a night picture's shapes onto its day picture's, row by row: a model's night redraw comes out a few px
lower or higher here and there (often more towards the bottom). For each band of rows the vertical shift
that makes the two pictures' edges agree best (within +-R px) is found; the shifts are smoothed and each row
of the night picture is taken from where its content lies (nearest row: the pixel look kept).
usage: python3 -I tools/register_night.py <night.png> <day.png> <out.png> [R=4]  -> prints the shifts by band"""
import subprocess, sys

night, day, out = sys.argv[1:4]
R = int(sys.argv[4]) if len(sys.argv) > 4 else 4
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', day], text=True).split())
def edges(p):
    return subprocess.check_output(['magick', p, '-background', 'black', '-flatten', '-colorspace', 'gray',
                                    '-normalize', '-edge', '1', '-depth', '8', 'gray:-'])
ed, en = edges(day), edges(night)
BAND = 16
marks = [] # (band centre row, shift)
for y0 in range(R, h - BAND - R, BAND // 2):
    d = ed[y0 * w:(y0 + BAND) * w]
    if sum(d) < len(d) * 6: continue # (nearly) empty band: no say
    scores = sorted((sum(abs(a - b) for a, b in zip(d, en[(y0 + s) * w:(y0 + s + BAND) * w])), abs(s), s) for s in range(-R, R + 1))
    marks.append((y0 + BAND // 2, scores[0][2]))
if not marks:
    raise SystemExit(f'{day}: nothing to match')
smooth = [(y, sorted(m[1] for m in marks[max(0, i - 2):i + 3])[len(marks[max(0, i - 2):i + 3]) // 2]) for i, (y, _) in enumerate(marks)]
def shift(y): # the smoothed shift at row y: straight between band centres, flat past the ends
    if y <= smooth[0][0]: return smooth[0][1]
    for (y1, s1), (y2, s2) in zip(smooth, smooth[1:]):
        if y <= y2: return s1 + (s2 - s1) * (y - y1) / (y2 - y1)
    return smooth[-1][1]
raw = subprocess.check_output(['magick', night, '-depth', '8', 'RGBA:-'])
o = bytearray(len(raw))
for y in range(h):
    sy = round(y + shift(y))
    if 0 <= sy < h:
        o[4 * y * w:4 * (y + 1) * w] = raw[4 * sy * w:4 * (sy + 1) * w]
subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'RGBA:-', f'PNG32:{out}'], input=bytes(o), check=True)
print(f'{out}: shifts', ' '.join(f'{y}:{s:+g}' for y, s in smooth))
