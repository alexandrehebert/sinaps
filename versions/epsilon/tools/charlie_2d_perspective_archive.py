"""Freeze the two final native PNG recordings and verify every archived frame."""
import hashlib
import json
from pathlib import Path
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    folder = Path("versions/epsilon/art/previews/round-42-charlie-2d-perspective")
    records = []
    for label, directory, count in [
        ("turns-final-v6", "/tmp/sinaps-charlie2d-perspective-final-v6", 480),
        ("case-overview-final-v6", "/tmp/sinaps-charlie2d-perspective-final-v6-overview", 672),
    ]:
        frames = sorted(Path(directory).glob("frame-*.png"))
        assert len(frames) == count, (label, len(frames))
        destination = folder / (label + "-native-frames.zip")
        assert not destination.exists()
        hashes = {p.name: digest(p.read_bytes()) for p in frames}
        with zipfile.ZipFile(destination, "x", zipfile.ZIP_DEFLATED) as archive:
            for frame in frames:
                archive.write(frame, frame.name)
            archive.writestr("sha256.json", json.dumps(hashes, indent=2) + "\n")
        with zipfile.ZipFile(destination) as archive:
            assert archive.testzip() is None
            for name, sha in hashes.items():
                assert digest(archive.read(name)) == sha, name
        records.append({"label": label, "frames": count, "archive": str(destination),
                        "archive_sha256": digest(destination.read_bytes()),
                        "zip_crc_passed": True, "all_native_frame_hashes_match": True})
    report = folder / "frame-archives-final-v6.json"
    assert not report.exists()
    report.write_text(json.dumps({"recordings": records}, indent=2) + "\n")
    print("PASS 1152 native PNG frames: both archive CRCs and every source SHA256 match")


if __name__ == "__main__":
    main()
