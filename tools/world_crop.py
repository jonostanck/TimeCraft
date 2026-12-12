"""How much of a world's far layers can ever be seen on the watchface (lossless size cut, ADR 0007).
The mountains band shows only where the nearer layers leave holes, and the painted backdrop (cave
rock, space) only where every layer does; rows below the deepest such hole are cut away. Holes
are taken under the worst wrist tilt: a pixel counts as covered only if the layer is opaque over
the whole horizontal tilt range, and a vertical margin is added.
Screen geometry from app/lua/app/content/layout_classic.lua.
usage: python3 -I tools/world_crop.py <world_dir> [far_off] -> "<mountains_h> <backdrop_h>" """
import json, os, subprocess, sys

W, H = 212, 520
MARGIN = 16 + 8 + 4  # vertical tilt (mountains 16, forest 8) and a spare
# layers in front of the far ones: file, screen top, horizontal tilt shift (px, total)
NEAR = [('forest', 254, 22), ('ground', 0, 0)]  # ground: one picture, top from its ground row (v0.6.14)
GROUND_Y = 400       # solid ground fill from here down


def alpha(p):
    w, h = map(int, subprocess.run(['magick', 'identify', '-format', '%w %h', p], capture_output=True, text=True).stdout.split())
    a = subprocess.run(['magick', p, '-alpha', 'extract', '-depth', '8', 'gray:-'], capture_output=True).stdout
    return w, h, a


def coverage(d, layers, extra_shift):
    """cov[y][x] for screen pixels: some layer is opaque there under every tilt"""
    cov = [bytearray(W) for _ in range(H)]
    for y in range(GROUND_Y, H): cov[y] = bytearray(b'\1' * W)
    meta = json.load(open(os.path.join(d, 'meta.json')))
    for name, top, shift in layers:
        ps = [os.path.join(d, f'{name}_{s}.png') for s in 'dn']
        ps = [p for p in ps if os.path.exists(p)]
        if name == 'ground': top = 386 - meta['ground_row']
        layer_cov = {}
        for k, p in enumerate(ps):
            w, h, a = alpha(p)
            x0 = -(w - W) // 2
            s = (shift + extra_shift) // 2  # a layer moves by half its tilt value each way
            for ly in range(h):
                y = top + ly
                if not 0 <= y < H: continue
                row = a[ly * w:(ly + 1) * w]
                # prefix count of transparent pixels -> opaque over the window [x-s, x+s]
                pre = [0]
                for v in row: pre.append(pre[-1] + (v <= 127))
                c = layer_cov.setdefault(y, bytearray(b'\1' * W))
                for sx in range(W):
                    lx0, lx1 = max(0, sx - x0 - s), min(w, sx - x0 + s + 1)
                    if lx0 >= lx1 or pre[lx1] - pre[lx0] != 0: c[sx] = 0  # day and night both opaque
        for y, c in layer_cov.items():
            for sx in range(W):
                if c[sx]: cov[y][sx] = 1
    return cov


def deepest_hole(cov, y_from):
    for y in range(H - 1, y_from - 1, -1):
        if 0 in cov[y]: return y
    return y_from


d = sys.argv[1]
far_off = len(sys.argv) > 2 and sys.argv[2] == '1'
MTN_TOP = 236
# mountains: down to the deepest hole of the nearer layers (mountains move up to 40 px themselves)
cov = coverage(d, NEAR, 40)
mtn_h = deepest_hole(cov, MTN_TOP) - MTN_TOP + 1 + MARGIN
# backdrop (still): down to the deepest hole of all the layers in front of it
layers = NEAR if far_off else NEAR + [('mountains', MTN_TOP, 40)]
cov = coverage(d, layers, 0)
bd = deepest_hole(cov, 0) + 1 + MARGIN
print(mtn_h, min(bd, 390))
