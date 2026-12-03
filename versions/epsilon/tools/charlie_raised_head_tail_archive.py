"""Retain both native raised-head/tail capture iterations and verify source bytes."""
from pathlib import Path
import hashlib
import json
import sys
import zipfile
root=Path(__file__).resolve().parents[3]
out=root/'versions/epsilon/art/previews/round-45-charlie-raised-head-tail'
reports=[]
versions=('v4',) if '--v4' in sys.argv else ('v1','v2')
for version in versions:
    frames=sorted(Path('/tmp/sinaps-raised-tail-'+version).glob('*.png'))
    assert len(frames)==192
    destination=out/('native-frames-'+version+'.zip')
    assert not destination.exists(), 'Do not overwrite named capture evidence'
    rows=[]
    with zipfile.ZipFile(destination,'w',zipfile.ZIP_DEFLATED) as archive:
        for frame in frames:
            archive.write(frame,frame.name)
            rows.append({'name':frame.name,'sha256':hashlib.sha256(frame.read_bytes()).hexdigest()})
    with zipfile.ZipFile(destination) as archive:
        assert archive.testzip() is None
        for row in rows:
            assert hashlib.sha256(archive.read(row['name'])).hexdigest()==row['sha256']
    reports.append({'version':version,'archive':destination.name,'sha256':hashlib.sha256(destination.read_bytes()).hexdigest(),'frames':rows})
report={'passed':True,'total_frames':192*len(versions),'archives':reports}
(out/('frame-archives-v4.json' if '--v4' in sys.argv else 'frame-archives-v1.json')).write_text(json.dumps(report,indent=2)+'\n')
print(f'PASS:{192*len(versions)} native PNGs archived; every source SHA256 and ZIP CRC verified')
