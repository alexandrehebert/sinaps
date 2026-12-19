"""Publish a self-contained static Web directory with cache-safe asset URLs."""
import base64
import hashlib
import json
from pathlib import Path
import re
import shutil
import tempfile

from catalogs import loader_messages

SHELL = Path(__file__).resolve().parent / "web-shell"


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
    manifest = (SHELL / "manifest.webmanifest").read_text()
    metadata = json.loads(manifest)
    for screenshot in metadata["screenshots"]:
        name = screenshot["src"]
        shutil.copyfile(SHELL / name, source / name)
    for item in metadata["icons"] + metadata["screenshots"]:
        name = item["src"]
        names[name] = "index." + digest((source / name).read_bytes()) + name[len("index"):]
        manifest = manifest.replace(name, names[name])
    manifest_name = "index." + digest(manifest.encode()) + ".webmanifest"
    html = html.replace("<!-- packaged manifest -->", f'''<link rel="manifest" href="{manifest_name}">
  <meta name="mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
  <meta name="apple-mobile-web-app-title" content="SINAPS">''')
    html = html.replace("/* install controls */", (SHELL / "install.js").read_text())
    html = html.replace("/* register offline worker */", """if ('serviceWorker' in navigator && !window.sinapsPreview) {
        navigator.serviceWorker.register('index.sw.js', {updateViaCache: 'none'})
          .catch(error => console.warn('Offline play unavailable', error));
      }""")
    # The editor splash stays available for native launches and raw exports.
    mascot = Path(__file__).resolve().parents[1] / "art/brand/mascot.jpg"
    names["index.png"] = "index." + digest(mascot.read_bytes()) + ".jpg"
    config["executable"] = engine
    config["mainPack"] = names["index.pck"]
    config["fileSizes"] = {names[name]: size for name, size in config["fileSizes"].items()}
    html = html.replace(match[1], json.dumps(config, separators=(",", ":")))
    for original, versioned in names.items():
        html = html.replace(original, versioned)
    worker = (SHELL / "worker.js").read_text()
    release = digest(html.encode(), worker.encode())
    html = html.replace("const release = '';", f"const release = '{release}';")
    destination.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as tmp:
        stage = Path(tmp)
        for original, versioned in names.items():
            if not (destination / versioned).exists():
                shutil.copyfile(mascot if original == "index.png" else source / original, stage / versioned)
                (stage / versioned).replace(destination / versioned)
        files = {manifest_name: manifest, "index.html": html,
                 "index.release.json": json.dumps({"release": release})}
        for name, content in files.items():
            (stage / name).write_text(content)
        # The worker only installs when every response matches this build.
        integrity = {}
        for name in [*names.values(), *files]:
            data = ((stage if name in files else destination) / name).read_bytes()
            checksum = base64.b64encode(hashlib.sha256(data).digest()).decode("ascii")
            integrity[name] = "sha256-" + checksum
        worker = worker.replace("RELEASE_ID", json.dumps(release)).replace("ASSET_INTEGRITY", json.dumps(integrity))
        (stage / "index.sw.js").write_text(worker)
        for name in [*files, "index.sw.js"]:
            (stage / name).replace(destination / name)
    print(f"SINAPS Web {release}")


if __name__ == "__main__":
    build = Path(__file__).resolve().parents[1] / "build"
    package(build / "export", build / "web")
