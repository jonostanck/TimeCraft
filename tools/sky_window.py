"""Where the sun and moon are seen in each sky world: the stretch of the sky arc (0..1) on which at
least half of the body is clear of the scene's pictures (at rest, no pan). Prints `seen` values for
app/lua/app/content/layout_classic.lua. Run after app/build.sh (reads tmp/app_build_classic).
Usage: python3 -I tools/sky_window.py"""
import math, subprocess

B, W, H, R = 'tmp/app_build_classic', 212, 520, 15  # R: half the sun's disc


def lua(code):
    return subprocess.run(['lua5.4', '-e', "package.path='app/lua/?.lua;" + B + "/gen/?.lua;'..package.path " + code],
                          capture_output=True, text=True, check=True).stdout


def alpha(name):
    f = f'{B}/png/{name}.png'
    w, h = map(int, subprocess.run(['magick', 'identify', '-format', '%w %h', f], capture_output=True, text=True).stdout.split())
    return w, h, subprocess.run(['magick', f, '-alpha', 'extract', '-depth', '8', 'gray:-'], capture_output=True).stdout


dump = lua("""local L=require('app.content.layout_classic') local A=require('assets')
for w,f in pairs(L.scenes) do local sc=f() if sc.sky then local a=sc.arc or L.sky_arc io.write(w,' ',table.concat(a,' '))
for _,l in ipairs(sc.layers) do io.write(' ',l[1],':',l[2]+((A[l[1]] or {})[3] or 0),':',l[3]) end io.write('\\n') end end""")
for line in sorted(dump.splitlines()):
    p = line.split()
    cx, rx, hz, pk = map(int, p[1:5])
    solid = set()
    for spec in p[5:]:
        name, x0, y0 = spec.split(':')
        x0, y0 = int(x0), int(y0)
        w, h, a = alpha(name)
        for y in range(h):
            for x in range(w):
                if a[y * w + x] > 128 and 0 <= x0 + x < W and 0 <= y0 + y < H:
                    solid.add((x0 + x, y0 + y))
    seen = []
    for i in range(101):
        t = math.pi * (1 - i / 100)
        bx, by = int(cx + rx * math.cos(t)), int(hz - (hz - pk) * math.sin(t))
        box = [(x, y) for x in range(bx - R, bx + R) for y in range(by - R, by + R) if 0 <= x < W and 0 <= y < H]
        if sum((q not in solid) for q in box) * 2 >= len(box):
            seen.append(i)
    print(f'{p[0]}: seen = {{ {seen[0] / 100:.2f}, {seen[-1] / 100:.2f} }}')
