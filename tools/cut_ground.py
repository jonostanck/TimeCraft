"""Cut the v0.6.14 ground sheets (art/source/v08/ground_*.png, prompts in art/prompts/v08) into one
continuous ground picture per world: grass (or floor) down to the screen's bottom, painted as one
picture, so no seams between meadow and underground (owner: the stacked strips looked glued).

Per panel: key the magenta (and its fringe: no violet rim on the cut edges), recover the AI's
native pixels (tools/degrid.py, module from the panel width: 234 px, the meadow width), then
- ground_d.png: the picture; ground_n.png: the same picture graded to night (one drawing for
  both, so nothing jumps between day and night); worlds without a night use the day picture;
- meta.json: ground_row (first solid row) and gems (bright mineral spots, for the glints).
usage: python3 -I tools/cut_ground.py [world ...]"""
import json, os, subprocess, sys

SRC = 'art/source/v08'
OUT = 'art/sprites/worlds'
W = 234
# sheet -> (top panel world, bottom panel world); g6 bottom is the ocean dome home (not ground)
SHEETS = {'g1': ('plains', 'forest'), 'g2': ('snow', 'jungle'), 'g3': ('desert', 'cherry'),
          'g4': ('mine', 'lush'), 'g5': ('never', 'endless'), 'g6': ('ocean', 'ocean_home')}
NO_NIGHT = {'mine', 'lush', 'never'}  # underground: no day and night
DARK = {'endless'}  # drawn at night already: the same picture both times


def run(*a):
    return subprocess.run(a, capture_output=True, check=True).stdout


def size(p):
    return tuple(map(int, run('magick', 'identify', '-format', '%w %h', p).split()))


def panels(sheet):
    """row ranges holding enough non-magenta pixels (the two panels)"""
    w, h = size(sheet)
    raw = run('magick', sheet, '-alpha', 'off', '-fuzz', '20%', '-fill', 'black', '-opaque', '#FF00FF',
              '-fill', 'white', '+opaque', 'black', '-colorspace', 'gray', '-depth', '8', 'gray:-')
    rows = [sum(1 for x in range(0, w, 4) if raw[y * w + x] > 127) for y in range(h)]
    out, start = [], None
    for y, n in enumerate(rows + [0]):
        on = n > (w // 4) * 0.02
        if on and start is None: start = y
        if not on and start is not None:
            if y - start > 60: out.append((start, y))
            start = None
    return out


# keying: the magenta background, then its fringe (pixels the resampling mixed with it: red and
# blue both well above green, next to the cut) goes too
KEY = ['-alpha', 'set', '-fuzz', '18%', '-transparent', '#FF00FF',
       '-fx', 'a>0 && r>0.5 && b>0.45 && g<0.5*min(r,b)+0.08 ? 0 : u']


def ground_row(p):
    w, h = size(p)
    a = run('magick', p, '-alpha', 'extract', '-depth', '8', 'gray:-')
    for y in range(h):
        if sum(1 for x in range(w) if a[y * w + x] > 127) >= 0.85 * w: return y
    return 0


def gems(p, top):
    """bright, saturated spots below the ground's top third: up to six, well apart"""
    w, h = size(p)
    raw = run('magick', p, '-depth', '8', 'rgba:-')
    cand = []
    for y in range(top, h - 2):
        for x in range(4, w - 4):
            i = (y * w + x) * 4
            r, g, b, a = raw[i:i + 4]
            mx, mn = max(r, g, b), min(r, g, b)
            if a > 127 and mx > 150 and mx - mn > 70: cand.append((mx + (mx - mn), x, y))
    cand.sort(reverse=True)
    out = []
    for _, x, y in cand:
        if all(abs(x - u) > 30 or abs(y - v) > 18 for u, v in out): out.append((x, y))
        if len(out) == 6: break
    return out


def night(src, dst):
    subprocess.run(['python3', '-I', 'tools/night_grade.py', src, dst, 'land'], check=True)


def main(only):
    tmp = 'tmp/ground'
    os.makedirs(tmp, exist_ok=True)
    for g, names in SHEETS.items():
        sheet = f'{SRC}/ground_{g}.png'
        for (y0, y1), wd in zip(panels(sheet), names):
            if only and wd not in only: continue
            raw = f'{tmp}/{wd}_raw.png'
            run('magick', sheet, '-crop', f'1024x{y1 - y0}+0+{y0}', '+repage', *KEY, '-channel', 'A',
                '-threshold', '50%', '+channel', 'PNG32:' + raw)
            out_dir = f'{OUT}/{wd}' if wd != 'ocean_home' else f'{OUT}/ocean'
            os.makedirs(out_dir, exist_ok=True)
            if wd == 'ocean_home':
                # the dome home: trimmed, at the module of the ground panels, about the cabin's size
                PNG = f'{tmp}/home_t.png'
                run('magick', raw, '-trim', '+repage', 'PNG32:' + PNG)
                tw, th = size(PNG)
                mod = max(tw / 160, th / 132)
                subprocess.run(['python3', '-I', 'tools/degrid.py', PNG, f'{out_dir}/home.png', f'{mod:.3f}'], check=True)
                run('magick', f'{out_dir}/home.png', '-trim', '+repage', 'PNG32:' + f'{out_dir}/home.png')
                print(wd, size(f'{out_dir}/home.png'))
                continue
            mod = 1024 / W
            nat = f'{tmp}/{wd}_nat.png'
            subprocess.run(['python3', '-I', 'tools/degrid.py', raw, nat, f'{mod:.4f}'], check=True,
                           capture_output=True)
            # exactly the meadow width, from the top of the drawing (things standing on the ground)
            run('magick', nat, '-trim', '+repage', '-gravity', 'south', '-background', 'none',
                '-extent', f'{W}x', '+repage', 'PNG32:' + nat)
            nw, nh = size(nat)
            if nw < W:  # a column or two short: centre it, edge columns repeated
                run('magick', nat, '-gravity', 'center', '-background', 'none', '-extent', f'{W}x{nh}',
                    'PNG32:' + nat)
            d = f'{out_dir}/ground_d.png'
            run('magick', nat, '-channel', 'A', '-threshold', '50%', '+channel', '+dither', '-colors', '255',
                'PNG32:' + d)
            if wd in NO_NIGHT or wd in DARK:
                run('magick', d, 'PNG32:' + f'{out_dir}/ground_n.png')
            else:
                night(d, f'{out_dir}/ground_n.png')
            gr = ground_row(d)
            mp = f'{out_dir}/meta.json'
            meta = json.load(open(mp)) if os.path.exists(mp) else {}
            meta['ground_row'] = gr
            meta['ground_gems'] = gems(d, gr + (size(d)[1] - gr) // 3)
            json.dump(meta, open(mp, 'w'))
            print(wd, size(d), 'ground row', gr, 'gems', len(meta['ground_gems']))


if __name__ == '__main__':
    main(set(sys.argv[1:]))
