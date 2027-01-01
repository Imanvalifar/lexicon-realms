"""Builds the Flutter web release and stages it into `web_release/` for publishing.

Steps:
1. Runs `python tool/build_web_seed.py` to refresh the compact web seed.
2. Builds with local CanvasKit for offline installations.
3. Copies `build/web` -> `web_release/` and removes the full native 20 MB seed
   asset copy that web never reads (web uses vocab_seed.js via a script tag).

Run: python tool/build_web_release.py
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from urllib.parse import quote

if __package__:
    from .startup_recovery import stage_recovery
    from .web_starter import stage_starter
else:
    from startup_recovery import stage_recovery
    from web_starter import stage_starter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_WEB = os.path.join(ROOT, 'build', 'web')
RELEASE_DIR = os.path.join(ROOT, 'web_release')


def guest_bootstrap(*, loopback_port=None, preview_only=False) -> str:
    # The CLI never takes an origin, port or test controls from its caller.
    origin = 'https://dev.lexiconrealms.ir'
    if loopback_port is not None:
        if type(loopback_port) is not int or not 1024 <= loopback_port <= 65535:
            raise ValueError('Invalid loopback test port')
        origin = f'http://127.0.0.1:{loopback_port}'
    elif preview_only:
        raise ValueError('Preview requires a disposable loopback origin')
    policy = dict(origin=origin, play=not preview_only, diagnostics=loopback_port is not None)
    source = Path(__file__).with_name('guest_starter.js').read_text(encoding='utf8')
    marker = '/* guest policy */ {}'
    if source.count(marker) != 1:
        raise SystemExit('Missing guest policy marker')
    return source.replace(marker, json.dumps(policy))


def version_startup_files(site: Path, *, startup_recovery=False, guest_script='') -> None:
    if startup_recovery:
        stage_recovery(site)

    def digest(name: str) -> str:
        value = hashlib.sha256((site / name).read_bytes()).digest()
        return base64.b64encode(value).decode('ascii')

    names = ('main.dart.js', 'vocab_seed.js', 'sfx_bundle.js', 'drift_worker.js',
             'sqlite3.wasm', 'seed_writer.mjs', 'seed_parts.mjs')
    hashes = {name: digest(name) for name in names}
    bootstrap = site / 'flutter_bootstrap.js'
    source = bootstrap.read_text(encoding='utf8')
    marker = '/* release hashes */ {}'
    if source.count(marker) != 1:
        raise SystemExit('Missing startup asset hash marker')
    starter_marker = '/* starter manifest */ null'
    if source.count(starter_marker) != 1:
        raise SystemExit('Missing starter manifest marker')
    guest_marker = '/* guest capability */'
    if source.count(guest_marker) != 1:
        raise SystemExit('Missing guest capability marker')
    source = source.replace(guest_marker, guest_script)
    manifest = stage_starter(site, hashes['vocab_seed.js'])
    source = source.replace(marker, json.dumps(hashes))
    bootstrap.write_text(source.replace(starter_marker, json.dumps(manifest)), encoding='utf8')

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
    parser = argparse.ArgumentParser()
    parser.add_argument('--startup-recovery', action='store_true',
                        help='Stage the opt-in startup delivery worker for private QA')
    parser.add_argument('--dev-guest-starter', action='store_true',
                        help='Allow new guest starters only at the exact HTTPS Dev origin')
    args = parser.parse_args()
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_seed.py')], cwd=ROOT, check=True)
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_audio.py')], cwd=ROOT, check=True)
    flutter = 'flutter.bat' if os.name == 'nt' else 'flutter'
    build = [flutter, 'build', 'web', '--release', '--no-web-resources-cdn']
    if args.dev_guest_starter:
        build.append('--dart-define=LEXICON_DEV_GUEST_STARTER=true')
    subprocess.run(build, cwd=ROOT, check=True)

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

    version_startup_files(site, startup_recovery=args.startup_recovery,
                          guest_script=guest_bootstrap() if args.dev_guest_starter else '')

    total = sum(
        os.path.getsize(os.path.join(dp, f))
        for dp, _, files in os.walk(RELEASE_DIR)
        for f in files
    )
    print(f'Staged {RELEASE_DIR} ({total / 1e6:.1f} MB total)')


if __name__ == '__main__':
    main()
