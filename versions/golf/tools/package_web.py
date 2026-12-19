"""Publish a self-contained static Web directory with cache-safe asset URLs."""
import base64
import hashlib
import json
from pathlib import Path
import re
import shutil
import tempfile

from catalogs import loader_messages


def digest(*parts):
    h = hashlib.sha256()
    for data in parts:
        h.update(data)
    return h.hexdigest()[:20]


def package(source, destination):
    html = (source / "index.html").read_text()
    labels = json.dumps(loader_messages(), ensure_ascii=False).replace("<", r"\u003c")
    html = html.replace("const catalogs = {};", f"const catalogs = {labels};")
    # Embed the same letter outlines as Home without another network request.
    wordmark = Path(__file__).resolve().parents[1] / "ui/brand/wordmark.svg"
    image = base64.b64encode(wordmark.read_bytes().replace(b"#ffffff", b"#fff3dd")).decode("ascii")
    html = html.replace("/* wordmark */", f"color: transparent; background: url(data:image/svg+xml;base64,{image}) center/100% auto no-repeat;")
    match = re.search(r"const config = (\{.*\});", html)
    if not match or "const release = '';" not in html:
        raise ValueError("Unexpected Godot shell. Check the Web export preset.")
    config = json.loads(match[1])
    # Godot derives its WASM and worklet URLs from the executable basename.
    runtime = ["index.js", "index.wasm", "index.audio.worklet.js", "index.audio.position.worklet.js"]
    engine = "index." + digest(*((source / name).read_bytes() for name in runtime))
    names = {name: engine + name[len("index"):] for name in runtime}
    for name in ("index.pck", "index.icon.png", "index.apple-touch-icon.png"):
        names[name] = "index." + digest((source / name).read_bytes()) + name[len("index"):]
    # The editor splash stays available for native launches and raw exports.
    mascot = Path(__file__).resolve().parents[1] / "art/brand/mascot.jpg"
    names["index.png"] = "index." + digest(mascot.read_bytes()) + ".jpg"
    config["executable"] = engine
    config["mainPack"] = names["index.pck"]
    config["fileSizes"] = {names[name]: size for name, size in config["fileSizes"].items()}
    html = html.replace(match[1], json.dumps(config, separators=(",", ":")))
    for original, versioned in names.items():
        html = html.replace(original, versioned)
    release = digest(html.encode())
    html = html.replace("const release = '';", f"const release = '{release}';")
    destination.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as tmp:
        stage = Path(tmp)
        for original, versioned in names.items():
            if not (destination / versioned).exists():
                shutil.copyfile(mascot if original == "index.png" else source / original, stage / versioned)
                (stage / versioned).replace(destination / versioned)
        # Make the release visible only after its assets and entry page are ready.
        for name, content in (("index.html", html), ("index.release.json", json.dumps({"release":release}))):
            (stage / name).write_text(content)
            (stage / name).replace(destination / name)
    print(f"SINAPS Web {release}")


if __name__ == "__main__":
    build = Path(__file__).resolve().parents[1] / "build"
    package(build / "export", build / "web")
