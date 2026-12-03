"""Archive each native material iteration without overwriting named evidence."""
import hashlib
import json
import sys
from pathlib import Path
import zipfile
root=Path(__file__).resolve().parents[3]
out=root/'versions/epsilon/art/previews/round-44-charlie-pixel-cohesion'
reports=[]
versions=('v4',) if '--v4' in sys.argv else ('v1','v2','v3')
for version in versions:
    frames=sorted(Path('/tmp/sinaps-pixel-cohesion-'+version).glob('*.png'))
    assert len(frames)==144
    dest=out/('native-frames-'+version+'.zip')
    assert not dest.exists()
    rows=[]
    with zipfile.ZipFile(dest,'w',zipfile.ZIP_DEFLATED) as archive:
        for frame in frames:
            archive.write(frame,frame.name)
            rows.append({'name':frame.name,'sha256':hashlib.sha256(frame.read_bytes()).hexdigest()})
    with zipfile.ZipFile(dest) as archive:
        assert archive.testzip() is None
        for row in rows:
            assert hashlib.sha256(archive.read(row['name'])).hexdigest()==row['sha256']
    reports.append({'version':version,'frames':rows,'archive':dest.name,'sha256':hashlib.sha256(dest.read_bytes()).hexdigest()})
(out/('frame-archives-v4.json' if '--v4' in sys.argv else 'frame-archives-v1.json')).write_text(json.dumps({'passed':True,'total_frames':144*len(versions),'archives':reports},indent=2)+'\n')
print(f'PASS:{144*len(versions)} native PNG frames archived; every source SHA256 and ZIP CRC verified')
