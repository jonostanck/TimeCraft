"""Add a build's browser simulator to the simulator site (one artifact with every released version).
usage: python3 -I sim/web/site.py <build_dir> [version]
  -> tmp/sim_site/sims/v<version>.html and tmp/sim_site/index.html
The list of published versions is sim/published.txt (committed): the artifact keeps the old
sims, so the index must list them all. Publish index.html + the new sims/v<ver>.html (patch)."""
import datetime, html, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
build = os.path.abspath(sys.argv[1])
main = open(os.path.join(build, 'lua', 'main.lua'), encoding='utf-8').read()
ver = sys.argv[2] if len(sys.argv) > 2 else re.search(r"local VERSION = '([^']+)'", main).group(1)
site = os.path.join(ROOT, 'tmp', 'sim_site')
os.makedirs(os.path.join(site, 'sims'), exist_ok=True)
sim = open(os.path.join(build, 'simulator.html'), encoding='utf-8').read()
open(os.path.join(site, 'sims', f'v{ver}.html'), 'w', encoding='utf-8').write(sim)

lst = os.path.join(ROOT, 'sim', 'published.txt')
rows = [l.split('\t') for l in open(lst, encoding='utf-8').read().splitlines() if l.strip()] if os.path.exists(lst) else []
if ver not in [r[0] for r in rows]:
    rows.append([ver, datetime.date.today().isoformat()])
    open(lst, 'w', encoding='utf-8').write(''.join(f'{v}\t{d}\n' for v, d in rows))
key = lambda r: tuple(int(x) for x in r[0].split('.'))
rows.sort(key=key, reverse=True)
items = ''.join(
    f'<li><a href="sims/v{html.escape(v)}.html"><b>v{html.escape(v)}</b><span>{html.escape(d)}</span>'
    f'{"<em>najnowsza</em>" if i == 0 else ""}</a></li>' for i, (v, d) in enumerate(rows))
page = f'''<!DOCTYPE html>
<html lang="pl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>TimeCraft — symulatory</title>
<meta name="claude:search" content="Lista wersji tarczy TimeCraft (pixel-art, opaska 212x520) z symulatorem w przeglądarce dla każdej wersji. Wybierz wersję, aby uruchomić tarczę: zmieniaj godzinę, kroki, baterię i przechylenie ręki, klikaj GRAJ.">
<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=Jersey+10&display=swap" rel="stylesheet">
<style>
:root{{color-scheme:light dark;--bg:light-dark(#1d3d7a,#0d1a3a);--ink:#fff8ec;--card:light-dark(#2a5296,#16295a);--acc:#5bd15b}}
*{{box-sizing:border-box;min-width:0}}
body{{margin:0;background:var(--bg);color:var(--ink);font:17px/1.5 system-ui,sans-serif}}
main{{max-width:640px;margin:0 auto;padding:32px 16px 48px}}
h1{{font:48px/1.05 'Jersey 10',system-ui;margin:0 0 8px;letter-spacing:.5px}}
p{{margin:0 0 24px;opacity:.85}}
ul{{list-style:none;margin:0;padding:0;display:grid;gap:10px}}
a{{display:flex;align-items:center;gap:14px;padding:14px 18px;min-height:56px;border-radius:12px;background:var(--card);color:inherit;text-decoration:none;border:2px solid transparent}}
a:hover,a:focus-visible{{border-color:var(--acc);outline:none}}
b{{font:30px/1 'Jersey 10',system-ui;font-weight:400}}
span{{opacity:.75;font-size:15px}}
em{{margin-left:auto;font-style:normal;font-size:14px;background:var(--acc);color:#0e3a08;padding:3px 10px;border-radius:99px;font-weight:600}}
</style></head><body><main>
<h1>TimeCraft — symulatory</h1>
<p>Każda wydana wersja tarczy jako symulator w przeglądarce: ten sam kod Lua co na opasce. Wygląd jest przybliżony; ostateczny test robimy na opasce.</p>
<ul>{items}</ul>
</main></body></html>
'''
open(os.path.join(site, 'index.html'), 'w', encoding='utf-8').write(page)
print(site, 'v' + ver, len(rows), 'versions')
