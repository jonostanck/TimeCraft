"""Fit the owner's night picture onto the day picture so that their outlines cover each other as much
as possible (day and night cross-fade without anything moving). The night picture's opaque part is
shrunk nearest-neighbour (pixel look kept) to sizes around the day outline's, and every size is tried
at shifts of a few pixels. The best one is written on the day picture's canvas.
usage: python3 -I tools/align_night.py <night.png> <day.png> <out.png>
Prints the share of outline pixels that differ."""
import subprocess, sys

night, day, out = sys.argv[1:4]
SPAN, SHIFT = 8, 8  # sizes tried: day outline +-SPAN px; shifts: +-SHIFT px


def magick(*a, data=False):
    r = subprocess.run(['magick', *a], capture_output=True, check=True)
    return r.stdout if data else r.stdout.decode()


def rows(png, w, h):
    """The picture's opaque part (alpha >= 50 %) as one bit mask (int) per row."""
    raw = magick(png, '-alpha', 'extract', '-threshold', '50%', '-depth', '8', 'gray:-', data=True)
    return [sum(1 << x for x in range(w) if raw[y * w + x]) for y in range(h)]


def outline(png):
    """x, y, w, h of the opaque part, also when it touches the edges."""
    w, h, x, y = map(int, magick(png, '-alpha', 'extract', '-threshold', '50%', '-bordercolor', 'black',
                                 '-border', '1', '-trim', '-format', '%w %h %X %Y', 'info:').split())
    return x - 1, y - 1, w, h


W, H = map(int, magick(day, '-format', '%w %h', 'info:').split())
day_rows = rows(day, W, H)
dx, dy, dw, dh = outline(day)
nx, ny, nw, nh = outline(night)
crop = f'{nw}x{nh}+{nx}+{ny}'
best = None
for w in range(max(1, dw - SPAN), dw + SPAN + 1):
    for h in range(max(1, dh - SPAN), dh + SPAN + 1, 2):
        part = magick(night, '-crop', crop, '+repage', '-sample', f'{w}x{h}!', '-alpha', 'extract',
                      '-threshold', '50%', '-depth', '8', 'gray:-', data=True)
        prow = [sum(1 << x for x in range(w) if part[y * w + x]) for y in range(h)]
        cx, cy = dx + (dw - w) // 2, dy + (dh - h) // 2  # centred on the day outline
        for sy in range(-SHIFT, SHIFT + 1):
            for sx in range(-SHIFT, SHIFT + 1):
                x0, y0 = cx + sx, cy + sy
                mask = (1 << W) - 1
                diff = 0
                for y in range(H):
                    py = y - y0
                    r = prow[py] if 0 <= py < h else 0
                    r = (r << x0 if x0 >= 0 else r >> -x0) & mask
                    diff += (r ^ day_rows[y]).bit_count()
                if best is None or diff < best[0]:
                    best = (diff, w, h, x0, y0)
diff, w, h, x0, y0 = best
magick(night, '-crop', crop, '+repage', '-sample', f'{w}x{h}!', '-background', 'none',
       '-extent', f'{W}x{H}{-x0:+d}{-y0:+d}', 'PNG32:' + out)
print(f'{out}: {w}x{h} at {x0},{y0}, outline differs {100 * diff / (W * H):.1f} %')
