"""Make a self-contained browser simulator (one HTML file) from a face build directory.
usage: python3 -I sim/web/build_sim.py <build_dir>   ->  <build_dir>/simulator.html"""
import base64, json, os, sys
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
# world choice (v0.6.5): the worlds in the build's assets (w_<world>_mea_d or _mea_n), named for the panel;
# the face is restarted with TC_LOOK = { biome = <world> } (the appearance the save will hold)
WORLD_NAMES = {'plains': 'Równiny', 'forest': 'Las', 'mine': 'Kopalnia', 'lush': 'Bujne jaskinie',
               'snow': 'Śnieżna tajga', 'jungle': 'Dżungla', 'desert': 'Pustynia', 'ocean': 'Ocean',
               'cherry': 'Wiśniowy gaj', 'never': 'Never — Dolina Wulkanów', 'endless': 'Endless — Gwiezdne Wyspy'}
worlds = {w: n for w, n in WORLD_NAMES.items() if w == 'plains' or (f'w_{w}_mea_d' in images or f'w_{w}_mea_n' in images)}
html = read(os.path.join(ROOT, 'sim', 'web', 'template.html'))
html = html.replace('/*WORLDS*/', json.dumps(worlds, ensure_ascii=False))
html = html.replace('/*FENGARI*/', read(os.path.join(ROOT, 'sim', 'web', 'vendor', 'fengari-web.js')).replace('</script', '<\\/script'))
html = html.replace('/*LUA_SOURCES*/', json.dumps(sources).replace('</', '<\\/'))
html = html.replace('/*IMAGES*/', json.dumps(images))
out = os.path.join(build, 'simulator.html')
open(out, 'w', encoding='utf-8').write(html)
print(out)
