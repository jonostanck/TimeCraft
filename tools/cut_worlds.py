"""Cut the world background sheets (art/source/v06/bg_<world>_{day,night}_0.png) into the four
parallax layers of the watchface, the same way and size as the plains layers
(art/sprites/bg_{day,night}/{mountains,forest,meadow,underground}.png).
- Bands are found on the day sheet (rows with any non-magenta pixel); the night sheet is cut
  with the same boxes so day and night line up for the crossfade.
- Every band is box-downscaled to the plains layer's width.
- The mountains band is extended downward by repeating its solid bottom rows, to the plains
  mountains height (217). The forest gaps then never show an edge (v0.3.10 used a taller
  drawing for this).
Writes art/sprites/worlds/<world>/{mountains,forest,meadow,underground}_{d,n}.png.
usage: python3 -I tools/cut_worlds.py [world ...]"""
import glob, json, os, re, subprocess, sys

SRC = 'art/source/v06'
OUT = 'art/sprites/worlds'
LAYERS = ['mountains', 'forest', 'meadow', 'underground']


def run(*a, **k): return subprocess.run(a, check=True, capture_output=True, **k).stdout


def size(p): return tuple(map(int, run('magick', 'identify', '-format', '%w %h', p).split()))


TARGET = {l: size(f'art/sprites/bg_day/{l}.png') for l in LAYERS}
worlds = sys.argv[1:] or sorted({re.match(r'.*/bg_(\w+?)_day_0\.png', p).group(1) for p in glob.glob(f'{SRC}/bg_*_day_0.png') if '/bg_tall_' not in p})
os.makedirs('tmp/worlds', exist_ok=True)


