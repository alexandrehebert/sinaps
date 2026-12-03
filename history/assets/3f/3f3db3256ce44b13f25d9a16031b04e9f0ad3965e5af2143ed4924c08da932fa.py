"""Archive every native/composite PNG frame with byte and CRC verification."""
from pathlib import Path
import hashlib
import json
import struct
import zipfile

root = Path(__file__).resolve().parents[5]
out = root / 'versions/epsilon/art/previews/round-57-charlie-driven-tail'
reports = []
for version, directory in [('before-v1', 'before-v1'), ('after-v1', 'after-v1'), ('comparison-v1', 'comparison-v1'), ('after-v2', 'after-v2'), ('comparison-v2', 'comparison-v2'), ('after-v3', 'after-v3'), ('comparison-v3', 'comparison-v3')]:
    frames = sorted(Path('/tmp/sinaps-driven-tail-' + directory).glob('frame-*.png'))
    assert len(frames) == 240, (version, len(frames))
    destination = out / ('native-frames-' + version + '.zip')
    assert not destination.exists(), 'Never overwrite a named capture archive'
    rows = []
    expected = (768, 384) if version.startswith('comparison-') else (384, 384)
    with zipfile.ZipFile(destination, 'w', zipfile.ZIP_DEFLATED) as archive:
        for frame in frames:
            data = frame.read_bytes()
            assert data[:8] == b'\x89PNG\r\n\x1a\n'
            assert struct.unpack('>II', data[16:24]) == expected
            archive.writestr(frame.name, data)
            rows.append({'name': frame.name, 'sha256': hashlib.sha256(data).hexdigest()})
    with zipfile.ZipFile(destination) as archive:
        assert archive.testzip() is None
        for row in rows:
            assert hashlib.sha256(archive.read(row['name'])).hexdigest() == row['sha256']
    reports.append({'version': version, 'archive': destination.name,
                    'sha256': hashlib.sha256(destination.read_bytes()).hexdigest(),
                    'dimensions': expected, 'frames': rows})
report = {'passed': True, 'total_frames': 1680, 'archives': reports,
          'limits': 'PNG source/archive integrity; lossy H264 checked by encoder separately.'}
filename = out / 'frame-archives-v1.json'
assert not filename.exists()
filename.write_text(json.dumps(report, indent=2) + '\n')
print('PASS: all 1680 native/comparison frames archived; PNG sizes, every SHA256 and ZIP CRC verified')
