"""Generate one AI sprite sheet of a full-set group (v0.6.4, owner: generate the whole set in sheets,
cheaply; show the first sheet of each group before the rest).

A sheet is a strict grid of cells on magenta. The images sent with the prompt:
1. a style reference: an approved sheet from art/source;
2. a content guide: the handoff drafts of the same items, in the same grid cells. They show WHAT
   each cell is, not how to draw it.
The prompt text and the cell order are kept next to the image:
- art/prompts/v06/<sheet>.txt;
- art/source/v06/<sheet>.json (cells -> ids), for cutting.
Calls tools/imagegen.sh (QUALITY=medium unless given).

usage: python3 -I tools/sheetgen.py <spec.json>
spec: { "sheet": name, "cols": 8, "rows": 6, "style": path, "intro": text, "subject": text,
        "cells": [ {"id": "...", "name": "...", "draft": "handoff path or null"}, ... ],
        "quality": "medium", "size": "1536x1024" }"""
import json, os, subprocess, sys

spec = json.load(open(sys.argv[1]))
name, cols, rows = spec['sheet'], spec['cols'], spec['rows']
size = spec.get('size', '1536x1024')
W, H = map(int, size.split('x'))
cells = spec['cells']
assert len(cells) <= cols * rows, (len(cells), cols * rows)
os.makedirs('art/prompts/v06', exist_ok=True)
os.makedirs('art/source/v06', exist_ok=True)
os.makedirs('tmp/sheets', exist_ok=True)

# content guide: drafts placed in the same grid cells (empty cells stay magenta)
guide = f'tmp/sheets/{name}_guide.png'
cw, ch = W // cols, H // rows
args = ['magick', '-size', size, 'xc:#FF00FF']
have_draft = False
for i, c in enumerate(cells):
    d = c.get('draft')
    if not d or not os.path.exists(d):
        continue
    have_draft = True
    x, y = (i % cols) * cw, (i // cols) * ch
    args += ['(', d, '-filter', 'point', '-resize', f'{int(cw * 0.7)}x{int(ch * 0.7)}', ')',
             '-gravity', 'northwest', '-geometry', f'+{x + int(cw * 0.15)}+{y + int(ch * 0.15)}', '-composite']
subprocess.run(args + [guide], check=True)

lines = []
for r in range(rows):
    row = cells[r * cols:(r + 1) * cols]
    if row:
        lines.append(f'row {r + 1}: ' + '; '.join(c['name'] for c in row) + '.')
prompt = (spec['intro'].strip() + '\n'
          + f'Image 1 is the STYLE reference: match exactly its art style, palette, outline weight, shading and level of detail.\n'
          + (f'Image 2 is a rough CONTENT guide with the same grid: in each cell it shows WHAT that cell depicts (an old low-quality draft). Use it only to know the subject; redraw everything in the style of image 1, never copy the draft pixels.\n' if have_draft else '')
          + f'Canvas {size}, a strict grid of {cols} columns x {rows} rows, one subject centred in each cell with at least 25 px of background around it. '
          + 'Background: solid flat pure magenta #FF00FF. No text, no labels, no numbers, no frames, no grid lines, no shadows on the background, no magenta inside the sprites.\n'
          + spec['subject'].strip() + '\n'
          + 'Cells, left to right, top to bottom:\n' + '\n'.join(lines) + '\n')
pf = f'art/prompts/v06/{name}.txt'
open(pf, 'w').write(prompt)
json.dump({'cols': cols, 'rows': rows, 'size': size, 'ids': [c['id'] for c in cells]},
          open(f'art/source/v06/{name}.json', 'w'), indent=1)
refs = [spec['style']] + ([guide] if have_draft else [])
env = dict(os.environ, QUALITY=spec.get('quality', 'medium'))
out = subprocess.run(['tools/imagegen.sh', f'art/source/v06/{name}', pf, size, spec.get('model', 'openai/gpt-image-2'), *refs],
                     env=env, check=True, capture_output=True, text=True).stdout
print(out.strip())
