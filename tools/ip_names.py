"""Names and design briefs from docs/content/ip-safe-renames.md (owner revision 2 for names; the audit's
design briefs still apply). Used by the art specs so no sheet is drawn from a known game's
names or designs.
  ip_name(id, name) -> the safe English name;
  brief(id) -> a short design brief or ''."""
import re

DOC = 'docs/content/ip-safe-renames.md'
# revision 2 (owner): word replacements on English names, longest first
REV2 = [('ancient debris', 'Ancient Ore'), ('glow berries', 'Shine Berries'), ('soul sand', 'Spirit Sand'),
        ('end stone', 'Endless Stone'), ('netherrack', 'Cinder Stone'), ('netherite', 'Neverite'),
        ('glowstone', 'Glowrock'), ('redstone', 'Red Dust'), ('mooshroom', 'Mashroom'),
        ('deepslate', 'Deepstone'), ('prismarine', 'Prismstone'), ('purpur', 'Purpura'),
        ('dripleaf', 'Droopleaf'), ('warped', 'Twisted'), ('nether', 'Never'), ('creeper', 'Creepy'),
        ('enderman', 'Wanderman'), ('spawn egg', 'Egg')]

_briefs = {}
for line in open(DOC, encoding='utf-8'):
    m = re.match(r'^\| [a-z_]+ \| ((?:`[a-z0-9_]+`(?:, )?)+) \| (.+?) \|\s*$', line)
    if m:
        text = m.group(2)
        main = text.split(' Avoid:')[0].strip()
        avoid = text.split(' Avoid:')[1].strip() if ' Avoid:' in text else ''
        for i in re.findall(r'`([a-z0-9_]+)`', m.group(1)):
            _briefs[i] = (main, avoid)


def ip_name(i, name):
    out = name
    for a, b in REV2:
        out = re.sub(re.escape(a), b, out, flags=re.I)
    return out


def flagged(i): return i in _briefs


def brief(i, limit=150):
    if i not in _briefs:
        return ''
    main, avoid = _briefs[i]
    s = main if len(main) <= limit else main[:limit].rsplit(' ', 1)[0] + '…'
    return s  # one short sentence (owner: keep prompts lean); the avoid lists stay in the doc
