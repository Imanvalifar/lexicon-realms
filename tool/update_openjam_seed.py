#!/usr/bin/env python3
"""Force-refresh cached Openjam JSON exports and rebuild the offline seed asset.

Use this after a new Openjam release is published. The normal build
(`python tool/build_openjam_database.py`) already re-downloads any missing
files and checks `/v1/meta` for the dataset version; this helper clears the
per-version cache first so changed files on the same version tag are refreshed.
"""

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    cache_root = ROOT / "tool" / ".openjam_cache"
    if cache_root.exists():
        print(f"[update-seed] Clearing cache {cache_root}")
        shutil.rmtree(cache_root)
    cmd = [sys.executable, str(ROOT / "tool" / "build_openjam_database.py")]
    return subprocess.call(cmd, cwd=str(ROOT))


if __name__ == "__main__":
    sys.exit(main())
