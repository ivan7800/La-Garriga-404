"""Serving isolated build snapshots for the comparative HTTP-cache test only."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import functools
from pathlib import PurePosixPath
import sys
from urllib.parse import urlsplit


class SnapshotHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        suffix = PurePosixPath(urlsplit(self.path).path).suffix
        # The URL is version-specific in this harness. This is a deliberately
        # controlled warm HTTP-cache experiment, not GitHub Pages headers.
        if suffix in {".wasm", ".pck", ".js", ".png"}:
            self.send_header("Cache-Control", "public, max-age=3600")
        else:
            self.send_header("Cache-Control", "no-store")
        super().end_headers()


handler = functools.partial(SnapshotHandler, directory=sys.argv[1])
ThreadingHTTPServer(("127.0.0.1", 8775), handler).serve_forever()
