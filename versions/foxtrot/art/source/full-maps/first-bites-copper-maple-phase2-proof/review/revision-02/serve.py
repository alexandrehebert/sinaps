"""Serve a staged Web export on an available loopback port."""
from functools import partial
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
import sys

class Handler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cross-Origin-Opener-Policy','same-origin')
        self.send_header('Cross-Origin-Embedder-Policy','require-corp')
        self.send_header('Cache-Control','no-store')
        super().end_headers()

server=ThreadingHTTPServer(('127.0.0.1',0),partial(Handler,directory=str(Path(sys.argv[1]).resolve())))
print(f'http://127.0.0.1:{server.server_port}/',flush=True)
server.serve_forever()
