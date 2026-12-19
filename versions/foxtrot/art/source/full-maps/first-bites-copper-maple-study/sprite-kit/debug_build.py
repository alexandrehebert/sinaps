"""Resolve the assembled First Bites debug project used by the restart supervisor."""
import contextlib
import fcntl
import hashlib
import sys

from first_bites import HERE, PROJECT, build


def resolve():
    cache = PROJECT / ".godot/copper-maple"
    cache.mkdir(parents=True, exist_ok=True)
    with (cache / "build.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        digest = hashlib.sha256()
        inputs = [PROJECT / name for name in ("game", "debug", "localization", "tools/pages",
                  "tools/Launch-foxtrot.command", "tools/prepare-macos-app.py", "project.godot",
                  "export_presets.cfg", "tests/check_first_bites_routes.gd", "tests/check_maple_composition.gd")]
        inputs += [HERE.parent / "concept.png", HERE]
        for root in inputs:
            for file in sorted(root.rglob("*")) if root.is_dir() else [root]:
                if not file.is_file() or "__pycache__" in file.parts:
                    continue
                if file.is_relative_to(HERE) and file.suffix not in {".gd", ".gdshader", ".py", ".png", ".json"}:
                    continue
                if file.parent == HERE and file.suffix == ".png":
                    continue  # Review captures are outputs, never build inputs.
                digest.update(str(file.relative_to(PROJECT)).encode())
                digest.update(file.read_bytes())
        target = cache / digest.hexdigest()[:16]
        if not target.exists():
            with contextlib.redirect_stdout(sys.stderr):
                build(target)
        return target


if __name__ == "__main__":
    print(resolve())
