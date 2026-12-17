"""The sun as in the owner's preview, with a light sparkle: a soft whitish glow (the sheet's is wide
and golden) and the ring of dots twinkling. Writes a strip of 3 frames: all dots bright, then every
other dot faded, then the others.
usage: python3 -I tools/sun_frames.py <sun.png> <out_strip.png>"""
import math, subprocess, sys

src, dst = sys.argv[1], sys.argv[2]
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', src], text=True).split())
raw = bytearray(subprocess.check_output(['magick', src, '-depth', '8', 'RGBA:-']))
px = [list(raw[i:i + 4]) for i in range(0, len(raw), 4)]

def groups(members):
    """4-connected groups of the pixel indices in `members`."""
    out, seen = [], set()
    for i in members:
        if i in seen: continue
        group, todo = [], [i]
        seen.add(i)
        while todo:
            j = todo.pop()
            group.append(j)
            x = j % w
            for n in (j - 1 if x else -1, j + 1 if x < w - 1 else -1, j - w, j + w):
                if n in members and n not in seen:
                    seen.add(n); todo.append(n)
        out.append(group)
    return out

# the sun itself: the saturated yellow frame and everything inside it
frame = max(groups({i for i, p in enumerate(px) if p[3] > 200 and p[0] > 200 and p[2] < 60}), key=len)
x0, x1 = min(j % w for j in frame), max(j % w for j in frame)
y0, y1 = min(j // w for j in frame), max(j // w for j in frame)
inside = lambda i: x0 <= i % w <= x1 and y0 <= i // w <= y1
# the ring of dots: small groups of near-white pixels outside the frame
dots = [g for g in groups({i for i, p in enumerate(px) if not inside(i) and p[3] > 200 and min(p[:3]) > 235}) if len(g) < 80]
in_dot = {j for g in dots for j in g}
# everything else outside the frame is glow: white and faint, so the sky shows through (as in the preview)
for i, p in enumerate(px):
    if not inside(i) and i not in in_dot:
        p[:] = [255, 255, 255, round(p[3] * 0.35)]
cx, cy = w / 2, h / 2
dots.sort(key=lambda g: math.atan2(sum(j // w for j in g) / len(g) - cy, sum(j % w for j in g) / len(g) - cx))

frames = []
for f in range(3):
    fp = [p[:] for p in px]
    for n, g in enumerate(dots):
        if f and n % 2 == f - 1:
            for j in g: fp[j][3] = 90 # a dimmed dot: faint, the sky shows through
    frames.append(fp)
out = bytearray()
for y in range(h):
    for fp in frames:
        for p in fp[y * w:(y + 1) * w]: out += bytes(p)
subprocess.run(['magick', '-size', f'{3 * w}x{h}', '-depth', '8', 'RGBA:-', 'PNG32:' + dst], input=bytes(out), check=True)
print(f'{len(dots)} dots, frame {w}x{h}')
