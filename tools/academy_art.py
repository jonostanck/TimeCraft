"""The Academy's art (GPT package v6, art/source/academy, owner 2026-12-18) into packaged pictures.
Everything stays at its own pixel size (one art pixel = 2 x 2 screen pixels: the band zooms it, ADR 0008).
Small pictures of a kind become one strip each (fewer files: the band installs many small files badly),
the 9-slice frames are built at the sizes the screens use, the classroom board is built whole.
usage: python3 -I tools/academy_art.py <art/source/academy> <png dir> <index.lua> <words.lua>
Writes the pictures as a_*.png, <index.lua> (the cell of each picture in its strip) and <words.lua>
(the 500 lexicon words, "pl|en" a line, in strip order)."""
import json, os, subprocess, sys
from pathlib import Path

src, out, index_lua, words_lua = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4]
def m(*a): return subprocess.run(['magick', *a], capture_output=True, check=True, text=True).stdout
def size(p): return tuple(map(int, m(str(p), '-format', '%w %h', 'info:').split()))
index = {}

def strip(name, files, cell=None, colours=None):
    """files side by side in equal cells (cell: w, h; default the first file's size); colours: the strip's
    palette cut to that many (unnoticeable on the band, then packed losslessly as indexed)"""
    cw, ch = cell or size(files[0])
    args = []
    for f in files:
        args += ['(', str(f), '-background', 'none', '-gravity', 'center', '-extent', f'{cw}x{ch}', ')']
    m(*args, '+append', '+repage', *(['-dither', 'None', '-colors', str(colours)] if colours else []), 'PNG32:' + str(out / f'{name}.png'))

def copy(name, f): m(str(f), 'PNG32:' + str(out / f'{name}.png'))

GAMES = ['academy', 'count', 'math', 'coins', 'clock', 'calendar', 'patterns', 'shapes', 'letters', 'reading',
         'colors', 'memory', 'logic', 'nature', 'riddles', 'feelings', 'words', 'cart', 'balance', 'compass',
         'weight', 'fractions']
strip('a_icon', [src / 'icons' / f'{g}.png' for g in GAMES])
strip('a_mini', [src / 'icons' / f'{g}_mini.png' for g in GAMES])
index['game'] = {g: i for i, g in enumerate(GAMES)}

SHAPES = ['circle', 'square', 'triangle', 'rectangle', 'star', 'heart']
COLOURS = ['red', 'orange', 'yellow', 'green', 'blue', 'purple', 'white', 'black']
strip('a_shape', [src / 'shapes' / f'{s}_{c}.png' for s in SHAPES for c in COLOURS])
index['shape'], index['colour'] = SHAPES, COLOURS
strip('a_wool', [src / 'shapes' / f'wool_{i:02d}.png' for i in range(16)])
# the odd colour out (board pl:colors): narrower blocks in their tiles, 15x18 (3 middle columns out, no scaling)
m(*[a for i in range(16) for a in ('(', str(src / 'shapes' / f'wool_{i:02d}.png'), '-trim', '+repage', '-gravity', 'center', '-chop', '3x0', ')')],
  '+append', '+repage', 'PNG32:' + str(out / 'a_wools.png'))
EMO = ['happy', 'sad', 'angry', 'fear', 'surprise', 'tired', 'calm', 'disgust']
strip('a_emo', [src / 'emotion' / f'{e}.png' for e in EMO])
SIT = ['present', 'lost_toy', 'fallen_tower', 'dark_room', 'new_friend', 'sleep', 'win', 'argument']
strip('a_sit', [src / 'emotion' / f'situation_{s}.png' for s in SIT])
index['emo'], index['sit'] = EMO, SIT
TIME = ['daypart_morning', 'daypart_noon', 'daypart_evening', 'daypart_night',
        'season_spring', 'season_summer', 'season_autumn', 'season_winter']
