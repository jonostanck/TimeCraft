"""Generate neutral stand-ins with the v0.6.24 asset dimensions; no artwork required."""
import re
import subprocess
import sys
from pathlib import Path

manifest, dest = Path(sys.argv[1]), Path(sys.argv[2])
assets = re.findall(r"^\s*(\w+) = \{ (\d+), (\d+)(?:, \d+){0,2} \},", manifest.read_text(), re.M)
font = str(Path('art/font/ttf/Jersey20-Regular.ttf').resolve())
for name, ws, hs in assets:
    if name in ('font', 'font_big', 'font_date', 'font_steps'):
        continue
    w, h = int(ws), int(hs)
    replacement = Path('art/new') / (name + '.png')
    if replacement.exists():
        size = subprocess.check_output(['magick', 'identify', '-format', '%w %h', str(replacement)], text=True)
        if size != f'{w} {h}':
            sys.exit(f'{replacement}: expected {w}x{h}, got {size}')
        subprocess.run(['magick', str(replacement), f'PNG32:{dest / (name + ".png")}'], check=True)
        continue
    cmd = ['magick', '-size', f'{w}x{h}', 'xc:none']
    if name.startswith('dig_') and name in ('dig_stone', 'dig_wood', 'dig_glow'):
        cmd += ['-font', font, '-pointsize', '58', '-fill', '#f4f4f4', '-gravity', 'northwest']
        for i in range(10):
            cmd += ['-annotate', f'+{i * 50 + 10}+0', str(i)]
    elif name in ('g_left', 'g_tri_l', 'g_chev', 'g_tri_r', 'g_play', 'arrow_r'):
        left = name in ('g_left', 'g_tri_l')
        start, end = (w - 3, 2) if left else (2, w - 3)
        cmd += ['-fill', 'none', '-stroke', '#eeeeee', '-strokewidth', '2',
                '-draw', f'polyline {start},2 {end},{h // 2} {start},{h - 3}']
    elif name.startswith(('l_', 'w_')) and not name.endswith('_home'):
        # Empty scene layers, with a neutral ground to anchor the watchface.
        if '_mea_' in name or '_und_' in name or name.endswith('_sky'):
            color = '#424850' if '_mea_' in name else '#30343a'
            cmd += ['-fill', color, '-draw', f'rectangle 0,0 {w-1},{h-1}']
    elif name.startswith(('glow_', 'smoke_', 'glint')) or name in ('firefly', 'star'):
        pass
    else:
        # Sprite strips keep their cell boundaries, so clipped animation frames remain visible.
        cell = w
        if name == 'icons': cell = 44
        elif name == 'icons_s': cell = 22
        elif name == 'crack': cell = 44
        elif name.startswith(('hero_band_',)): cell = w // 5
        elif name.startswith(('wf_band_', 'wfn_band_', 'dg_band_')): cell = w // 5
        elif name.startswith('pet_'): cell = w // 4
        elif name.startswith('dg_arm_'): cell = w // 5
        elif name.startswith('dg_tool_'): cell = w // 12
        selected = name.endswith('_on') or name in ('f_sel', 'f_row_sel', 'btn_p')
        overlay = name in ('f_sel', 'f_row_sel', 'crack')
        fill = 'none' if overlay else ('#717981' if selected else '#4c535b')
        stroke = '#e0dfd8' if selected else '#9299a0'
        cmd += ['-fill', fill, '-stroke', stroke, '-strokewidth', '1']
        for x in range(0, w, cell):
            x2 = min(x + cell - 1, w - 1)
            cmd += ['-draw', f'rectangle {x},0 {x2},{h-1}']
            if not name.startswith(('f_', 'btn', 'badge_', 'plaque')) and cell >= 12 and h >= 12:
                cmd += ['-draw', f'line {x+3},3 {x2-3},{h-4} line {x2-3},3 {x+3},{h-4}']
    cmd += [f'PNG32:{dest / (name + ".png")}']
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
