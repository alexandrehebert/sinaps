#!/usr/bin/env python3
"""Rebuild Foxtrot's web export on save and reload local browser tabs."""

import argparse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil
import subprocess
import tempfile
from threading import Thread
import time
from urllib.parse import urlsplit
from uuid import uuid4


TOOLS = Path(__file__).resolve().parent
PROJECT = TOOLS.parent
PLAY_URL = "/sinaps/foxtrot/"
BUILD_URL = "/__foxtrot_builds/"
REVISION_URL = "/__foxtrot_revision"
POLL_SECONDS = 0.4

RELOAD_SCRIPT = """
<script>
(() => {
    const loadedRevision = "__REVISION__";
    async function checkForUpdate() {
        try {
            const response = await fetch("/__foxtrot_revision", { cache: "no-store" });
            if (response.ok && (await response.text()).trim() !== loadedRevision) {
                location.replace("/sinaps/foxtrot/");
                return;
            }
        } catch {
            // Keep playing if the local server is briefly offline.
        }
        setTimeout(checkForUpdate, 1000);
    }
    setTimeout(checkForUpdate, 1000);
})();
</script>
"""


def source_snapshot():
    paths = [
        PROJECT / "project.godot",
        PROJECT / "export_presets.cfg",
        TOOLS / "build-pages.sh",
        TOOLS / "Launch-foxtrot.command",
        *PROJECT.joinpath("game").rglob("*"),
        *PROJECT.joinpath("localization").glob("*.po"),
        *TOOLS.joinpath("pages").rglob("*"),
    ]
    snapshot = {}
    for path in paths:
        try:
            if path.is_file() and not path.name.startswith("."):
                stat = path.stat()
                snapshot[path] = (stat.st_mtime_ns, stat.st_size)
        except FileNotFoundError:
            # Editors may replace a file while the filesystem is being scanned.
            continue
    return snapshot


class PreviewServer(ThreadingHTTPServer):
    def __init__(self, port, builds):
        self.builds = builds.resolve()
        self.revision = None
        super().__init__(("127.0.0.1", port), PreviewHandler)


class PreviewHandler(SimpleHTTPRequestHandler):
    def __init__(self, request, client_address, server):
        super().__init__(request, client_address, server, directory=str(server.builds.parent))

    def handle(self):
        try:
            super().handle()
        except (BrokenPipeError, ConnectionResetError):
            # Refreshing a tab can cancel an asset download.
            pass

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        self.serve_preview()

    def do_HEAD(self):
        self.serve_preview()

    def serve_preview(self):
        path = urlsplit(self.path).path
        revision = self.server.revision
        if path == REVISION_URL:
            return self.send_text(200 if revision else 503, revision or "")
        if path in ("/", "/sinaps", "/sinaps/", PLAY_URL.rstrip("/"), PLAY_URL):
            if revision is None:
                return self.send_text(503, "Waiting for the first Foxtrot export.", refresh=True)
            self.send_response(302)
            self.send_header("Location", f"{BUILD_URL}{revision}/foxtrot/")
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        if path.startswith(BUILD_URL):
            return self.send_build_file()
        self.send_error(404)

    def send_build_file(self):
        path = Path(self.translate_path(self.path))
        if not path.resolve().is_relative_to(self.server.builds):
            self.send_error(404)
            return
        if path.is_dir():
            path /= "index.html"
        if not path.is_file():
            self.send_error(404)
            return
        if self.command == "HEAD":
            super().do_HEAD()
        else:
            super().do_GET()

    def send_text(self, status, message, refresh=False):
        body = message.encode()
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        if refresh:
            self.send_header("Refresh", "1")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def log_message(self, *_args):
        # The browser polls once a second. Keep the terminal focused on builds.
        pass


def publish(server, work_dir):
    print("Building Foxtrot Web…", flush=True)
    with tempfile.TemporaryDirectory(dir=work_dir) as staging:
        build = Path(staging) / "site"
        result = subprocess.run(
            [str(TOOLS / "build-pages.sh"), str(build), "--desktop-only"],
            cwd=PROJECT,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        if result.returncode or "SCRIPT ERROR:" in result.stdout:
            print(result.stdout, end="", flush=True)
            print("Export failed. Save a change to retry.", flush=True)
            return

        revision = uuid4().hex
        index = build / "foxtrot" / "index.html"
        html = index.read_text(encoding="utf-8")
        reload_script = RELOAD_SCRIPT.replace("__REVISION__", revision)
        index.write_text(html.replace("</body>", reload_script + "</body>", 1), encoding="utf-8")
        build.rename(server.builds / revision)
        previous = server.revision
        server.revision = revision
        for old in server.builds.iterdir():
            if old.name not in (revision, previous):
                shutil.rmtree(old)
    print("Foxtrot Web ready. Open tabs will refresh.", flush=True)


def watch(server, work_dir):
    observed = source_snapshot()
    last_built = observed
    publish(server, work_dir)
    while True:
        time.sleep(POLL_SECONDS)
        current = source_snapshot()
        if current == observed and current != last_built:
            last_built = current
            publish(server, work_dir)
        observed = current


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8001)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="foxtrot-web-") as work_dir:
        builds = Path(work_dir) / BUILD_URL.strip("/")
        builds.mkdir()
        with PreviewServer(args.port, builds) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            print(f"Foxtrot Web preview at http://127.0.0.1:{server.server_port}{PLAY_URL}", flush=True)
            try:
                watch(server, work_dir)
            except KeyboardInterrupt:
                print("\nStopped Foxtrot Web preview.", flush=True)
            finally:
                server.shutdown()


if __name__ == "__main__":
    main()