strip('a_time', [src / 'time' / f'{t}.png' for t in TIME])
index['time'] = TIME
CLUES = ['sound', 'tail', 'paw', 'drop'] # (wing, fin, size: unreadable, owner 2026-12-18)
strip('a_clue', [src / 'clues' / f'{c}.png' for c in CLUES])
index['clue'] = CLUES
TILES = ['grass', 'stone', 'path', 'water', 'hero_up', 'hero_right', 'hero_down', 'hero_left']
strip('a_ltile', [src / 'logic' / f'{t}.png' for t in TILES])
index['ltile'] = TILES
strip('a_arrow', [src / 'ui' / f'{d}.png' for d in ('arrow_up', 'arrow_right', 'arrow_down', 'arrow_left', 'play')]) # (play: the path game's GO)
strip('a_day', [src / 'time' / f'day_{i}.png' for i in range(4)])

# the lexicon: 500 pictures, 44 x 44 each, cut whole from the owner's sheets (lexicon/owner/category_NN.png,
# nearest-neighbour; owner 2026-12-18), in strips of ten (the band decodes a whole strip to 4 bytes a pixel and
# keeps it: a category's strip was up to 450 KB, ten pictures are 77 KB), 64 colours a strip
lex = json.load(open(src / 'lexicon.json', encoding='utf-8'))
words, cats, files = [], [], []
for c in lex:
    files += [src / (e['asset'] + '.png') for e in c['entries']]
    cats.append(len(c['entries']))
    for e in c['entries']: words.append(f"{e['pl']}|{e['en']}")
