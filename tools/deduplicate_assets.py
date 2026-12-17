"""Share byte-identical packaged images, keeping logical names independently replaceable."""
import hashlib
import sys
from pathlib import Path

folder, output = map(Path, sys.argv[1:3])
extension = sys.argv[3] if len(sys.argv) > 3 else '.bin'
seen = {}
aliases = {}
for image in sorted(folder.glob('*' + extension)):
    data = image.read_bytes()
    digest = hashlib.sha256(data).digest()
    previous = seen.get(digest)
    if previous is not None and previous.read_bytes() == data:
        aliases[image.stem] = previous.stem
        image.unlink()
    else:
        seen[digest] = image
output.write_text('return {\n' + ''.join(
    "  ['%s'] = '%s',\n" % (name, target) for name, target in aliases.items()
) + '}\n', encoding='utf-8')
print('shared %d duplicate images' % len(aliases))
