"""Preserve native organic-turn before/after frames and verify each byte stream."""
from pathlib import Path
import hashlib
import json
import zipfile
root=Path(__file__).resolve().parents[3]
out=root/'versions/epsilon/art/previews/round-46-charlie-organic-turn'
frames=sorted(Path('/tmp/sinaps-organic-turn-v1').glob('*.png'))
assert len(frames)==192
archive=out/'native-frames-v1.zip'
assert not archive.exists()
rows=[]
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED) as output:
    for frame in frames:
        output.write(frame,frame.name)
        rows.append({'name':frame.name,'sha256':hashlib.sha256(frame.read_bytes()).hexdigest()})
with zipfile.ZipFile(archive) as check:
    assert check.testzip() is None
    for row in rows:
        assert hashlib.sha256(check.read(row['name'])).hexdigest()==row['sha256']
(out/'frame-archive-v1.json').write_text(json.dumps({'passed':True,'frames':rows,'count':192,'archive':archive.name,'sha256':hashlib.sha256(archive.read_bytes()).hexdigest()},indent=2)+'\n')
print('PASS:192 native PNGs archived; every source SHA256 and ZIP CRC verified')
