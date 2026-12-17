"""Make two smaller raw-preview variants of the already built PNG watchface.

Only ID, title and preview block are changed; image resources and Lua remain identical.
These sizes are experiments, not established Band 10 compatibility.
"""
import struct
import subprocess
from pathlib import Path

src = Path('dist/TimeCraft_PNG_Test_0.6.24.face')
data = src.read_bytes()
assert data[:4] == bytes.fromhex('5aa53412')
offset = struct.unpack_from('<I', data, 32)[0]
sign, width, height, size = struct.unpack_from('<IHHI', data, offset)
assert (sign, width, height, size) == (0, 212, 520, 212 * 520 * 4)
assert len(data) == offset + 12 + size
raw = data[offset + 12:]
for label, w, h, face_id in [('D', 106, 260, '726310996'), ('E', 53, 130, '726310997')]:
    scaled = subprocess.run(['magick', '-size', '212x520', '-depth', '8', 'BGRA:-',
                             '-filter', 'Lanczos', '-resize', f'{w}x{h}!', '-depth', '8', 'BGRA:-'],
                            input=raw, stdout=subprocess.PIPE, check=True).stdout
    assert len(scaled) == w * h * 4
    header = bytearray(data[:offset])
    header[0x28:0x32] = face_id.encode('ascii').ljust(10, b'\0')
    title = f'TC PREVIEW {label}'.encode('ascii')
    header[0x68:0x78] = title.ljust(16, b'\0')
    out = Path(f'dist/TimeCraft_Preview_{label}.face')
    out.write_bytes(header + struct.pack('<IHHI', 0, w, h, len(scaled)) + scaled)
    print(f'{out}: {out.stat().st_size} bytes, preview {w}x{h}')
