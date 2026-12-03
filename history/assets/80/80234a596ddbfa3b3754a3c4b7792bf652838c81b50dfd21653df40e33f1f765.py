"""Retain authoritative movie PNGs with CRC and source SHA-256 verification."""
from pathlib import Path
import hashlib
import json
import zipfile

root = Path(__file__).resolve().parents[3]
source = Path('/tmp/sinaps-head-led-v1')
destination = root / 'versions/epsilon/art/previews/round-43-charlie-head-led'
frames = sorted(source.glob('*.png'))
assert len(frames) == 288, len(frames)
archive = destination / 'head-led-turns-v1-native-frames.zip'
assert not archive.exists(), 'Never overwrite a named capture archive'
rows = []
with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as output:
    for path in frames:
        output.write(path, path.name)
        rows.append({'name': path.name, 'bytes': path.stat().st_size,
                     'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
with zipfile.ZipFile(archive) as check:
    assert check.testzip() is None
    for row in rows:
        assert hashlib.sha256(check.read(row['name'])).hexdigest() == row['sha256']
report = {'passed': True, 'frame_count': len(frames),
          'archive': str(archive.relative_to(root)),
          'archive_sha256': hashlib.sha256(archive.read_bytes()).hexdigest(), 'frames': rows}
(destination / 'frame-archive-v1.json').write_text(json.dumps(report, indent=2)+'\n')
print(f'PASS: {len(frames)} native PNGs archived, CRC and every source SHA-256 verified')
