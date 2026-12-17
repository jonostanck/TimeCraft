"""Cut a picture's left part off along a scalloped edge (round bumps, like petals or cloth), the new edge
outlined in the picture's own outline colour (its darkest pixel), the result trimmed.
usage: python3 -I tools/scallop_edge.py <in.png> <out.png> <x> <r>   (the edge about x, bumps r px)"""
import math, subprocess, sys

src, out, x0, r = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', src], text=True).split())
px = bytearray(subprocess.check_output(['magick', src, '-depth', '8', 'RGBA:-']))
solid = lambda x, y: 0 <= x < w and 0 <= y < h and px[4 * (y * w + x) + 3] > 128
edge = [x0 - round(math.sqrt(max(0, r * r - (y % (2 * r) - r) ** 2))) for y in range(h)] # bumps to the left
dark = min((sum(px[i:i + 3]), bytes(px[i:i + 3])) for i in range(0, len(px), 4) if px[i + 3] > 128)[1]
cut = {(x, y) for y in range(h) for x in range(min(edge[y], w)) if solid(x, y)}
for x, y in cut:
    px[4 * (y * w + x) + 3] = 0
for y in range(h):
    for x in range(w):
        if solid(x, y) and any(n in cut for n in ((x - 1, y), (x, y - 1), (x, y + 1))):
            px[4 * (y * w + x):4 * (y * w + x) + 3] = dark
subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'RGBA:-', '-trim', '+repage', f'PNG32:{out}'],
               input=bytes(px), check=True)
