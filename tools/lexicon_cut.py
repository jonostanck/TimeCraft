"""Cut an owner's transparent lexicon sheet (art/source/academy/lexicon/owner/category_NN.png) into its
pictures, in reading order, each whole: alpha blobs to the grid cell of their middle, a minor part to the
nearest main one (a shower's drops); scaled to fit S x S (default 44) nearest-neighbour (MODE=box: smooth).
usage: COLS=n .venv/bin/python -I tools/lexicon_cut.py sheet.png outdir count  (COLS: 6 for home, else 5)
The cut files go to art/source/academy/lexicon/lex_NNN.png in lexicon.json's order (owner 2026-12-18)."""
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage

src, out, want = sys.argv[1], sys.argv[2], int(sys.argv[3])
COLS = int(os.environ.get('COLS', '5'))
os.makedirs(out, exist_ok=True)
for f in os.listdir(out): os.remove(os.path.join(out, f))
im = np.array(Image.open(src).convert('RGBA')).astype(int)
A = im[:, :, 3] > 128
rgb = im[:, :, :3]

blob, n = ndimage.label(A, structure=np.ones((3, 3)))
ys, xs = np.where(A)
X0, X1, Y0, Y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
NR = -(-want // COLS)
cw, ch = (X1 - X0) / COLS, (Y1 - Y0) / NR
cells, ids = {}, {}
for idx, sl in enumerate(ndimage.find_objects(blob)):
  if sl is None: continue
  m = blob[sl] == idx + 1
  if m.sum() < 25: continue # (specks)
  cy, cx = ndimage.center_of_mass(m)
  key = (min(NR - 1, int((cy + sl[0].start - Y0) // ch)), min(COLS - 1, int((cx + sl[1].start - X0) // cw)))
  ids.setdefault(key, []).append(idx + 1)
  b = cells.get(key)
  cells[key] = (sl[0].start, sl[0].stop, sl[1].start, sl[1].stop) if not b else \
    (min(b[0], sl[0].start), max(b[1], sl[0].stop), min(b[2], sl[1].start), max(b[3], sl[1].stop))
# a minor part (not its cell's biggest) goes to the nearest main part (bounding boxes' gap): drops under a
# shower fall into the next row's cell
boxes = {i + 1: sl for i, sl in enumerate(ndimage.find_objects(blob)) if sl is not None}
size = np.bincount(blob.ravel())
main = {k: max(v, key=lambda b: size[b]) for k, v in ids.items()}
def gap(a, b):
  A_, B_ = boxes[a], boxes[b]
  dy = max(0, A_[0].start - B_[0].stop, B_[0].start - A_[0].stop)
  dx = max(0, A_[1].start - B_[1].stop, B_[1].start - A_[1].stop)
  return max(dx, dy)
ids2 = {k: [main[k]] for k in ids}
for k, v in ids.items():
  for b in v:
    if b != main[k]: ids2[min(main, key=lambda kk: gap(b, main[kk]))].append(b)
moved = [(k, b) for k, v in ids2.items() for b in v if b not in ids[k]]
if moved: print('moved', moved)
ids = ids2
cells = {}
for k, v in ids.items():
  cells[k] = (min(boxes[b][0].start for b in v), max(boxes[b][0].stop for b in v),
              min(boxes[b][1].start for b in v), max(boxes[b][1].stop for b in v))
keys = sorted(cells)
miss = [(j, i) for j in range(NR) for i in range(COLS) if (j, i) not in cells and j * COLS + i < want]
if miss or len(keys) != want: print('CELLS', len(keys), 'of', want, 'missing', miss)
keys = keys[:want]

# each sprite whole, scaled down smoothly to fit S x S (owner 2026-12-18: no grid, they are drawn smooth);
# premultiplied box filter, alpha binary; MODE=nearest for the plain sampling instead
S = int(os.environ.get('S', '44'))
NEAREST = os.environ.get('MODE', 'nearest') == 'nearest'
for k_, key in enumerate(keys):
  y0, y1, x0, x1 = cells[key]
  mine = np.isin(blob[y0:y1, x0:x1], ids[key]) & A[y0:y1, x0:x1]
  sub = rgb[y0:y1, x0:x1]
  h, w = mine.shape
  sc = (S - 2) / max(h, w)
  nw, nh = max(1, round(w * sc)), max(1, round(h * sc))
  if NEAREST:
    yy = ((np.arange(nh) + 0.5) / sc).astype(int).clip(0, h - 1)
    xx = ((np.arange(nw) + 0.5) / sc).astype(int).clip(0, w - 1)
    c2, a2 = sub[np.ix_(yy, xx)].astype(float), mine[np.ix_(yy, xx)] * 255.0
  else:
    a2 = np.array(Image.fromarray((mine * 255).astype(np.uint8), 'L').resize((nw, nh), Image.BOX)).astype(float)
    pm = Image.fromarray((sub * mine[:, :, None]).clip(0, 255).astype(np.uint8), 'RGB').resize((nw, nh), Image.BOX)
    c2 = np.array(pm).astype(float) * 255 / np.maximum(a2[:, :, None], 1)
  o = np.zeros((S, S, 4), np.uint8)
  ox, oy = (S - nw) // 2, (S - nh) // 2
  o[oy:oy + nh, ox:ox + nw, :3] = c2.clip(0, 255)
  o[oy:oy + nh, ox:ox + nw, 3] = np.where(a2 >= 128, 255, 0)
  Image.fromarray(o, 'RGBA').save(f'{out}/{k_ + 1:03d}.png')
print('ok', len(keys))