LEX_STRIP = 10
for n in range(1, (len(files) + LEX_STRIP - 1) // LEX_STRIP + 1):
    strip(f'a_lex{n:02d}', files[(n - 1) * LEX_STRIP:n * LEX_STRIP], colours=64)
# and at 22 x 22 for the counted groups (every second pixel: the band zooms by whole factors only), fifty a strip
# (97 KB decoded)
for n in range(1, (len(files) + 49) // 50 + 1):
    m(*[str(out / f'a_lex{k:02d}.png') for k in range((n - 1) * 5 + 1, min(n * 5, (len(files) + 9) // 10) + 1)], '+append', '+repage',
      '-sample', '50%', '-dither', 'None', '-colors', '255', 'PNG32:' + str(out / f'a_ls{n:02d}.png')) # (indexed: 255 colours)
index['lex'] = cats

# single pictures, named a_<file>
for d, names in {
    'scene': ['wall_tile', 'library_left', 'library_window', 'library_right', 'meadow', 'market', 'cave', 'balance', 'teacher_point', 'teacher_cheer', 'teacher_think'],
    'ui': ['check', 'cross', 'dot_on', 'dot_off', 'star_5_full', 'star_5_empty', 'star_7_full', 'star_7_empty',
           'xp_bar', 'xp_fill_column', 'padlock', 'sword_action', 'bubble_tail', 'f_key', 'f_key_on', 'heart'],
    'time': ['clock_face', 'compass_face', 'pivot', 'calendar_card', 'day_0', 'day_1', 'day_3'],
    'math': ['coin_10', 'note_10', 'coin_15', 'coin_22', 'plate', 'pizza_2', 'pizza_3', 'pizza_4', 'pizza_8', 'graph_axis', 'graph_bar',
             'scale_base', 'scale_beam', 'scale_pan', 'weight_18', 'weight_22'],
    'memory': ['card_back', 'card_empty'],
    'logic': ['flag'],
    'arcade': ['beam', 'cave_ceiling', 'cave_depth_tile', 'cave_floor', 'arrow_shot', 'rail_up', 'rail_down', 'crystal', 'crystal_green', 'crystal_red', 'fulcrum', 'gap_marker',
               'plank', 'rail', 'ramp', 'support'],
    'animation': ['card_flip', 'cart_actions', 'lantern', 'spark', 'walk_down', 'walk_left', 'walk_right', 'walk_up'],
}.items():
    for n in names:
        f = src / d / f'{n}.png'
        if d == 'ui' and n == 'heart': f = src / 'arcade' / 'heart.png'
        copy(f'a_{n}', f)
MOBS = ['zombie', 'spider', 'skeleton', 'gluciak', 'szroniak', 'creepy', 'piaskun', 'utopek', 'zefir', 'zarek', 'wanderman']
for n in MOBS: copy(f'a_mob_{n}', src / 'watchface_mobs' / f'{n}.png')
index['mob'] = MOBS

# clock hands: 60 minute and 60 hour positions, turned with nearest neighbour around their pivot (the hands
# point up in the files, the pivot at their bottom middle); each cell the size of the clock face
fw, fh = size(src / 'time' / 'clock_face.png')
for hand in ('hour_hand', 'minute_hand'):
    hw, hh = size(src / 'time' / f'{hand}.png')
    cells = []
    for k in range(60):
        p = out / f'_h{k}.png'
        # the hand on a face-sized canvas, its pivot on the face's centre, turned about it
        m('-size', f'{fw}x{fh}', 'xc:none', str(src / 'time' / f'{hand}.png'), '-geometry',
          f'+{fw // 2 - hw // 2}+{fh // 2 - hh + 1}', '-composite', '-filter', 'point', '-interpolate', 'nearest',
          '-distort', 'SRT', f'{fw / 2 - 0.5},{fh / 2 - 0.5} 1 {k * 6}', 'PNG32:' + str(p))
        cells.append(p)
    # (decoded whole on the band: 60 cells were 576 KB a hand) the minute hand at its 12 five-minute places; the
    # hour hand in a strip an hour, its 5 places within the hour
    if hand == 'minute_hand': strip('a_minute_hand', cells[::5])
    else:
        for h in range(12): strip(f'a_hh{h:02d}', cells[h * 5:h * 5 + 5])
    for p in cells: p.unlink()
# the compass needle: 16 directions on a face-sized canvas
cw_, ch_ = size(src / 'time' / 'compass_face.png')
nw, nh = size(src / 'time' / 'needle.png')
cells = []
for k in range(16):
    p = out / f'_n{k}.png'
    m('-size', f'{cw_}x{ch_}', 'xc:none', str(src / 'time' / 'needle.png'), '-geometry',
      f'+{cw_ // 2 - nw // 2}+{ch_ // 2 - nh // 2}', '-composite', '-filter', 'point', '-interpolate', 'nearest',
      '-distort', 'SRT', f'{cw_ / 2 - 0.5},{ch_ / 2 - 0.5} 1 {k * 22.5}', 'PNG32:' + str(p))
    cells.append(p)
strip('a_needle', cells)
for p in cells: p.unlink()
# 9-slice frames (insets 4 art px) at the sizes the screens use, in art pixels
FRAMES = {'tile': 'ui/tile', 'green': 'ui/green', 'red': 'ui/red', 'gold': 'ui/gold', 'locked': 'ui/locked'}
SIZES = [(24, 22), (76, 20), (32, 24), (76, 26), (24, 30), (30, 26), (46, 22), (78, 24), (37, 25), (28, 24), (23, 20), (92, 17), (94, 30), (94, 34), (19, 22), (38, 37)] # (78x24 the list rows, 37x25 the levels)
for k, f in FRAMES.items():
    for w, h in SIZES:
        p = src / (f + '.png')
        sw, sh = size(p)
        i = 4
        parts = []
        for (y0, y1, ty) in ((0, i, i), (i, sh - i, h - 2 * i), (sh - i, sh, i)):
            row = []
            for (x0, x1, tx) in ((0, i, i), (i, sw - i, w - 2 * i), (sw - i, sw, i)):
                row += ['(', str(p), '-crop', f'{x1 - x0}x{y1 - y0}+{x0}+{y0}', '+repage', '-filter', 'point',
                        '-resize', f'{tx}x{ty}!', ')']
            parts += ['(', *row, '+append', ')']
        m(*parts, '-append', '+repage', 'PNG32:' + str(out / f'a_{k}_{w}x{h}.png'))
# the classroom board (green or purple), 106 x 114 art px: corners fixed, edges and fill stretched
for kind, H in (('green', 114), ('purple', 114), ('purple', 133), ('purple', 144)): # (133: the list and the levels, 144: word answers)
    W = 106
    s = src / 'scene'
    # (the frame's inner rim is green; on the purple board it takes the purple fill's hue: reference_v3)
    rim = []
    if kind == 'purple':
        for f in s.glob('board_*.png'):
            if f.stem in ('board_green', 'board_purple'): continue
            for line in m(str(f), '-unique-colors', 'txt:-').splitlines()[1:]:
                r_, g_, b_ = (int(v) for v in line.split('(')[1].split(')')[0].split(',')[:3])
                if g_ > r_ and g_ > b_:
                    k = g_ / 59
                    rim += ['-fill', '#%02x%02x%02x' % (min(255, round(35 * k)), min(255, round(27 * k)), min(255, round(70 * k))),
                            '-opaque', '#%02x%02x%02x' % (r_, g_, b_)]
    def part(n, w, h): return ['(', str(s / f'{n}.png'), *rim, '-filter', 'point', '-resize', f'{w}x{h}!', ')']
    m('-size', f'{W}x{H}', 'xc:none',
      *part('board_top_left_corner', 13, 12), '-geometry', '+0+0', '-composite',
      *part('board_top_edge', W - 26, 12), '-geometry', '+13+0', '-composite',
      *part('board_top_right_corner', 13, 12), '-geometry', f'+{W - 13}+0', '-composite',
      *part('board_left', 13, H - 32), '-geometry', '+0+12', '-composite',
      *part('board_' + kind, W - 26, H - 32), '-geometry', '+13+12', '-composite',
      *part('board_right', 13, H - 32), '-geometry', f'+{W - 13}+12', '-composite',
      *part('board_bottom_left_corner', 13, 20), '-geometry', f'+0+{H - 20}', '-composite',
      *part('board_bottom_edge', W - 26, 20), '-geometry', f'+13+{H - 20}', '-composite',
      *part('board_bottom_right_corner', 13, 20), '-geometry', f'+{W - 13}+{H - 20}', '-composite',
      'PNG32:' + str(out / (f'a_board_{kind}.png' if H == 114 else f'a_board_{kind}_{H}.png')))
# the skill games: the plank at 9 slopes (-12..12 degrees, nearest neighbour, the needle's way); the
# emerald of the cart's coins and the game's end (the package has none: 11 x 13, outline and 5 tones)
pw, ph = size(src / 'arcade' / 'plank.png')
cells = []
for k in range(9):
    p = out / f'_p{k}.png'
    m('-size', f'{pw}x30', 'xc:none', str(src / 'arcade' / 'plank.png'), '-geometry', f'+0+{15 - ph // 2}',
      '-composite', '-filter', 'point', '-interpolate', 'nearest', '-distort', 'SRT',
      f'{pw / 2 - 0.5},14.5 1 {(k - 4) * 3}', 'PNG32:' + str(p))
    cells.append(p)
strip('a_plank', cells)
for p in cells: p.unlink()
GEM = ['...OOOOO...', '..OWHLLBO..', '.OHHLLLBBO.', 'OHLLLLLBBBO', 'OLLLLLLBBBO', 'OLLLLLBBBSO', 'OLLLLBBBBSO',
       'OLLLBBBBSSO', 'OLLBBBBBSSO', '.OLBBBBSSO.', '..OBBBSSO..', '...OSSSO...', '....OOO....']
TONE = {'O': '#0E3B22', 'W': '#E6FFF0', 'H': '#8CF0A8', 'L': '#3FCF6A', 'B': '#20A84C', 'S': '#137A36'}
draw = []
for y, row in enumerate(GEM):
    for x, c in enumerate(row):
        if c in TONE: draw += ['-fill', TONE[c], '-draw', f'point {x},{y}']
m('-size', '11x13', 'xc:none', *draw, 'PNG32:' + str(out / 'a_emerald.png'))

# the Academy's cap at twice its size: the picture of a locked level's window (the band's 48 px window slot)
m(str(src / 'icons' / 'academy.png'), '-filter', 'point', '-resize', '200%', 'PNG32:' + str(out / 'a_cap48.png'))

def lua(v):
    if isinstance(v, dict): return '{ ' + ', '.join(f'{k} = {lua(x)}' for k, x in v.items()) + ' }'
    if isinstance(v, list): return '{ ' + ', '.join(lua(x) for x in v) + ' }'
    if isinstance(v, str): return f"'{v}'"
    return str(v)
Path(index_lua).write_text('-- generated by tools/academy_art.py; do not edit\nreturn ' + lua(index) + '\n')
Path(words_lua).write_text('-- generated by tools/academy_art.py from the lexicon (owner 2026-12-18); do not edit\n'
                           "return '" + '\\n'.join(w.replace("'", "\\'") for w in words) + "'\n", encoding='utf-8')
