"""Collapse strips only if every RGBA cell is byte-identical; preserve distinct artwork."""
import subprocess
import sys
from pathlib import Path

folder, out, dimensions = map(Path, sys.argv[1:])
compacted = {}
sizes = {}
strips = [('icons', 44), ('icons_s', 22), ('crack', 44)]
for path in sorted(folder.glob('*.png')):
    name = path.stem
    frames = (12 if name.startswith('dg_tool_') else
              4 if name.startswith('pet_') else
              5 if name.startswith(('hero_band_', 'wf_band_', 'wfn_band_', 'dg_band_', 'dg_arm_', 'watch_band_', 'watchn_band_', 'face_band_')) else 0)
    if frames:
        width = int(subprocess.check_output(['magick', 'identify', '-format', '%w', str(path)], text=True))
        if width % frames == 0:
            strips.append((name, width // frames))
for name, cell in strips:
    path = folder / (name + '.png')
    width, height = map(int, subprocess.check_output(
        ['magick', 'identify', '-format', '%w %h', str(path)], text=True).split())
    if width <= cell or width % cell:
        continue
    rgba = subprocess.check_output(['magick', str(path), '-depth', '8', 'RGBA:-'])
    rows = [rgba[y * width * 4:(y + 1) * width * 4] for y in range(height)]
    first = b''.join(row[:cell * 4] for row in rows)
    if not all(b''.join(row[x * 4:(x + cell) * 4] for row in rows) == first
               for x in range(cell, width, cell)):
        continue
    subprocess.run(['magick', str(path), '-crop', f'{cell}x{height}+0+0', '+repage',
                    'PNG32:' + str(path)], check=True)
    compacted[name] = cell
    sizes[name] = (width, height)
out.write_text('return {\n' + ''.join("  ['%s'] = %d,\n" % item for item in compacted.items()) + '}\n')
dimensions.write_text(''.join(f'{name} {w} {h}\n' for name, (w, h) in sizes.items()))
print('compacted strips:', ', '.join(compacted) or 'none')
