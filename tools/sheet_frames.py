"""Animation frames from an AI pixel-art sprite sheet: the sheet's native pixels recovered
(tools/degrid.py with the given module), split into <frames> equal columns, every frame placed on
one base (the middle of its bottom row on the same point, so a flame or a glint stays put; with
'top', of its top row: a hanging vine; with 'left', its outline's left edge: a fish swimming left;
the AI sheet's cells are not evenly spaced), all in one box,
the strip drawn <scale>x nearest-neighbour. A module 'box:<f>' area-averages the sheet by f instead
(soft pixels, like the pictures the frames sit on).
usage: python3 -I tools/sheet_frames.py <sheet.png> <out.png> <frames> <module> <scale> [top|left]"""
import os, subprocess, sys, tempfile

sheet, out, n, module, scale = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], int(sys.argv[5])
mode = (sys.argv[6:] or [''])[0]
anchor = 0 if mode == 'top' else -1
here = os.path.dirname(os.path.abspath(__file__))


def magick(*a):
    return subprocess.run(['magick', *a], capture_output=True, check=True).stdout


with tempfile.TemporaryDirectory() as t:
    nat = os.path.join(t, 'nat.png')
    if module.startswith('box:'):
        magick(sheet, '-filter', 'Box', '-resize', f'{float(module[4:]) * 100}%', 'PNG32:' + nat)
    else:
        subprocess.run([sys.executable, '-I', os.path.join(here, 'degrid.py'), sheet, nat, module], check=True,
                       capture_output=True)
    w, h = map(int, magick('identify', '-format', '%w %h', nat).split())
    cw = w // n
    frames = []  # (left, top, right, bottom of the outline in the sheet, base middle x)
    for i in range(n):
        a = magick(nat, '-crop', f'{cw}x{h}+{i * cw}+0', '+repage', '-alpha', 'extract', '-depth', '8', 'gray:-')
        rows = [y for y in range(h) if max(a[y * cw:(y + 1) * cw]) > 127]
        cols = [x for x in range(cw) if any(a[y * cw + x] > 127 for y in rows)]
        base = [x for x in range(cw) if a[rows[anchor] * cw + x] > 127]
        mid = cols[0] if mode == 'left' else (base[0] + base[-1] + 1) / 2
        frames.append((i * cw + cols[0], rows[0], i * cw + cols[-1] + 1, rows[-1] + 1, i * cw + mid))
    left = max(f[4] - f[0] for f in frames)  # the box: widest reach left and right of the base
    right = max(f[2] - f[4] for f in frames)
    top, bottom = min(f[1] for f in frames), max(f[3] for f in frames)
    bw, bh = round(left + right), bottom - top
    cells = []
    for i, f in enumerate(frames):
        c = os.path.join(t, f'c{i}.png')
        x = round(f[4] - left)
        magick('-size', f'{bw}x{bh}', 'xc:none', '(', nat, '-crop', f'{f[2] - f[0]}x{bh}+{f[0]}+{top}', '+repage', ')',
               '-geometry', f'+{f[0] - x}+0', '-composite', 'PNG32:' + c)
        cells.append(c)
    magick(*cells, '+append', '-sample', f'{scale * 100}%', 'PNG32:' + out)
print(f'{out}: {n} frames of {bw * scale}x{bh * scale}')
