from pathlib import Path
import hashlib,json,zipfile
root=Path(__file__).resolve().parent
reports=[]
for revision in ['artwork-v3-final','artwork-v3-final2','artwork-v3-final4']:
    source=Path('/tmp')/('sinaps-charlie3d-'+revision)
    frames=sorted(source.glob('frame-*.png'))
    assert len(frames)==720
    output=root/('native-frames-'+revision+'.zip')
    if not output.exists():
        with zipfile.ZipFile(output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
            for frame in frames:
                archive.write(frame,frame.name)
    with zipfile.ZipFile(output) as archive:
        assert len(archive.namelist())==720 and archive.testzip() is None
        assert all(hashlib.sha256(archive.read(p.name)).digest()==hashlib.sha256(p.read_bytes()).digest() for p in frames)
    reports.append({'revision':revision,'frames':len(frames),'archive':output.name,'sha256':hashlib.sha256(output.read_bytes()).hexdigest(),'all_frame_hashes_verified':True})
output=root/'native-frame-archives-artwork-v3-final4.json'
assert not output.exists()
output.write_text(json.dumps(reports,indent=2)+'\n')
print('PASS 2160 native frames archived and byte-verified across three retained recordings')
