"""Take one thing out of a transparent picture: the opaque pixels connected (8 neighbours) to a seed pixel go to
<part>, the rest to <rest>; both on the picture's canvas.
usage: python3 -I tools/split_part.py <in.png> <x>,<y> <part.png> <rest.png>"""
import subprocess, sys

src, seed, part_out, rest_out = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', src], text=True).split())
raw = subprocess.check_output(['magick', src, '-depth', '8', 'RGBA:-'])
sx, sy = map(int, seed.split(','))
solid = lambda i: raw[4 * i + 3] > 128
start = sy * w + sx
if not solid(start):
    raise SystemExit(f'{src}: the seed {seed} is transparent')
part, todo = {start}, [start]
while todo:
    i = todo.pop()
    x, y = i % w, i // w
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            j = (y + dy) * w + x + dx
            if 0 <= x + dx < w and 0 <= y + dy < h and j not in part and solid(j):
                part.add(j)
                todo.append(j)
a, b = bytearray(len(raw)), bytearray(raw)
for i in part:
    a[4 * i:4 * i + 4], b[4 * i:4 * i + 4] = raw[4 * i:4 * i + 4], b'\0\0\0\0'
for data, out in ((a, part_out), (b, rest_out)):
    subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'RGBA:-', f'PNG32:{out}'], input=bytes(data), check=True)
