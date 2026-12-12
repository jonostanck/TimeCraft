"""Art gallery page for the simulator site: every sprite cut from the full-set sheets
(art/sprites/v06/<group>, tools/cut_grid.py), shown x2 with its id, in sheet order.
usage: python3 -I sim/web/gallery.py <version>  ->  tmp/sim_site/gallery/v<version>.html"""
import base64, glob, html, json, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ver = sys.argv[1]
SRC, SP = os.path.join(ROOT, 'art/source/v06'), os.path.join(ROOT, 'art/sprites/v06')
TITLES = {'items': 'Przedmioty i bloki', 'pets': 'Zwierzaki', 'mobs': 'Stworki', 'outfits': 'Stroje bohatera',
          'icons': 'Ikony, trofea, odznaki', 'fx': 'Efekty (klatki animacji)'}
DIR = {'itemfix': 'items', 'eggs': 'items'}
groups = {}
for j in sorted(glob.glob(f'{SRC}/*.json')):
    s = os.path.basename(j)[:-5]
    g = DIR.get(s.rsplit('_', 1)[0], s.rsplit('_', 1)[0])
    if g not in TITLES: continue
    for i in json.load(open(j))['ids']:
        if os.path.exists(f'{SP}/{g}/{i}.png') and i not in groups.setdefault(g, []): groups[g].append(i)
secs = []
for g, title in TITLES.items():
    cells = ''.join(
        f'<figure><img src="data:image/png;base64,{base64.b64encode(open(f"{SP}/{g}/{i}.png", "rb").read()).decode()}" '
        f'alt="{html.escape(i)}"><figcaption>{html.escape(i)}</figcaption></figure>' for i in groups.get(g, []))
    secs.append(f'<section><h2>{title} <small>{len(groups.get(g, []))}</small></h2><div class="grid">{cells}</div></section>')
page = f'''<!DOCTYPE html>
<html lang="pl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>TimeCraft — galeria grafik v{ver}</title>
<style>
:root{{color-scheme:light dark;--bg:light-dark(#1d3d7a,#0d1a3a);--ink:#fff8ec;--card:light-dark(#2a5296,#16295a)}}
*{{box-sizing:border-box;min-width:0}}
body{{margin:0;background:var(--bg);color:var(--ink);font:15px/1.4 system-ui,sans-serif}}
main{{max-width:1200px;margin:0 auto;padding:24px 16px 48px}}
a{{color:inherit}} h1{{font-size:28px;margin:8px 0}} h2{{font-size:20px;margin:28px 0 10px}} small{{opacity:.7;font-weight:400}}
p{{opacity:.85;margin:0 0 8px}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(96px,1fr));gap:8px}}
figure{{margin:0;background:var(--card);border-radius:8px;padding:8px 4px;display:flex;flex-direction:column;align-items:center;gap:6px}}
img{{image-rendering:pixelated;zoom:2;max-width:100%}}
figcaption{{font-size:11px;opacity:.75;word-break:break-all;text-align:center}}
</style></head><body><main>
<a href="../index.html">← wszystkie wersje</a>
<h1>Galeria grafik (v{ver})</h1>
<p>Wszystkie elementy wycięte z arkuszy, w natywnej siatce pikseli, pokazane ×2. Nazwy to identyfikatory z katalogu gry.
Na opasce pojawią się w kolejnych wersjach, razem z modułami gry, które ich używają.</p>
{''.join(secs)}
</main></body></html>'''
out = os.path.join(ROOT, 'tmp/sim_site/gallery'); os.makedirs(out, exist_ok=True)
open(os.path.join(out, f'v{ver}.html'), 'w', encoding='utf-8').write(page)
print(os.path.join(out, f'v{ver}.html'), len(page))
