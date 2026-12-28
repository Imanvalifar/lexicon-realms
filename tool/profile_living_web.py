"""Build the real scenery widgets in release mode and exercise them in Chrome.

Run after Flutter dependencies have been restored. No browser extension,
driver, external service, or change to the shipping entry point is required.
"""

from __future__ import annotations

import http.server
import os
from pathlib import Path
import queue
import shutil
import subprocess
import tempfile
import threading
import time

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'build' / 'living_probe'


def main() -> None:
    chrome = os.getenv('CHROME_EXECUTABLE') or shutil.which('google-chrome') or shutil.which('chromium')
    if not chrome:
        raise SystemExit('Install Chrome or set CHROME_EXECUTABLE to run the scenery probe.')
    subprocess.run([
        'flutter.bat' if os.name == 'nt' else 'flutter', 'build', 'web', '--release',
        '--no-pub', '--no-web-resources-cdn', '--target=tool/living_web_probe.dart',
        '--output=build/living_probe',
    ], cwd=ROOT, check=True)
    (OUT / 'index.html').write_text(
        '<!doctype html><html><head><base href="/"></head><body>'
        '<script src="vocab_seed.js"></script><script src="sfx_bundle.js"></script>'
        '<script src="flutter_bootstrap.js" async></script></body></html>', encoding='utf8')
    results = queue.Queue()

    class Probe(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(OUT), **kwargs)

        def log_message(self, fmt, *args):
            if args and str(args[0]).startswith('GET') and str(args[1]) != '200':
                print(fmt % args, flush=True)

        def do_POST(self):
            if self.path != '/probe':
                self.send_error(404)
                return
            size = int(self.headers.get('Content-Length', 0))
            if not 0 < size < 32768:
                self.send_error(400)
                return
            message = self.rfile.read(size).decode()
            self.send_response(204)
            self.end_headers()
            results.put(message)

    with tempfile.TemporaryDirectory() as profile, http.server.ThreadingHTTPServer(
            ('127.0.0.1', 0), Probe) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        proc = subprocess.Popen([
            chrome, '--headless', '--window-size=1024,840', '--no-first-run',
            '--user-data-dir=' + profile, '--use-angle=swiftshader',
            '--enable-unsafe-swiftshader', '--disable-background-timer-throttling',
            'http://127.0.0.1:' + str(server.server_port) + '/',
        ])
        try:
            deadline = time.monotonic() + 300
            while time.monotonic() < deadline and proc.poll() is None:
                try:
                    line = results.get(timeout=1)
                except queue.Empty:
                    continue
                print('SCENERY ' + line, flush=True)
                if line.startswith('FAIL'):
                    raise SystemExit('Chrome scenery probe failed')
                if line.startswith('PASS'):
                    return
            raise SystemExit('Chrome exited or did not finish in five minutes')
        finally:
            proc.terminate()
            try:
                proc.wait(timeout=8)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
            server.shutdown()


if __name__ == '__main__':
    main()
