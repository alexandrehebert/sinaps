"""Rebuild Golf locally and reload tabs only after a new release is ready."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from io import BytesIO
from pathlib import Path
import subprocess
import threading
import time

ROOT = Path(__file__).resolve().parents[1]
WEB = ROOT / "build/web"

# Only inject into local responses. The packaged site stays static.
RELOAD = b"""<script>
window.sinapsPreview = true;
async function checkPreview() {
  try {
    const response = await fetch('index.release.json', {cache: 'no-store'});
    if (response.ok && (await response.json()).release !== release) {
      location.reload();
      return;
    }
  } catch (_) { /* The preview server may be restarting. */ }
  setTimeout(checkPreview, 1000);
}
setTimeout(checkPreview, 1000);
</script>"""


class Preview(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB), **kwargs)

    def send_head(self):
        path = Path(self.translate_path(self.path))
        if path in (WEB, WEB / "index.html"):
            html = (WEB / "index.html").read_bytes().replace(b"</body>", RELOAD + b"</body>")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            return BytesIO(html)
        return super().send_head()

    def log_request(self, code="-", size="-"):
        if self.path != "/index.release.json" or code != 200:
            super().log_request(code, size)


def snapshot():
    files = {}
    for folder in ROOT.iterdir():
        if folder.name.startswith(".") or folder.name in {"build", "docs", "tests"}:
            continue
        for path in folder.rglob("*") if folder.is_dir() else [folder]:
            if "__pycache__" in path.parts or path.suffix in {".md", ".uid", ".pyc"}:
                continue
            try:
                if path.is_file():
                    files[path] = path.stat().st_mtime_ns
            except FileNotFoundError:
                pass  # An editor replaced the file during the scan.
    return files


def build():
    print("Building Golf…", flush=True)
    return subprocess.run([ROOT / "tools/web"], cwd=ROOT).returncode == 0


def main():
    with ThreadingHTTPServer(("127.0.0.1", 8147), Preview) as server:
        previous = snapshot()
        if not build() and not (WEB / "index.html").exists():
            raise SystemExit(1)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        print("Watching Golf at http://127.0.0.1:8147/", flush=True)
        pending = False
        while True:
            time.sleep(.5)
            current = snapshot()
            if current != previous:
                previous = current
                pending = True
            elif pending:
                # Serialize exports. Edits during a build trigger another pass.
                pending = False
                if not build():
                    print("Build failed. Keeping the previous preview.", flush=True)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
