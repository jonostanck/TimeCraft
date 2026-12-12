"""Write the sheet specs of the full art set (v0.6.4) for tools/sheetgen.py into tmp/sheets/specs/.
Tiles reuse the block item icons, so they get no sheets. Mobs that would copy a known game's
characters are drawn as original creatures (names below).
usage: python3 -I tools/fullset_specs.py"""
import csv, glob, json, os, sys
sys.path.insert(0, 'tools')
from ip_names import ip_name, brief, flagged

HO = 'docs/TimeCraft_Claude_Handoff/'
cat = json.load(open(HO + 'content/catalog.json'))
man = {r['id']: r for r in csv.DictReader(open(HO + 'content/assets_manifest.csv'))}
have = set()
for r, d, f in os.walk('art/sprites'):
    have |= {x[:-4] for x in f}
done = set(json.load(open('art/source/v06/items_00.json'))['ids']) if os.path.exists('art/source/v06/items_00.json') else set()
out = 'tmp/sheets/specs'
os.makedirs(out, exist_ok=True)


def draft(key):
    r = man.get(key)
    return HO + r['path'] if r else None


def nice(s): return s.replace('_', ' ')


GAME = ('Pixel-art sprite sheet for an ORIGINAL cozy watchface game for kids aged 4-8 (block-building '
        'adventure theme inspired by the genre; do not copy any existing game, its characters or its art).')
ICON = ('Every icon is chunky readable pixel art on a coarse grid of about 22x22 big square pixels, dark '
        'outline, soft top-left light, front-facing. Blocks are the flat front face of a square block; '
        'items, plants, food and treasures are front-facing item icons.')
specs = []


def chunk(group, cells, per, **kw):
    for n in range(0, len(cells), per):
        specs.append(dict(sheet=f'{group}_{n // per + (1 if group in ("items", "pets") else 0):02d}', cells=cells[n:n + per], **kw))


# item icons (blocks, plants, food, gems, treasures, decor, eggs, tools...); pets come from pet sprites
items = [i for i in cat['items'] if i['id'] not in have and i['id'] not in done and i['kind'] != 'pet']
order = ['block', 'ore', 'material', 'gem', 'plant', 'food', 'treasure', 'decor', 'tool', 'armor', 'cosmetic_gear', 'egg']
items.sort(key=lambda i: (order.index(i['kind']) if i['kind'] in order else 99, i['id']))
chunk('items', [dict(id=i['id'], name=i['name'] + (' (spotted egg in the colours of that animal)' if i['kind'] == 'egg' else ''),
                     draft=draft('item.' + i['id'])) for i in items], 48,
      cols=8, rows=6, style='art/source/v03/mine.png', intro=GAME, subject=ICON)

# pets: idle and a happy reaction frame side by side
pets = cat['pets']
# pets_00 (16 pets, 4x8) is drawn; the rest 24 a sheet
if os.path.exists('art/source/v06/pets_00.json'):
    old = {i.rsplit('_', 1)[0] for i in json.load(open('art/source/v06/pets_00.json'))['ids']}
    pets = [p for p in pets if p['id'] not in old]
cells = []
for p in pets:
    nm = ip_name(p['id'], nice(p['id'])) + (f' ({brief(p["id"], 60)})' if flagged(p['id']) else '')
    dr = (lambda k: None) if flagged(p['id']) else draft
    cells += [dict(id=p['id'] + '_idle', name=f'{nm} standing, idle', draft=dr(f'pet.{p["id"]}_idle')),
              dict(id=p['id'] + '_react', name=f'the same animal, happy little hop', draft=dr(f'pet.{p["id"]}_react'))]
specs_before = len(specs)
chunk('pets', cells, 48, cols=8, rows=6, style='art/source/v03/chars.png', intro=GAME,
      subject='Cute friendly pet animals seen from the side, facing right, about 30x26 big pixels each, '
              'the same size class as the dog in image 1. Each pair of cells shows the SAME animal twice: idle, then a happy hop.')

# hero outfits: the hero in each outfit, idle, like the armour sheet
outfits = sorted({k.split('.', 1)[1].rsplit('_', 1)[0] for k in man if k.startswith('outfit.')})
chunk('outfits', [dict(id=o, name=f'the boy wearing the {nice(o)} outfit', draft=draft(f'outfit.{o}_idle')) for o in outfits], 7,
      cols=7, rows=1, style='art/source/v06/gen_hero_armor_0.png', intro=GAME,
      subject='The SAME chibi boy as in image 1 (same face, head size, body, pose, height; feet on one baseline), '
              'each copy wearing a different outfit that fits him perfectly. About 65 big pixels tall each.')

