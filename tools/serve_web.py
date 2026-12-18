#!/usr/bin/env python3
"""Serve the single-threaded Godot export locally; no extra Python packages."""

import argparse
import functools
import http.server
from pathlib import Path
import sys
import threading
import webbrowser


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--directory", type=Path, default=Path(__file__).resolve().parent)
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--no-browser", action="store_true")
    args = parser.parse_args()
    directory = args.directory.resolve()
    if not (directory / "index.html").is_file() or not (directory / "index.wasm").is_file():
        parser.error("Choose the exported web folder containing index.html and index.wasm.")
    if not 1 <= args.port <= 65535:
        parser.error("The port must be between 1 and 65535.")

    class Handler(http.server.SimpleHTTPRequestHandler):
        extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map,
                          ".wasm": "application/wasm", ".pck": "application/octet-stream"}

        def end_headers(self):
            self.send_header("Cache-Control", "no-store")
            super().end_headers()

    handler = functools.partial(Handler, directory=str(directory))
    try:
        server = http.server.ThreadingHTTPServer(("127.0.0.1", args.port), handler)
    except OSError as error:
        print(f"Could not start Third Shift: {error}. Try --port 8001.", file=sys.stderr)
        return 1
    url = f"http://127.0.0.1:{args.port}/"
    print(f"Third Shift: {url}\nKeep this terminal open while playing. Ctrl+C stops it.", flush=True)
    if not args.no_browser:
        opener = threading.Timer(0.3, webbrowser.open, args=(url,))
        opener.daemon = True
        opener.start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nThird Shift stopped.")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
