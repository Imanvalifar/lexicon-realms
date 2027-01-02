#!/usr/bin/env python3
"""Audit APK or AAB contents against a universal APK baseline."""

import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import zipfile


PAGE_SIZE = 16_384
ELF_ABIS = {"armeabi-v7a": (1, 40), "arm64-v8a": (2, 183), "x86_64": (2, 62)}
FLUTTER_ASSETS = "assets/flutter_assets/"
NATIVE_MANIFEST = FLUTTER_ASSETS + "NativeAssetsManifest.json"


def file_digest(stream):
    return hashlib.file_digest(stream, "sha256").hexdigest()


def asset_hashes(archive, prefix=""):
    hashes = {}
    for entry in archive.infolist():
        if entry.filename.startswith(prefix + FLUTTER_ASSETS) and not entry.is_dir():
            name = entry.filename.removeprefix(prefix)
            if name in hashes:
                raise ValueError(f"Duplicate Flutter asset {entry.filename}")
            with archive.open(entry) as stream:
                hashes[name] = file_digest(stream)
    return hashes


def load_segments(data, abi):
    elf_class, machine = ELF_ABIS[abi]
    if data[:6] != b"\x7fELF" + bytes((elf_class, 1)):
        raise ValueError(f"Wrong ELF class or byte order for {abi}")
    if struct.unpack_from("<H", data, 18)[0] != machine:
        raise ValueError(f"Wrong ELF machine for {abi}")
    is64 = elf_class == 2
    start = struct.unpack_from("<Q" if is64 else "<I", data, 32 if is64 else 28)[0]
    stride, count = struct.unpack_from("<HH", data, 54 if is64 else 42)
    layout = struct.Struct("<IIQQQQQQ" if is64 else "<IIIIIIII")
    if not count or stride < layout.size or start + stride * count > len(data):
        raise ValueError("Invalid ELF program header table")
    segments = []
    for index in range(count):
        fields = layout.unpack_from(data, start + stride * index)
        if fields[0] == 1:
            offset, vaddr = fields[2:4] if is64 else fields[1:3]
            align = fields[-1]
            segments.append({"offset": offset, "virtual_address": vaddr, "align": align,
                             "compatible": align >= PAGE_SIZE and align % PAGE_SIZE == 0
                             and (vaddr - offset) % PAGE_SIZE == 0})
    if not segments:
        raise ValueError("ELF has no PT_LOAD segments")
    return segments


def native_entries(archive, prefix=""):
    return [entry for entry in archive.infolist()
            if entry.filename.startswith(prefix + "lib/") and entry.filename.endswith(".so")]


def audit(path, expected_abis, baseline, zipalign, native_packaging=None):
    bundle = path.suffix == ".aab"
    prefix = "base/" if bundle else ""
    with path.open("rb") as stream:
        report = {"aab" if bundle else "apk": path.name,
                  "bytes": path.stat().st_size, "sha256": file_digest(stream)}
    errors = []
    by_name = {}
    with zipfile.ZipFile(path) as archive, zipfile.ZipFile(baseline) as reference:
        duplicates = sorted(name for name, count in Counter(archive.namelist()).items() if count > 1)
        if duplicates:
            errors.append(f"Duplicate ZIP entries: {duplicates}")
        bad_entry = archive.testzip()
        if bad_entry:
            errors.append(f"ZIP integrity check failed for {bad_entry}")
        current_assets = asset_hashes(archive, prefix)
        baseline_assets = asset_hashes(reference)
        mismatches = sorted(name for name in current_assets.keys() | baseline_assets.keys()
                            if current_assets.get(name) != baseline_assets.get(name))
        report["flutter_assets"] = len(current_assets)
        report["flutter_asset_hashes"] = current_assets
        report["flutter_asset_differences"] = mismatches
        if (len(current_assets) != len(baseline_assets)
                or any(name != NATIVE_MANIFEST or set(expected_abis) == set(ELF_ABIS)
                       for name in mismatches)):
            errors.append("Bundled asset hashes differ from baseline.")
        reference_libs = {entry.filename for entry in native_entries(reference)
                          if entry.filename.split("/")[1] in expected_abis}
        for entry in native_entries(archive, prefix):
            name = entry.filename.removeprefix(prefix)
            abi = name.split("/")[1]
            if abi not in expected_abis:
                errors.append(f"Unexpected ABI in {entry.filename}")
                continue
            data = archive.read(entry)
            segments = load_segments(data, abi)
            by_name[name] = {"sha256": hashlib.sha256(data).hexdigest(),
                             "zip_bytes": entry.compress_size, "raw_bytes": len(data),
                             "zip_method": entry.compress_type, "load_segments": segments}
            if not all(segment["compatible"] for segment in segments):
                errors.append(f"Invalid 16 KiB ELF load alignment in {entry.filename}")
            if native_packaging is not None and entry.compress_type != native_packaging:
                errors.append(f"Unexpected compression method in {entry.filename}")
        if by_name.keys() != reference_libs:
            errors.append(f"Native library inventory differs: {sorted(by_name.keys() ^ reference_libs)}")
        if {name.split("/")[1] for name in by_name} != set(expected_abis):
            errors.append("Packaged ABI set differs from the requested ABI set.")
    report["native_libraries"] = by_name
    if not bundle:
        verification = subprocess.run([zipalign, "-c", "-P", "16", "4", path],
                                      capture_output=True, text=True, check=False)
        report["zipalign_exit_code"] = verification.returncode
        if verification.returncode:
            errors.append((verification.stdout + verification.stderr).strip() or "ZIP alignment failed.")
    report["errors"] = errors
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--baseline", type=Path, required=True, help="Universal baseline APK")
    parser.add_argument("--zipalign", help="Required for APKs. Check AAB delivery APKs after running bundletool.")
    methods = {"compressed": zipfile.ZIP_DEFLATED, "stored": zipfile.ZIP_STORED}
    parser.add_argument("--native-packaging", choices=methods, help="Expected APK native ZIP method")
    parser.add_argument("--abi", action="append", choices=ELF_ABIS)
    args = parser.parse_args()
    if args.archive.suffix not in (".apk", ".aab"):
        parser.error("Expected an .apk or .aab")
    if args.archive.suffix == ".apk" and not args.zipalign:
        parser.error("--zipalign is required for APKs")
    if args.archive.suffix == ".aab" and args.native_packaging:
        parser.error("Check --native-packaging on an APK generated from the AAB")
    report = audit(args.archive, args.abi or ELF_ABIS, args.baseline, args.zipalign,
                   methods.get(args.native_packaging))
    print(json.dumps(report, indent=2, sort_keys=True))
    return bool(report["errors"])


if __name__ == "__main__":
    raise SystemExit(main())
