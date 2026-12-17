"""Write an indexed PNG with the exact RGBA values of a small test image."""
import struct
import subprocess
import sys
import zlib
from pathlib import Path

src, dst = map(Path, sys.argv[1:])
w, h = map(int, subprocess.check_output(['magick', 'identify', '-format', '%w %h', str(src)], text=True).split())
raw = subprocess.check_output(['magick', str(src), '-depth', '8', 'RGBA:-'])
colors = list(dict.fromkeys(raw[i:i + 4] for i in range(0, len(raw), 4)))
if len(colors) > 256:
    raise SystemExit('too many colors')
indices = {c: i for i, c in enumerate(colors)}
scanlines = b''.join(b'\0' + bytes(indices[raw[i:i + 4]] for i in range(y * w * 4, (y + 1) * w * 4, 4)) for y in range(h))
def chunk(kind, data):
    return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
dst.write_bytes(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 3, 0, 0, 0))
                + chunk(b'PLTE', b''.join(c[:3] for c in colors))
                + chunk(b'tRNS', bytes(c[3] for c in colors)) + chunk(b'IDAT', zlib.compress(scanlines, 9)) + chunk(b'IEND', b''))
