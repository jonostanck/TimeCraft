# lexicon_check.py <dir>: every lexicon picture as the game shows it against its cut file (strip, window, zoom,
# alpha to the pixel). <dir>/lx<z>.txt: lua5.4 tests/face_render.lua <bundle> <dir>/lx<z>.txt 12 48 10 lexall_<z>, z = 1..4
import json, sys, numpy as np
from PIL import Image
T = sys.argv[1]
lex = json.load(open('art/source/academy/lexicon.json'))
want = [e['asset'] for c in lex for e in c['entries']]
cat = [c['id'] for c in lex for e in c['entries']]
strips = {}
def strip(n):
  if n not in strips: strips[n] = np.array(Image.open(f'tmp/app_build_classic/png/{n}.png').convert('RGBA')).astype(int)
  return strips[n]
bad = 0; worst = 0
for z in (1, 2, 3, 4):
  rows = [l.split() for l in open(f'{T}/lx{z}.txt') if 'a_lex' in l or 'a_ls' in l]
  assert len(rows) == 500, (z, len(rows))
  for i, r in enumerate(rows):
    x, y = int(r[1]), int(r[2]); name = r[3].split('/')[-1][:-4]
    cx0, cy0, cx1, cy1 = map(int, r[5:9]); zoom = int(r[9]) if len(r) > 9 else 1
    small = name.startswith('a_ls')
    fw = 22 if small else 44
    ok_name = name == (f"a_ls{i // 50 + 1:02d}" if small else f"a_lex{i // 10 + 1:02d}") and small == (z == 1)
    ok_zoom = zoom == (2 if z >= 4 else 1)
    w = cx1 - cx0
    c0 = (cx0 - x) / zoom; r0 = (cy0 - y) / zoom
    first = i % 50 if small else i % 10
    ok_win = w == fw * zoom and cy1 - cy0 == fw * zoom and c0 == first * fw and r0 == 0
    shown = strip(name)[:, int(c0):int(c0) + fw]
    src = np.array(Image.open(f"art/source/academy/{want[i]}.png").convert('RGBA')).astype(int)
    if small: src = src[::2, ::2]
    a_ok = ((shown[:, :, 3] > 0) == (src[:, :, 3] > 0)).all()
    m = src[:, :, 3] > 0
    d = np.abs(shown[:, :, :3] - src[:, :, :3])[m].mean() if m.any() else 0
    worst = max(worst, d)
    if not (ok_name and ok_zoom and ok_win and a_ok and d < 12):
      bad += 1
      if bad < 15: print('BAD', z, i + 1, want[i], name, ok_name, ok_zoom, ok_win, a_ok, round(d, 1))
print('checked 4 x 500, bad', bad, 'worst colour diff', round(worst, 2))
