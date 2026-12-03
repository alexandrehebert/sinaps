"""Check concept PNG integrity and preserve the task's original runtime baseline."""
import hashlib
import json
from pathlib import Path
import struct
import zlib

ROOT = Path(__file__).resolve().parents[5]
PREVIEW = Path(__file__).resolve().parent
SOURCE = ROOT / "versions/epsilon/art/source/round-61-bandana-study"
BASE = ROOT / ".factory/work/charlie-bandana-assembled-study-v5.json"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def png_check(path):
    data = path.read_bytes()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", path
    offset, dimensions, ended = 8, None, False
    while offset < len(data):
        length = struct.unpack_from(">I", data, offset)[0]
        kind = data[offset + 4:offset + 8]
        payload = data[offset + 8:offset + 8 + length]
        crc = struct.unpack_from(">I", data, offset + 8 + length)[0]
        assert zlib.crc32(kind + payload) & 0xffffffff == crc, path
        if kind == b"IHDR":
            dimensions = list(struct.unpack_from(">II", payload))
        offset += 12 + length
        if kind == b"IEND":
            ended = True
            break
    assert ended and offset == len(data) and all(dimensions), path
    return {"path": str(path.relative_to(ROOT)), "dimensions": dimensions, "sha256": digest(path)}


baseline = json.loads(BASE.read_text())["files"]
prefixes = ("versions/epsilon/presentation/", "versions/epsilon/art/exports/", "versions/epsilon/tests/", "versions/epsilon/domain/", "versions/epsilon/application/")
protected = {p: h for p, h in baseline.items() if p.startswith(prefixes) or p in ("versions/epsilon/project.godot", "versions/epsilon/export_presets.cfg")}
changed = [p for p, h in protected.items() if not (ROOT / p).is_file() or digest(ROOT / p) != h]
assert not changed, changed
manifest = json.loads((SOURCE / "generation-manifest-v1.json").read_text())
assert all(digest(SOURCE / p) == h for p, h in manifest["sha256"].items())
images = [png_check(p) for folder in (SOURCE, PREVIEW) for p in sorted(folder.glob("*.png"))]
thumbnail = json.loads((PREVIEW / "thumbnail-checks-v2.json").read_text())
assert thumbnail["status"] == "pass"
report = {"status": "pass", "pngs": images, "source_manifest_hashes_match": True, "protected_runtime_file_count": len(protected), "changed_runtime_files": changed, "thumbnail_readback": thumbnail, "limits": "Static concept integrity/readability only. No registered native scene, motion, other directions, Web/phone test or artistic acceptance."}
(PREVIEW / "study-checks-v1.json").write_text(json.dumps(report, indent=2) + "\n")
print(f"PASS: {len(images)} PNG CRC/dimension/hash checks, source manifest, thumbnail readback, {len(protected)} unchanged runtime file states")
