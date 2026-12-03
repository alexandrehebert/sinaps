"""Preserve every native recording PNG, with hashes and ZIP integrity checks."""
from pathlib import Path
import hashlib
import json
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    output = Path("versions/epsilon/art/previews/round-40-charlie-2d-master")
    report = []
    for revision, directory, expected in [
        ("master-v1", "/tmp/sinaps-charlie2d-master-v1", 96),
        ("final-master-v3", "/tmp/sinaps-charlie2d-final-master-v3", 144),
    ]:
        files = sorted(Path(directory).glob("frame-*.png"))
        assert len(files) == expected, (revision, len(files))
        target = output / f"native-frames-{revision}.zip"
        assert not target.exists(), target
        hashes = {p.name: digest(p.read_bytes()) for p in files}
        with zipfile.ZipFile(target, "x", zipfile.ZIP_DEFLATED) as archive:
            for path in files:
                archive.write(path, path.name)
            archive.writestr("sha256.json", json.dumps(hashes, indent=2) + "\n")
        with zipfile.ZipFile(target) as archive:
            assert archive.testzip() is None
            for name, expected_hash in hashes.items():
                assert digest(archive.read(name)) == expected_hash, name
        report.append({"revision": revision, "frames": len(files), "archive": str(target),
                       "archive_sha256": digest(target.read_bytes()), "crc_verified": True,
                       "every_frame_sha256_matches_native_source": True})
    destination = output / "frame-archives-v3.json"
    assert not destination.exists()
    destination.write_text(json.dumps({"recordings": report}, indent=2) + "\n")
    print("PASS native frame archives: 240 PNGs, CRC and every source SHA256 verified")


if __name__ == "__main__":
    main()
