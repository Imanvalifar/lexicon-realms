"""Builds the Flutter web release and stages it into `web_release/` for publishing.

Steps:
1. Runs `python tool/build_web_seed.py` to refresh the compact web seed.
2. Builds with local CanvasKit for offline installations.
3. Copies `build/web` -> `web_release/` and removes the full native 20 MB seed
   asset copy that web never reads (web uses vocab_seed.js via a script tag).

Run: python tool/build_web_release.py
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_WEB = os.path.join(ROOT, 'build', 'web')
RELEASE_DIR = os.path.join(ROOT, 'web_release')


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

    # web/flutter_bootstrap.js selects the universal CanvasKit runtime.
    # Omit the alternate engines and debug symbols from this JS release.
    runtime = os.path.join(RELEASE_DIR, 'canvaskit')
    keep = {'canvaskit.js', 'canvaskit.wasm'}
    if not keep.issubset(os.listdir(runtime)):
        raise SystemExit('Missing offline CanvasKit runtime')
    for entry in os.scandir(runtime):
        if entry.is_dir():
            shutil.rmtree(entry.path)
        elif entry.name not in keep:
            os.remove(entry.path)

    web_seed = os.path.join(RELEASE_DIR, 'vocab_seed.js')
    if not os.path.isfile(web_seed):
        raise SystemExit('Compact web seed script missing from web_release')

    total = sum(
        os.path.getsize(os.path.join(dp, f))
        for dp, _, files in os.walk(RELEASE_DIR)
        for f in files
    )
    print(f'Staged {RELEASE_DIR} ({total / 1e6:.1f} MB total)')


if __name__ == '__main__':
    main()
