"""UI kit frames drawn at their final size (owner v0.6.12: the reference boards' look, a little finer
and less pixelated: art/reference/owner/ui_kit_board.png, screen_library_core.png). Every frame
is an octagon (corners cut at 45 degrees) with a 1-px dark outline, a light rim (lighter on top,
darker at the bottom), a vertical gradient fill and a 1-px highlight under the top rim. Colours
were sampled from the boards. Sizes are exact, nothing is scaled on the band.
usage: python3 -I tools/ui_kit.py <out_dir> <name>:<kind>:<w>:<h>[:<cut>[:<rim>]] ...
       python3 -I tools/ui_kit.py <out_dir> --lua <ui_frames.lua>   (the specs of app/content/ui_frames.lua)
  kind: one of KIND below (gold, purple_sel: only the rim, transparent inside, for overlays),
  or glyph_<shape> (white button glyph with a dark outline: left, play, check, cross, chevron,
  tri_l, tri_r, bolt)"""
import os, subprocess, sys

# kind: fill top, fill bottom, rim, rim top, rim bottom, outline (from the boards)
KIND = {
    'tile': ('463D66', '2E2844', '7E73A2', 'A79CCB', '554C73', '120F1B'),
    'on': ('3FB01A', '127009', '6CC93A', 'A5E57A', '2C7D17', '082A05'),
    'primary': ('8E63F2', '5530C2', 'A58BF2', 'E0D6FA', '4A2BA5', '1E1048'),
    'secondary': ('8A8499', '5C566E', 'ABA7BA', 'D8D5E0', '4B465B', '221E2E'),
    'play': ('55D224', '24A016', '8FDC6C', 'C9F0B5', '1D7A12', '0E3A08'),
    'cancel': ('D24C5F', '98202F', 'E58C99', 'F6D3DA', '7A1724', '3D0A12'),
    'disabled': ('56525F', '423E4B', '6E6A7A', '858191', '36323F', '1A1720'),
    'slot': ('221E31', '19162A', '4A4560', '5E5879', '2E2A3E', '0A0810'),
    'row': ('2E2843', '231E35', '6E6590', '8F86B3', '453E5E', '0E0C15'),
    'pill': ('15121F', '15121F', '6E6590', '8F86B3', '453E5E', '07060B'),
    'track': ('120F1A', '1A1726', '4A4560', '3A3550', '5E5879', '07060B'),
    'gold': (None, None, 'F0C419', 'FFE36A', 'B88A0B', '3A2A02'),
    'purple_sel': (None, None, '9C78F5', 'C9B6FA', '6A48D0', '1E1048'),
}


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def frame(w, h, kind, cut=3, rim=1):
    ft, fb, r, rt, rb, o = KIND[kind]
    r, rt, rb, o = rgb(r), rgb(rt), rgb(rb), rgb(o)
    hollow = ft is None
    if not hollow:
        ft, fb = rgb(ft), rgb(fb)
    px = bytearray(w * h * 4)
    for y in range(h):
        for x in range(w):
            # depth inside the octagon (0 = outline ring)
            d = min(x, y, w - 1 - x, h - 1 - y,
                    x + y - cut, (w - 1 - x) + y - cut, x + (h - 1 - y) - cut, (w - 1 - x) + (h - 1 - y) - cut)
            if d < 0:
                continue
            if d == 0:
                c, a = o, 255
            elif d <= rim:
                # rim: lighter where it faces up, darker where it faces down
                a = 255
                if y < h / 2 and min(y, x + y - cut, (w - 1 - x) + y - cut) == d:
                    c = rt
                elif y > h / 2 and min(h - 1 - y, x + (h - 1 - y) - cut, (w - 1 - x) + (h - 1 - y) - cut) == d:
                    c = rb
                else:
                    c = r
            elif hollow:
                continue
            else:
                t = (y - rim - 1) / max(1, h - 2 * rim - 3)
                c, a = mix(ft, fb, max(0.0, min(1.0, t))), 255
                if y == rim + 1 and d == y:  # highlight line under the top rim
                    c = mix(c, (255, 255, 255), 0.22)
            i = 4 * (y * w + x)
            px[i:i + 4] = bytes((*c, a))
    return px


# glyph outlines (polygons in a 0..1 box), drawn white with a 1-px dark outline
GLYPH = {
    'left': [(0, .5), (.45, .05), (.45, .32), (1, .32), (1, .68), (.45, .68), (.45, .95)],
    'play': [(.1, 0), (1, .5), (.1, 1)],
    'tri_l': [(.9, 0), (0, .5), (.9, 1)],
    'tri_r': [(.1, 0), (1, .5), (.1, 1)],
    'check': [(0, .55), (.18, .37), (.38, .6), (.82, .05), (1, .22), (.38, .95)],
    'cross': [(0, .18), (.18, 0), (.5, .32), (.82, 0), (1, .18), (.68, .5), (1, .82), (.82, 1), (.5, .68), (.18, 1), (0, .82), (.32, .5)],
    'chevron': [(0, .12), (.18, 0), (1, .5), (.18, 1), (0, .88), (.6, .5)],
}


# button glyphs (owner v0.6.19): no outline, the text's drop shadow instead (1 px right-below,
# the font's near-black 1A1410); the small glyphs elsewhere keep the dark outline
SHADOWED = {'left', 'play'}


def glyph(path, shape, w, h):
    if shape in SHADOWED:
        pts = ' '.join(f'{x * (w - 2):.2f},{y * (h - 2):.2f}' for x, y in GLYPH[shape])
        subprocess.run(['magick', '-size', f'{w}x{h}', 'xc:none', '-fill', 'white', '-draw', f'polygon {pts}',
                        '(', '+clone', '-fill', '#1A1410', '-colorize', '100', '-roll', '+1+1', ')', '+swap',
                        '-background', 'none', '-flatten', 'PNG32:' + path], check=True)
        return
    pts = ' '.join(f'{1 + x * (w - 3):.2f},{1 + y * (h - 3):.2f}' for x, y in GLYPH[shape])
    subprocess.run(['magick', '-size', f'{w}x{h}', 'xc:none', '-fill', 'white', '-stroke', '#15111F', '-strokewidth', '1',
                    '-draw', f'polygon {pts}', 'PNG32:' + path], check=True)


out = sys.argv[1]
os.makedirs(out, exist_ok=True)
specs = sys.argv[2:]
if specs[:1] == ['--lua']:
    lua = subprocess.run(['lua5.4', '-e', f"for n, f in pairs(dofile('{specs[1]}')) do print(n .. ':' .. table.concat(f, ':')) end"],
                         capture_output=True, text=True, check=True).stdout
    specs = lua.split()
for spec in specs:
    f = spec.split(':')
    if f[1].startswith('glyph_'):
        glyph(os.path.join(out, f[0] + '.png'), f[1][6:], int(f[2]), int(f[3]))
        continue
    name, kind, w, h = f[0], f[1], int(f[2]), int(f[3])
    cut = int(f[4]) if len(f) > 4 else 3
    rim = int(f[5]) if len(f) > 5 else 1
    data = frame(w, h, kind, cut, rim)
    subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'rgba:-', 'PNG32:' + os.path.join(out, name + '.png')],
                   input=bytes(data), check=True)
