"""Night version of a day drawing, from the same pixels (v0.6.14, owner: nothing may jump between
day and night; the hero, the dog and the home get a night tint too, still readable).
usage: python3 -I tools/night_grade.py <in.png> <out.png> [land|far|char|home]
land: moonlit landscape (darker, bluer); far: the same with no glow (far layers: a desert's
sunlit sand has the colours of a glow); char: lighter tint that keeps the figure's contrast;
home: as char, and the glass of the cabin's windows and lantern lights up warm.
Small bright saturated spots (crystals, lava drops, flames) keep most of their glow; large bright
areas (a desert's sunlit sand) do not: a spot glows only if a 4 px disc opening removes it."""
import os, subprocess, sys, tempfile

src, dst = sys.argv[1], sys.argv[2]
kind = sys.argv[3] if len(sys.argv) > 3 else 'land'
mul, add, keep = {'land': ('0.42,0.48,0.78', '0.02,0.03,0.08', 0.75), 'far': ('0.42,0.48,0.78', '0.02,0.03,0.08', 0),
                  'char': ('0.70,0.74,0.92', '0.01,0.02,0.05', 0.6),
                  'home': ('0.66,0.70,0.90', '0.01,0.02,0.05', 0.6)}[kind]
tmp = tempfile.mkdtemp(dir='tmp')
cand, glow, night = (os.path.join(tmp, n) for n in ('cand.png', 'glow.png', 'night.png'))
run = lambda *a: subprocess.run(a, check=True)
# candidate glow pixels, then only the small ones (candidate minus its opening)
run('magick', src, '-alpha', 'off', '-fx',
    'ss=(max(max(r,g),b)-min(min(r,g),b)); (max(max(r,g),b)>0.9 && ss>0.65) ? 1 : 0', '-colorspace', 'gray', cand)
run('magick', cand, '(', '+clone', '-morphology', 'Open', 'Disk:4', '-morphology', 'Dilate', 'Disk:2', ')', '-compose', 'Minus_Src', '-composite', glow)
# the tinted picture
expr = f'kk=channel({mul},1,1); u*kk+channel({add},0,0)'
cmd = ['magick', src, '-channel', 'RGB', '-fx', expr, '+channel']
if kind in ('char', 'home'): cmd += ['-sigmoidal-contrast', '2,45%']
run(*cmd, 'PNG32:' + night)
# glowing spots: mostly their day colour
run('magick', night, src, glow, '-channel', 'RGB', '-fx', f'u[0]*(1-u[2].r*{keep})+u[1]*u[2].r*{keep}', '+channel',
    '-delete', '1,2', 'PNG32:' + night)
if kind == 'home':
    # glass: light grey pixels inside the cabin's two windows and its lantern (cabin pixels)
    # (v0.6.22: every pixel of the eight window panes, so no grey patches stay in the glass)
    panes = ((88, 65, 90, 71), (93, 65, 96, 71), (88, 74, 90, 80), (93, 74, 96, 80),
             (121, 67, 124, 73), (126, 67, 128, 73), (121, 75, 124, 81), (126, 75, 128, 81))
    near = ' || '.join(f'(i>={x0} && i<={x1} && j>={y0} && j<={y1})' for x0, y0, x1, y1 in panes)
    run('magick', night, src, '-channel', 'RGB', '-fx',
        f'({near}) ? channel(1.0,0.82,0.36,1,1)*(0.62+0.45*max(max(v.r,v.g),v.b)) : u',
        '+channel', '-delete', '1', 'PNG32:' + night)
    # the porch lantern (v0.6.22, owner: it looked bitten and unlit): its whole glass box glows warm,
    # brightest where the day glass is light; the metal frame around it stays as tinted
    run('magick', night, src, '-channel', 'RGB', '-fx',
        '(i>=28 && i<=33 && j>=69 && j<=76) ? channel(1.0,0.86,0.45,1,1)*(0.78+0.3*max(max(v.r,v.g),v.b)) : u',
        '+channel', '-delete', '1', 'PNG32:' + night)
run('magick', night, '-channel', 'A', '-threshold', '50%', '+channel', 'PNG32:' + dst)
for f in (cand, glow, night): os.path.exists(f) and os.remove(f)
os.rmdir(tmp)
