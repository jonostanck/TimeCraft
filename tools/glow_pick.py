"""The glowing pixels of a picture (crystals, flowers): opaque, bright, pink-violet (red and blue high,
green well under them) in patches that hold a near-white spark (a crystal's or a flower's highlight; the
sand's pink streaks have none), with that spark, a bit brighter than drawn; every other pixel transparent.
usage: python3 -I tools/glow_pick.py <in.png> <out.png> [<min red/blue 0-255>=200] [<green below red by>=70] [<spark: all of r g b at least>=225]"""
import subprocess, sys

src, out = sys.argv[1], sys.argv[2]
lo = int(sys.argv[3]) if len(sys.argv) > 3 else 200
gap = int(sys.argv[4]) if len(sys.argv) > 4 else 70
spark = int(sys.argv[5]) if len(sys.argv) > 5 else 225
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', src], text=True).split())
raw = bytearray(subprocess.check_output(['magick', src, '-depth', '8', 'RGBA:-']))
px = lambda i: raw[4 * i:4 * i + 4]
pink = lambda r, g, b, a: a > 128 and r >= lo and b >= lo - 20 and g <= r - gap
white = lambda r, g, b, a: a > 128 and min(r, g, b) >= spark
glow, seen = set(), set()
for start in range(w * h): # patches of pink and spark pixels (8 neighbours); kept if they hold a spark
    if start in seen or not (pink(*px(start)) or white(*px(start))):
        continue
    patch, todo, lit = [], [start], False
    seen.add(start)
    while todo:
        i = todo.pop()
        patch.append(i)
        lit = lit or white(*px(i))
        x, y = i % w, i // w
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                j = (y + dy) * w + x + dx
                if 0 <= x + dx < w and 0 <= y + dy < h and j not in seen and (pink(*px(j)) or white(*px(j))):
                    seen.add(j)
                    todo.append(j)
    if lit and len(patch) < w * h // 20: # not a big sheet of light ground
        glow.update(patch)
for i in range(w * h):
    r, g, b, a = px(i)
    raw[4 * i:4 * i + 4] = bytes((min(255, r + 20), min(255, g + 20), min(255, b + 20), 255)) if i in glow else b'\0\0\0\0'
subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'RGBA:-', f'PNG32:{out}'], input=bytes(raw), check=True)
