"""Resize only a raw BGRA preview in a packed face; retain the game bytes and offsets."""
import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

path = Path(sys.argv[1])
width, height = map(int, sys.argv[2:4])
if width <= 0 or height <= 0 or width > 65535 or height > 65535:
    raise SystemExit('invalid preview dimensions')
data = path.read_bytes()
if len(data) < 44 or data[:4] != bytes.fromhex('5aa53412'):
    raise SystemExit('not a valid face')
offset = struct.unpack_from('<I', data, 32)[0]
if offset > len(data) - 12:
    raise SystemExit('invalid preview offset')
sign, w, h, size = struct.unpack_from('<IHHI', data, offset)
if not (sign == 0 and w and h and size == w * h * 4 and len(data) == offset + 12 + size):
    raise SystemExit('expected a raw BGRA preview at the end of the face')
raw = subprocess.run(['magick', '-size', f'{w}x{h}', '-depth', '8', 'BGRA:-',
                      '-filter', 'Lanczos', '-resize', f'{width}x{height}!', '-depth', '8', 'BGRA:-'],
                     input=data[offset + 12:], stdout=subprocess.PIPE, check=True).stdout
if len(raw) != width * height * 4:
    raise SystemExit('unexpected resized preview length')
result = data[:offset] + struct.pack('<IHHI', 0, width, height, len(raw)) + raw
name = None
try:
    with tempfile.NamedTemporaryFile(dir=path.parent, prefix=path.name + '.', delete=False) as out:
        name = out.name
        out.write(result)
    os.chmod(name, path.stat().st_mode & 0o777)
    os.replace(name, path)
finally:
    if name and os.path.exists(name):
        os.unlink(name)
print(f'preview: {width}x{height}, {len(raw)} bytes')
