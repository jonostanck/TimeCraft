"""Print a sprite as a character grid (one letter per colour) to review/patch pixels by hand.
usage: python3 -I tools/pixdump.py file.png [y0 y1]"""
import subprocess, sys, re
f = sys.argv[1]
out = subprocess.run(['magick', f, 'txt:-'], capture_output=True, text=True).stdout.splitlines()[1:]
px = {}
for l in out:
    m = re.match(r'(\d+),(\d+):.*?#([0-9A-Fa-f]{8})', l)
    if m: px[(int(m[1]), int(m[2]))] = m[3].upper()
w = max(x for x, _ in px) + 1; h = max(y for _, y in px) + 1
y0, y1 = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (0, h)
keys = {}
letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
for y in range(y0, y1):
    row = ''
    for x in range(w):
        c = px[(x, y)]
        if c.endswith('00'): row += '.'; continue
        if c not in keys: keys[c] = letters[len(keys)]
        row += keys[c]
    print(f'{y:3d} {row}')
print('   ', ''.join(str(x % 10) for x in range(w)))
for c, k in keys.items(): print(k, '#' + c[:6])
