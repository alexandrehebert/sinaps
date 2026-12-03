"""Retain every native and comparison frame with dimensions, SHA256 and CRC."""
from pathlib import Path
import hashlib
import json
import struct
import zipfile

out = Path(__file__).resolve().parent
root = Path('/tmp/sinaps-bandana-directional-v1')
reports = []
for kind, expected in [('native', (192, 128)), ('comparison', (1152, 384))]:
    frames = sorted((root / kind).glob('frame-*.png'))
    assert len(frames) == 144, (kind, len(frames))
    target = out / f'{kind}-frames-v1.zip'
    assert not target.exists(), 'Never overwrite a named capture archive'
    rows = []
    with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as archive:
        for frame in frames:
            data = frame.read_bytes()
            assert data[:8] == b'\x89PNG\r\n\x1a\n'
            assert struct.unpack('>II', data[16:24]) == expected
            archive.writestr(frame.name, data)
            rows.append({'name': frame.name, 'sha256': hashlib.sha256(data).hexdigest()})
    with zipfile.ZipFile(target) as archive:
        assert archive.testzip() is None
        for row in rows:
            assert hashlib.sha256(archive.read(row['name'])).hexdigest() == row['sha256']
    reports.append({'kind': kind, 'size': expected, 'archive': target.name,
                    'sha256': hashlib.sha256(target.read_bytes()).hexdigest(), 'frames': rows})
report_path = out / 'frame-archives-v1.json'
assert not report_path.exists()
report_path.write_text(json.dumps({'passed': True, 'total_frames': 288, 'archives': reports,
    'limit': 'Source PNG integrity; codec readback is checked separately.'}, indent=2) + '\n')
print('PASS 288 native/comparison frames; dimensions, every SHA256 and ZIP CRC verified')
