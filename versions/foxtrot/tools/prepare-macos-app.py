#!/usr/bin/env python3
"""Give Foxtrot launches their own macOS app identity."""

import errno
import hashlib
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory


def prepare_app(engine: Path, debug: bool) -> Path:
    project = Path(__file__).resolve().parents[1]
    icon = project / "game/startup/sinaps.icns"
    name = "sinaps Debug" if debug else "sinaps"
    identifier = "com.axoon.sinaps.foxtrot.local"
    if debug:
        identifier += ".debug"
    # A new engine, icon, or bundle layout gets a new cache entry.
    engine_stat = engine.stat()
    key = hashlib.sha256(Path(__file__).read_bytes() + icon.read_bytes())
    key.update(f"{engine}:{engine_stat.st_size}:{engine_stat.st_mtime_ns}".encode())
    cache = project / ".godot/macos" / key.hexdigest()[:16]
    app = cache / f"{name}.app"
    executable = Path("Contents/MacOS") / engine.name
    if (app / executable).is_file():
        return app / executable

    cache.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=cache) as directory:
        staged = Path(directory) / app.name
        source_app = engine.parents[2] if len(engine.parents) > 2 else None
        if source_app and source_app.suffix == ".app" and engine.parent.parent.name == "Contents":
            subprocess.run(["/bin/cp", "-cR", source_app, staged], check=True)
        else:
            (staged / executable).parent.mkdir(parents=True)
            subprocess.run(["/bin/cp", "-c", engine, staged / executable], check=True)

        contents = staged / "Contents"
        resources = contents / "Resources"
        resources.mkdir(exist_ok=True)
        shutil.copyfile(icon, resources / "sinaps.icns")
        with (contents / "Info.plist").open("wb") as plist:
            plistlib.dump(
                {
                    "CFBundleDisplayName": name,
                    "CFBundleExecutable": engine.name,
                    "CFBundleIconFile": "sinaps.icns",
                    "CFBundleIdentifier": identifier,
                    "CFBundleName": name,
                    "CFBundlePackageType": "APPL",
                    "CFBundleVersion": "1",
                    "NSHighResolutionCapable": True,
                    "NSPrincipalClass": "NSApplication",
                },
                plist,
            )
        subprocess.run(["/usr/bin/codesign", "--force", "--sign", "-", staged], check=True)
        try:
            os.rename(staged, app)
        except OSError as error:
            # A concurrent launcher may already have published the complete bundle.
            if error.errno not in (errno.EEXIST, errno.ENOTEMPTY) or not (app / executable).is_file():
                raise
    return app / executable


if __name__ == "__main__":
    print(prepare_app(Path(sys.argv[1]).resolve(strict=True), sys.argv[2] == "debug"))
