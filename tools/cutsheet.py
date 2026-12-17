"""Cut an AI sprite sheet (sprites on flat magenta) into native-resolution sprites.
Sprites are found as connected blobs (after a small dilation, so glints and motion marks stay with
their sprite), taken in reading order, keyed, box-downscaled by a common sheet scale (so relative
sizes stay as drawn), alpha-binarized and cleaned of magenta fringe (--clear: a sheet drawn on transparency,
nothing keyed: its pinks and violets kept). Needs ImageMagick.
usage: python3 -I tools/cutsheet.py <sheet.png> <out_dir> <scale> <name,name,...>
         [--dilate N] [--min-area N] [--scale-of name=S,...] [--skip name,...] [--clear 1]"""
import os, re, subprocess, sys

def run(*a): return subprocess.run(a, capture_output=True, check=True, text=True).stdout

sheet, out, scale, names = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4].split(',')
opts = dict(zip(sys.argv[5::2], sys.argv[6::2]))
dilate, min_area = int(opts.get('--dilate', 10)), int(opts.get('--min-area', 600))
per = {k: float(v) for k, v in (p.split('=') for p in opts.get('--scale-of', '').split(',') if p)}
os.makedirs(out, exist_ok=True)
tmp = os.path.join(out, '_keyed.png')
clear = opts.get('--clear') == '1'
run('magick', sheet, '-alpha', 'set', *([] if clear else ['-fuzz', '24%', '-transparent', '#FF00FF']), tmp)
cc = run('magick', tmp, '-alpha', 'extract', '-threshold', '50%', '-morphology', 'Dilate', f'Disk:{dilate}',
         '-define', 'connected-components:verbose=true', '-define', f'connected-components:area-threshold={min_area}',
         '-connected-components', '8', 'null:')
boxes = []
for line in cc.splitlines():
    m = re.match(r'\s*\d+: (\d+)x(\d+)\+(\d+)\+(\d+) .* (gray\(255\)|srgb\(255,255,255\)|gray\(100%\))', line)
    if m:
        w, h, x, y = map(int, m.groups()[:4])
        boxes.append((x, y, w, h))
# reading order: rows by vertical overlap, then left to right
boxes.sort(key=lambda b: b[1] + b[3] / 2)
rows = []
for b in boxes:
    cy = b[1] + b[3] / 2
    if rows and abs(cy - rows[-1][0]) < 0.5 * max(b[3], rows[-1][1]):
        rows[-1][2].append(b)
    else:
        rows.append([cy, b[3], [b]])
ordered = [b for r in rows for b in sorted(r[2], key=lambda b: b[0])]
if len(ordered) != len(names):
    print(f'WARNING {sheet}: {len(ordered)} sprites found, {len(names)} names', file=sys.stderr)
for (x, y, w, h), n in zip(ordered, names):
    if n == '-':
        continue
    s = per.get(n, scale)
    tw, th = max(1, round(w * s)), max(1, round(h * s))
    p = os.path.join(out, n + '.png')
    run('magick', tmp, '-crop', f'{w}x{h}+{x}+{y}', '+repage', '-filter', 'Box', '-resize', f'{tw}x{th}!',
        '-channel', 'A', '-threshold', '50%', '+channel',
        *([] if clear else ['-fx', 'a>0 && r>0.55 && b>0.55 && g<0.45 ? 0 : u',
        # magenta-tinted edge texels (dark outline mixed with the key colour) -> neutral dark
        '-channel', 'RGB', '-fx', 'u.r-u.g>0.12 && u.b-u.g>0.12 && abs(u.r-u.b)<0.25 ? (u.r+u.g+u.b)/3*0.8 : u', '+channel']),
        '-trim', '+repage', 'PNG32:' + p)
    print(n, run('magick', 'identify', '-format', '%wx%h', p))
os.remove(tmp)
