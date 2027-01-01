"""Stage a standard release in `web_release/` or a Dev-only site in `build/dev-guest/`.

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
    from .web_artifact import DEV_ROOT, RELEASE, ROLLBACK, TRIAL, guest_bootstrap, guest_section, record_build
    from .web_starter import stage_starter
else:
    from startup_recovery import stage_recovery
    from web_artifact import DEV_ROOT, RELEASE, ROLLBACK, TRIAL, guest_bootstrap, guest_section, record_build
    from web_starter import stage_starter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_WEB = os.path.join(ROOT, 'build', 'web')
RELEASE_DIR = os.path.join(ROOT, 'web_release')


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
    source = source.replace(guest_marker, guest_section(guest_script))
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
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--dev-guest-starter', dest='mode', action='store_const', const=TRIAL,
                       help='Build the isolated installer for the exact HTTPS Dev origin')
    modes.add_argument('--dev-guest-rollback', dest='mode', action='store_const', const=ROLLBACK,
                       help='Build the matching installer-off Dev recovery site')
    parser.set_defaults(mode=RELEASE)
    args = parser.parse_args()
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_seed.py')], cwd=ROOT, check=True)
    subprocess.run([sys.executable, os.path.join(ROOT, 'tool', 'build_web_audio.py')], cwd=ROOT, check=True)
    flutter = 'flutter.bat' if os.name == 'nt' else 'flutter'
    build = [flutter, 'build', 'web', '--release', '--no-web-resources-cdn']
    site = Path(RELEASE_DIR)
    compiled = Path(BUILD_WEB)
    if args.mode != RELEASE:
        site = DEV_ROOT / args.mode
        compiled = DEV_ROOT / ('compiled-' + args.mode)
        define = 'LEXICON_DEV_GUEST_STARTER' if args.mode == TRIAL else 'LEXICON_DEV_GUEST_ROLLBACK'
        build.extend([f'--output={compiled}', f'--dart-define={define}=true'])
    subprocess.run(build, cwd=ROOT, check=True)

    if site.is_dir():
        shutil.rmtree(site)
    shutil.copytree(compiled, site)
    (site / '.last_build_id').unlink(missing_ok=True)
    (site / 'assets/assets/database/vocabulary_seed.sqlite.gz').unlink(missing_ok=True)

    # Flutter selects Chromium only when the necessary browser APIs exist.
    # Retain both local variants and omit unrelated engines/debug symbols.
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

    version_startup_files(site, startup_recovery=args.startup_recovery or args.mode != RELEASE,
                          guest_script=guest_bootstrap() if args.mode == TRIAL else '')
    record_build(site, args.mode)

    total = sum(
        os.path.getsize(os.path.join(dp, f))
        for dp, _, files in os.walk(site)
        for f in files
    )
    print(f'Staged {site} ({total / 1e6:.1f} MB total)')


if __name__ == '__main__':
    main()
