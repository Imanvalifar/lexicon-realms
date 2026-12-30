"""Builds the Flutter web release and stages it into `web_release/` for publishing.

Steps:
1. Runs `python tool/build_web_seed.py` to refresh the compact web seed.
2. Builds with local CanvasKit for offline installations.
3. Copies `build/web` -> `web_release/` and removes the full native 20 MB seed
   asset copy that web never reads (web uses vocab_seed.js via a script tag).

Run: python tool/build_web_release.py
"""

from __future__ import annotations

import base64
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from urllib.parse import quote

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_WEB = os.path.join(ROOT, 'build', 'web')
RELEASE_DIR = os.path.join(ROOT, 'web_release')


def version_startup_files(site: Path) -> None:
    def digest(name: str) -> str:
        value = hashlib.sha256((site / name).read_bytes()).digest()
        return base64.b64encode(value).decode('ascii')

    names = ('main.dart.js', 'vocab_seed.js', 'sfx_bundle.js', 'drift_worker.js', 'sqlite3.wasm')
    hashes = {name: digest(name) for name in names}
    bootstrap = site / 'flutter_bootstrap.js'
    source = bootstrap.read_text(encoding='utf8')
    marker = '/* release hashes */ {}'
    if source.count(marker) != 1:
        raise SystemExit('Missing startup asset hash marker')
    bootstrap.write_text(source.replace(marker, json.dumps(hashes)), encoding='utf8')

    # Match the preload and real script URL, and invalidate cached bootstrap
    # whenever the main app or any of its lazy resources changes.
    index = site / 'index.html'
    html = index.read_text(encoding='utf8')
    for name in ('main.dart.js', 'flutter_bootstrap.js'):
        path = name + '?v=' + quote(digest(name), safe='')
        if html.count(f'"{name}"') != 1:
            raise SystemExit(f'Expected one reference to {name} in index.html')
        html = html.replace(f'"{name}"', f'"{path}"')
    index.write_text(html, encoding='utf8')


def main() -> None:
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_seed.py')], cwd=ROOT, check=True)
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_audio.py')], cwd=ROOT, check=True)
    flutter = 'flutter.bat' if os.name == 'nt' else 'flutter'
    subprocess.run(
        [flutter, 'build', 'web', '--release', '--no-web-resources-cdn'],
        cwd=ROOT,
        check=True,
    )

    if os.path.isdir(RELEASE_DIR):
        shutil.rmtree(RELEASE_DIR)
    shutil.copytree(BUILD_WEB, RELEASE_DIR)

    full_seed_copy = os.path.join(
        RELEASE_DIR, 'assets', 'assets', 'database', 'vocabulary_seed.sqlite.gz'
    )
    if os.path.isfile(full_seed_copy):
        os.remove(full_seed_copy)

    # Flutter selects Chromium only when the necessary browser APIs exist.
    # Retain both local variants and omit unrelated engines/debug symbols.
    site = Path(RELEASE_DIR)
    runtime = site / 'canvaskit'
    for folder in (runtime, runtime / 'chromium'):
        for name in ('canvaskit.js', 'canvaskit.wasm'):
            if not (folder / name).is_file():
                raise SystemExit(f'Missing local renderer: {folder / name}')
        for entry in folder.iterdir():
            if entry == runtime / 'chromium':
                continue
            if entry.is_dir():
                shutil.rmtree(entry)
            elif entry.name not in ('canvaskit.js', 'canvaskit.wasm'):
                entry.unlink()

    version_startup_files(site)

    total = sum(
        os.path.getsize(os.path.join(dp, f))
        for dp, _, files in os.walk(RELEASE_DIR)
        for f in files
    )
    print(f'Staged {RELEASE_DIR} ({total / 1e6:.1f} MB total)')


if __name__ == '__main__':
    main()
