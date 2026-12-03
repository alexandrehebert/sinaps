"""Retain every native movie frame with SHA256 and ZIP CRC verification."""
from pathlib import Path
import hashlib
import json
import struct
import zipfile

out = Path(__file__).resolve().parent
frames = sorted(Path('/tmp/sinaps-charlie-bandana-v2-final-v1').glob('frame-*.png'))
assert len(frames) == 144
target = out / 'native-frames-v1.zip'
report_path = out / 'frame-archive-v1.json'
assert not target.exists() and not report_path.exists()
rows = []
with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as archive:
    for frame in frames:
        data = frame.read_bytes()
        assert data[:8] == b'\x89PNG\r\n\x1a\n'
        assert struct.unpack('>II', data[16:24]) == (744, 764)
        archive.writestr(frame.name, data)
        rows.append({'name': frame.name, 'sha256': hashlib.sha256(data).hexdigest()})
with zipfile.ZipFile(target) as archive:
    assert archive.testzip() is None
    for row in rows:
        assert hashlib.sha256(archive.read(row['name'])).hexdigest() == row['sha256']
report = {'passed': True, 'archive': target.name, 'frames': rows,
          'sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
          'dimensions': [744, 764], 'limit': 'Source PNG integrity; codec checked separately.'}
report_path.write_text(json.dumps(report, indent=2) + '\n')
print('PASS 144 native PNGs archived, dimensions/SHA256/ZIP CRC verified')
