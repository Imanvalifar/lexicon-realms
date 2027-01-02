#!/usr/bin/env python3
"""Build the Android APK comparison with local, rebuilt AVIF native assets."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--avif", required=True, type=Path, help="Output of build_android_avif.py")
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--flutter", default="flutter")
    parser.add_argument("--lab", action="store_true", help="Build only the ARM64 LAB upgrade APK")
    args = parser.parse_args()

    root = Path(__file__).resolve().parents[1]
    if (root / "android/key.properties").exists():
        raise SystemExit("Use an isolated worktree without owner signing configuration.")
    if args.output.exists():
        raise SystemExit("Choose a fresh APK output directory.")
    for target in ("android-arm", "android-arm64", "android-x64"):
        library = args.avif / target / "libavif_native.so"
        if not library.is_file():
            raise SystemExit(f"Missing rebuilt AVIF library {library}")
    args.output.mkdir(parents=True)
    pubspec = root / "pubspec.yaml"
    original = pubspec.read_bytes()
    pattern = rb"(?m)^    avif_native:\r?\n      features: decode(?=\r?$)"
    library_path = args.avif.resolve().as_posix() + "/{target}/libavif_native.so"
    override = f"\n      library: {json.dumps(library_path)}".encode()
    patched, replacements = re.subn(pattern, lambda match: match.group() + override, original)
    if replacements != 1:
        raise SystemExit("Expected one decode-only avif_native hook configuration.")

    environment = os.environ.copy()
    properties = root / "android/gradle.properties"
    original_properties = properties.read_bytes()
    if re.search(rb"(?m)^\s*lexicon(?:Lab|CompressNative)\s*=", original_properties):
        raise SystemExit("Remove worktree-local lexiconLab and lexiconCompressNative settings first.")
    if args.lab:
        variants = [(True, True, "lab-upgrade-arm64-unsigned.apk")]
    else:
        variants = [
            (False, True, "standard-arm64.apk"),
            (True, True, "compressed-arm64.apk"),
            (False, False, "standard-universal.apk"),
            (True, False, "compressed-universal.apk"),
        ]
    try:
        pubspec.write_bytes(patched)
        for compress, arm64, filename in variants:
            flags = f"\nlexiconLab={str(args.lab).lower()}\nlexiconCompressNative={str(compress).lower()}\n"
            properties.write_bytes(original_properties + flags.encode())
            command = [args.flutter, "build", "apk", "--no-pub", "--release"]
            source = "app-release.apk"
            if arm64:
                command.extend(["--split-per-abi", "--target-platform=android-arm64"])
                source = "app-arm64-v8a-release.apk"
            if args.lab:
                command.append("--build-number=2")
            with (args.output / filename).with_suffix(".log").open("wb") as log:
                print(f"Building {filename}", flush=True)
                subprocess.run(command, cwd=root, env=environment, stdout=log,
                               stderr=subprocess.STDOUT, check=True)
            shutil.copyfile(root / "build/app/outputs/flutter-apk" / source, args.output / filename)
    finally:
        pubspec.write_bytes(original)
        properties.write_bytes(original_properties)


if __name__ == "__main__":
    main()