# mobs: peaceful obstacles, original creatures
# names and looks after docs/content/ip-safe-renames.md (owner revision 2): similar in concept and
# role, different in every detail (no copies of a known game's designs)
MOBS = {'creepy': 'Creepy: a sneaky green plant creature, about as tall as the hero, made of mossy leaves, '
                  'with a round leafy head, a cheeky crooked grin, two stubby root feet; puffs out leaves when surprised',
        'zombie': 'Zombie: a slow, sleepy green-skinned kid sleepwalking with arms forward, messy hair, '
                  'patched orange shirt and brown shorts, big yawn',
        'skeleton': 'Skeleton: a friendly ivory skeleton with a big round skull and rosy cheek dots, a little scarf',
        'wanderman': 'Wanderman: a tall thin wanderer in dark navy night-sky cloth with tiny star dots, '
                     'round head with two soft yellow eyes, long arms, holding a small flower pot',
        'spider': 'Spider: a round fuzzy dark-brown spider with a pastel stripe, short soft legs, two big friendly eyes',
        'slimey': 'Slimey: a wobbly translucent mint-green jelly drop with a pointed curled tip and a happy face (never a cube)',
        'villager': 'Villager: a cheerful round-faced village merchant with a small button nose, two separate eyebrows, '
                    'a straw sun hat and a green apron'}
cells = []
for frame, how in (('idle', 'standing'), ('react', 'surprised jump'), ('portrait', 'head and shoulders portrait')):
    for m, desc in MOBS.items():
        cells.append(dict(id=f'{m}_{frame}', name=f'{desc}, {how}', draft=None))  # drafts copy a known game
chunk('mobs', cells, 21, cols=7, rows=3, style='art/source/v03/chars.png', intro=GAME,
      subject='Peaceful cute ORIGINAL creatures (never scary, never hurt; rounded friendly shapes, no box heads, not resembling any existing game characters), seen from the front, about 26x30 big pixels. '
              'Each column is the same creature: row 1 idle, row 2 surprised jump, row 3 portrait.')

# small icons: UI, trophies, achievements, biome badges, academy, faces, digit skins
small = [k for k in man if k.split('.')[0] in ('ui', 'trophy', 'achievement', 'badge', 'academy', 'face', 'digit_skin')
         and man[k]['frames'] == '1' and man[k]['width'] == '16']
chunk('icons', [dict(id=k, name=nice(k.split('.', 1)[1]) + {'ui': ' (interface icon)', 'trophy': ' trophy',
                                                             'achievement': ' achievement medal', 'badge': ' world badge',
                                                             'academy': ' (learning game piece)', 'face': ' (hero face variant)',
                                                             'digit_skin': ' material texture tile'}[k.split('.')[0]],
                     draft=draft(k)) for k in small], 48,
      cols=8, rows=6, style='art/source/v03/ui.png', intro=GAME, subject=ICON + ' Interface icons are simple bold symbols.')

# effects: 4-frame animations, two per row
cells = []
for k in [k for k in man if k.startswith('fx.')]:
    nm = nice(k[3:])
    cells += [dict(id=f'{k[3:]}_{f}', name=f'{nm} effect, frame {f + 1} of 4', draft=None) for f in range(4)]
chunk('fx', cells, 48, cols=8, rows=6, style='art/source/v03/ui.png', intro=GAME,
      subject='Small animated effects; each run of 4 cells is ONE effect in 4 animation frames that loop smoothly, about 20x20 big pixels.')

EGG = ('a smooth rounded egg in soft pastel colours of that animal with a small cute hint of it on the shell '
       '(feathers, spots, stripes or a tiny paw), never the two-tone speckled egg of a known game')
drawn = [i for f in sorted(glob.glob('art/source/v06/items_[0-9]*.json')) for i in json.load(open(f))['ids']]
byid = {i['id']: i for i in cat['items']}
fix = [i for i in drawn if flagged(i) and not i.endswith('_spawn_egg')]
chunk('itemfix', [dict(id=i, name=f'{ip_name(i, byid[i]["name"])}: {brief(i, 60)}', draft=None) for i in fix], 48,
      cols=8, rows=6, style='art/source/v03/mine.png', intro=GAME, subject=ICON)
eggs = [i for i in drawn if i.endswith('_spawn_egg')]
chunk('eggs', [dict(id=i, name=ip_name(i, byid[i]['name'].replace(' Spawn Egg', '')).replace('Egg', '').strip(' -'), draft=None)
               for i in eggs], 48, cols=8, rows=6, style='art/source/v03/mine.png', intro=GAME,
      subject=ICON + ' Every cell is an egg of the named pet animal: ' + EGG + '.')

for s in specs:
    json.dump(s, open(f'{out}/{s["sheet"]}.json', 'w'), indent=1)
by = {}
for s in specs:
    g = s['sheet'].rsplit('_', 1)[0]
    by[g] = by.get(g, 0) + 1
print(len(specs), 'sheets', by)
