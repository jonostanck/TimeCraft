"""Make a self-contained browser simulator (one HTML file) from a face build directory.
usage: python3 -I sim/web/build_sim.py <build_dir>   ->  <build_dir>/simulator.html, <build_dir>/sim_web/
sim_web/ is the same page for a web server whose content security policy forbids inline scripts (script-src
'self'): index.html with its two scripts in files of their own (fengari.js, sim.js)."""
import base64, json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
build = os.path.abspath(sys.argv[1])
read = lambda p: open(p, encoding='utf-8').read()
sources = {
    'modules': {m: read(os.path.join(ROOT, 'sim', 'mock', m + '.lua')) for m in ('lvgl', 'dataman', 'scene')},
    'main': read(os.path.join(build, 'lua', 'main.lua')),
    'driver': read(os.path.join(ROOT, 'sim', 'web', 'driver.lua')),
}
pngs = os.path.join(build, 'png')
images = {f[:-4]: 'data:image/png;base64,' + base64.b64encode(open(os.path.join(pngs, f), 'rb').read()).decode()
          for f in sorted(os.listdir(pngs)) if f.endswith('.png')}
html = read(os.path.join(ROOT, 'sim', 'web', 'template.html'))
html = html.replace('/*FENGARI*/', read(os.path.join(ROOT, 'sim', 'web', 'vendor', 'fengari-web.js')).replace('</script', '<\\/script'))
html = html.replace('/*LUA_SOURCES*/', json.dumps(sources).replace('</', '<\\/'))
html = html.replace('/*IMAGES*/', json.dumps(images))
out = os.path.join(build, 'simulator.html')
# a literal U+FFFD (in the bundled Fengari) is refused by the artifact host: write it as a JS escape
open(out, 'w', encoding='utf-8').write(html.replace('\ufffd', '\\uFFFD'))
print(out)
web = os.path.join(build, 'sim_web')
os.makedirs(web, exist_ok=True)
page = html.replace('\ufffd', '\\uFFFD')
for name in ('fengari.js', 'sim.js'):
    m = re.search(r'<script>(.*?)</script>', page, re.S)
    open(os.path.join(web, name), 'w', encoding='utf-8').write(m.group(1))
    page = page[:m.start()] + f'<script src="{name}"></script>' + page[m.end():]
open(os.path.join(web, 'index.html'), 'w', encoding='utf-8').write(page)