def bands(day, nbands=4):
    """row ranges of the 4 bands: rows that hold enough non-magenta pixels"""
    w, h = size(day)
    raw = run('magick', day, '-alpha', 'off', '-fuzz', '24%', '-fill', 'black', '-opaque', '#FF00FF',
              '-fill', 'white', '+opaque', 'black', '-colorspace', 'gray', '-depth', '8', 'gray:-')
    rows = [sum(1 for x in range(0, w, 4) if raw[y * w + x] > 127) for y in range(h)]
    out, start = [], None
    for y, n in enumerate(rows + [0]):
        on = n > (w // 4) * 0.02
        if on and start is None: start = y
        if not on and start is not None:
            if y - start > 30: out.append((start, y))
            start = None
    if nbands == 1: out = [(out[0][0], out[-1][1])]  # a tall drawing: one band, top to bottom
    assert len(out) == nbands, (day, out)
    boxes = []
    for (y0, y1) in out:
        cols = [x for x in range(w) if any(raw[y * w + x] > 127 for y in range(y0, y1, 3))]
        boxes.append((min(cols), y0, max(cols) + 1, y1))
    return boxes


def ground_row(p):
    """first row that is at least 85 % opaque: the top of the ground"""
    w, h = size(p)
    a = run('magick', p, '-alpha', 'extract', '-depth', '8', 'gray:-')
    for y in range(h):
        if sum(1 for x in range(w) if a[y * w + x] > 127) >= 0.85 * w: return y
    return 0


PLAINS_GROUND = ground_row('art/sprites/bg_day/meadow.png')
SKY = {'mine': 'cave', 'lush': 'cave', 'never': 'cave', 'endless': 'space'}
HOMES = ['mine', 'lush', 'never']
FAR_OFF = set()
# keying: background magenta within FUZZ, and a fringe rule that drops leftover magenta-ish pixels.
# Pink worlds (v0.6.13, owner: the cherry grove was ragged, full of holes) key only near-pure
# magenta, or their dark pink blossoms go with the background.
KEY = {'cherry': ('8%', 'a>0 && r>0.85 && b>0.85 && g<0.2 ? 0 : u')}
DEFAULT_KEY = ('24%', 'a>0 && r>0.55 && b>0.55 && g<0.45 ? 0 : u')
# worlds whose far layer is a second, farther row of their own trees instead of mountains
# (owner v0.6.13 for the cherry grove: more trees, no mountains): the forest band mirrored, a
# little hazier, at the top of the mountains layer (it shows above and between the near trees)
TREES_FAR = {'cherry'}
# crystal centres in each world's underground layer (x, y in the cut 234-px image): the watchface
# puts its sparkles there (owner v0.6.12: every world's minerals glint); placed by eye on the art
GEMS = {'forest': [[85, 50], [148, 56], [142, 75]], 'mine': [[23, 37], [86, 36], [152, 37], [206, 32], [48, 66], [121, 69]], 'lush': [[31, 50], [73, 45], [155, 45], [206, 45], [113, 64]], 'snow': [[31, 24], [91, 21], [161, 21], [56, 61], [133, 61], [198, 61]], 'jungle': [[31, 34], [93, 32], [163, 34], [53, 65], [133, 65], [200, 62]], 'desert': [[30, 33], [128, 38], [207, 38], [59, 68], [158, 68]], 'ocean': [[71, 34], [148, 47], [118, 59], [183, 62]], 'cherry': [[31, 33], [93, 32], [163, 32], [56, 63], [121, 63], [198, 62]], 'never': [[33, 34], [96, 37], [175, 37], [58, 63], [193, 64]], 'endless': [[36, 38], [86, 48], [176, 43], [78, 68], [129, 64]]}
HOME_TINT = {'never': (1.25, 0.78, 0.55)}  # red-orange lava light on grey basalt  # the farthest band (volcanoes) makes no sense inside the cave backdrop  # left to right on homes_cave


def home_boxes():
    """the three drawings of the cave homes sheet: column runs of ink, then their row span"""
    png = f'{SRC}/homes_cave_0.png'
    w, h = size(png)
    raw = run('magick', png, '-alpha', 'off', '-fuzz', '24%', '-fill', 'black', '-opaque', '#FF00FF',
              '-fill', 'white', '+opaque', 'black', '-colorspace', 'gray', '-depth', '8', 'gray:-')
    colc = [sum(1 for y in range(0, h, 2) if raw[y * w + x] > 127) for x in range(w)]
    runs, start = [], None
    for x, c in enumerate(colc + [0]):
        if c > 2 and start is None: start = x
        if c <= 2 and start is not None:
            runs.append((start, x)); start = None
    runs = sorted(sorted(runs, key=lambda r: -sum(colc[r[0]:r[1]]))[:3])
    out = []
    for x0, x1 in runs:
        ys = [y for y in range(h) if any(raw[y * w + x] > 127 for x in range(x0, x1, 2))]
        out.append((x0, min(ys), x1, max(ys) + 1))
    return out


for wd in worlds:
    day, night = f'{SRC}/bg_{wd}_day_0.png', f'{SRC}/bg_{wd}_night_0.png'
    cave = SKY.get(wd) == 'cave'
    if cave: night = day  # underground: no day and night, one look
    if not os.path.exists(night):
        print('skip', wd, '(no night)')
        continue
    os.makedirs(f'{OUT}/{wd}', exist_ok=True)
    for (x0, y0, x1, y1), layer in zip(bands(day), LAYERS):
        tw, th = TARGET[layer]
        for sheet, s in ((day, 'd'), (night, 'n')):
            p = f'{OUT}/{wd}/{layer}_{s}.png'
            # key, crop the band (full width), box-downscale to the plains width
            fuzz, fringe = KEY.get(wd, DEFAULT_KEY)
            run('magick', sheet, '-alpha', 'set', '-fuzz', fuzz, '-transparent', '#FF00FF',
                '-crop', f'{x1 - x0}x{y1 - y0}+{x0}+{y0}', '+repage',
                '-filter', 'Box', '-resize', f'{tw}x', '-channel', 'A', '-threshold', '50%', '+channel',
                '-fx', fringe, 'PNG32:' + p)
            w, h = size(p)
            if layer == 'meadow':
                # the ground line where the plains meadow has it (the hero and home stand on it);
                # measured on the day layer, applied to both
                # (the image stays whole: things standing on the grass rise above it; meta.json
                # gives the vertical offset to draw it at)
                if s == 'd':
                    meta = {'meadow_dy': PLAINS_GROUND - ground_row(p), 'sky': SKY.get(wd), 'far_off': wd in FAR_OFF, 'gems': GEMS.get(wd, [])}
                    json.dump(meta, open(f'{OUT}/{wd}/meta.json', 'w'))
            elif layer == 'mountains' and cave:
                pass  # in front of the cave backdrop: the sheet's own band, no taller drawing needed
            elif layer == 'mountains':
                # the taller drawing (bg_tall_<world>: the same range continued downward, so no edge
                # shows through the forest gaps), at the same pixel scale as the sheet's band
                tall = f'{SRC}/bg_tall_{wd}_{"day" if s == "d" else "night"}_0.png'
                assert os.path.exists(tall), tall
                tb = bands(tall, 1)[0]
                scale = tw / (x1 - x0)
                run('magick', tall, '-alpha', 'set', '-fuzz', fuzz, '-transparent', '#FF00FF',
                    '-crop', f'{tb[2] - tb[0]}x{tb[3] - tb[1]}+{tb[0]}+{tb[1]}', '+repage',
                    '-filter', 'Box', '-resize', f'{round((tb[2] - tb[0]) * scale)}x', '-channel', 'A', '-threshold', '50%', '+channel',
                    '-fx', fringe,
                    '-gravity', 'north', '-background', 'none', '-extent', f'{tw}x', 'PNG32:' + p)
            elif h != th and layer != 'meadow':
                # forest / underground: same height as plains, anchored at the bottom
                run('magick', p, '-background', 'none', '-gravity', 'south', '-extent', f'{tw}x{max(h, th)}',
                    '-gravity', 'south', '-crop', f'{tw}x{th}+0+0', '+repage', 'PNG32:' + p)
            w, h = size(p)
            if w != tw:
                run('magick', p, '-background', 'none', '-gravity', 'center', '-extent', f'{tw}x{h}', 'PNG32:' + p)
    if wd in TREES_FAR:
        mw, mh = TARGET['mountains']
        for s in ('d', 'n'):
            haze = '#BFE3F0' if s == 'd' else '#1E2A50'
            run('magick', f'{OUT}/{wd}/forest_{s}.png', '-flop', '-fill', haze, '-colorize', '30',
                '-background', 'none', '-gravity', 'north', '-extent', f'{mw}x{mh}',
                'PNG32:' + f'{OUT}/{wd}/mountains_{s}.png')
    # own backdrop instead of the sky: the top of the screen down past the ground line (390 px),
    # a little wider than the screen; one picture for day and night
    if SKY.get(wd) and os.path.exists(f'{SRC}/sky_{wd}_0.png'):
        run('magick', f'{SRC}/sky_{wd}_0.png', '-filter', 'Box', '-resize', 'x390', '-gravity', 'center',
            '-crop', '240x390+0+0', '+repage', 'PNG32:' + f'{OUT}/{wd}/sky.png')
    # own home (underground worlds): its drawing on the cave homes sheet, fitted to the cabin size
    if wd in HOMES and os.path.exists(f'{SRC}/homes_cave_0.png'):
        b = home_boxes()[HOMES.index(wd)]
        run('magick', f'{SRC}/homes_cave_0.png', '-alpha', 'set', '-fuzz', '24%', '-transparent', '#FF00FF',
            '-crop', f'{b[2] - b[0]}x{b[3] - b[1]}+{b[0]}+{b[1]}', '+repage', '-filter', 'Box', '-resize', '152x128>',
            '-channel', 'A', '-threshold', '50%', '+channel', '-fx', 'a>0 && r>0.55 && b>0.55 && g<0.45 ? 0 : u',
            '-trim', '+repage', 'PNG32:' + f'{OUT}/{wd}/home.png')
        if wd in HOME_TINT:  # lit by the world's light: per-channel gain (darks stay dark), more contrast
            r, g, b = HOME_TINT[wd]
            run('magick', f'{OUT}/{wd}/home.png', '-channel', 'R', '-evaluate', 'multiply', str(r),
                '-channel', 'G', '-evaluate', 'multiply', str(g), '-channel', 'B', '-evaluate', 'multiply', str(b),
                '+channel', '-sigmoidal-contrast', '3,50%', 'PNG32:' + f'{OUT}/{wd}/home.png')
    # band format: an indexed palette (I8, at most 255 colours + transparent); one palette per
    # layer image, no dithering (pixel art)
    for f in glob.glob(f'{OUT}/{wd}/*.png'):
        run('magick', f, '-channel', 'A', '-threshold', '50%', '+channel', '+dither', '-colors', '255', 'PNG32:' + f)
    print(wd, 'ok')
