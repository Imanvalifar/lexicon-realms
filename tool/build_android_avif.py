#!/usr/bin/env python3
"""Build the pinned decode-only AVIF native asset with Android NDK r28."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys


AVIF_NATIVE_REVISION = "bb97b27fd9d74c41b45175d57d2b3752787d7698"
LIBAVIF_REVISION = "c5240fc79fe5c2407e10afd35f5505ef6333ea49"
DAV1D_REVISION = "b546257f770768b2c88258c533da38b91a06f737"
NDK_VERSION = "28.2.13676358"
ABIS = {
    "android-arm64": ("arm64-v8a", "aarch64-linux-android21", "aarch64"),
    "android-arm": ("armeabi-v7a", "armv7a-linux-androideabi21", "arm"),
    "android-x64": ("x86_64", "x86_64-linux-android21", "x86_64"),
}


def verify_source(path, revision):
    actual = subprocess.check_output(["git", "-C", path, "rev-parse", "HEAD"], text=True).strip()
    if actual != revision:
        raise SystemExit(f"{path} is at {actual}. Expected {revision}.")
    subprocess.run(["git", "-C", path, "diff", "--quiet", "HEAD", "--"], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--avif-native", type=Path, required=True)
    parser.add_argument("--libavif", type=Path, required=True)
    parser.add_argument("--dav1d", type=Path, required=True)
    parser.add_argument("--sdk", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--abi", choices=ABIS, action="append")
    args = parser.parse_args()

    for path, revision in (
        (args.avif_native, AVIF_NATIVE_REVISION),
        (args.libavif, LIBAVIF_REVISION),
        (args.dav1d, DAV1D_REVISION),
    ):
        verify_source(path, revision)

    output = args.output.resolve()
    if output.exists():
        raise SystemExit(f"Choose a fresh output directory. {output} already exists.")
    output.mkdir(parents=True)

    sdk = args.sdk.resolve()
    ndk = sdk / "ndk" / NDK_VERSION
    host = {"win32": "windows-x86_64", "linux": "linux-x86_64", "darwin": "darwin-x86_64"}[sys.platform]
    suffix = ".exe" if sys.platform == "win32" else ""
    llvm = ndk / "toolchains" / "llvm" / "prebuilt" / host / "bin"
    cmake_bin = sdk / "cmake" / "3.22.1" / "bin"
    environment = os.environ.copy()
    environment["PATH"] = os.pathsep.join([str(cmake_bin), environment["PATH"]])
    for executable in (llvm / f"clang{suffix}", cmake_bin / f"cmake{suffix}", cmake_bin / f"ninja{suffix}"):
        if not executable.is_file():
            raise SystemExit(f"Missing required build tool {executable}")
    if shutil.which("nasm", path=environment["PATH"]) is None:
        raise SystemExit("NASM must be on PATH so dav1d retains x86-64 assembly.")

    libavif = output / "libavif"
    shutil.copytree(args.libavif, libavif, ignore=shutil.ignore_patterns(".git"))
    dav1d = libavif / "ext" / "dav1d"
    shutil.copytree(args.dav1d, dav1d, ignore=shutil.ignore_patterns(".git"))

    for target in args.abi or ABIS:
        abi, triple, family = ABIS[target]
        cross = output / f"{abi}.meson"
        cross.write_text(
            f"""[binaries]
c = ['{(llvm / f'clang{suffix}').as_posix()}', '--target={triple}']
ar = '{(llvm / f'llvm-ar{suffix}').as_posix()}'
strip = '{(llvm / f'llvm-strip{suffix}').as_posix()}'

[properties]
needs_exe_wrapper = true

[host_machine]
system = 'android'
cpu_family = '{family}'
cpu = '{family}'
endian = 'little'
""",
            encoding="utf-8",
        )
        dav1d_build = dav1d / "build" / abi
        subprocess.run(
            [sys.executable, "-m", "mesonbuild.mesonmain", "setup", dav1d_build, dav1d,
             "--cross-file", cross, "--buildtype=release", "--default-library=static",
             "-Denable_asm=true", "-Denable_tools=false", "-Denable_examples=false", "-Denable_tests=false"],
            env=environment, check=True,
        )
        subprocess.run([cmake_bin / f"ninja{suffix}", "-C", dav1d_build, "-j", "3"], env=environment, check=True)

        build = output / f"{abi}-cmake"
        subprocess.run(
            [cmake_bin / f"cmake{suffix}", "-G", "Ninja", "-S", args.avif_native.resolve() / "native", "-B", build,
             f"-DCMAKE_TOOLCHAIN_FILE={ndk.as_posix()}/build/cmake/android.toolchain.cmake",
             f"-DANDROID_ABI={abi}", "-DANDROID_PLATFORM=21", "-DCMAKE_BUILD_TYPE=MinSizeRel",
             f"-DLIBAVIF_SOURCE_DIR={libavif.as_posix()}", "-DAVIF_PROFILE=decode-dav1d",
             "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-z,max-page-size=16384"],
            env=environment, check=True,
        )
        subprocess.run([cmake_bin / f"cmake{suffix}", "--build", build, "--target", "avif_native", "--parallel", "3"],
                       env=environment, check=True)
        artifact = output / target / "libavif_native.so"
        artifact.parent.mkdir()
        subprocess.run([llvm / f"llvm-strip{suffix}", "--strip-unneeded", "-o", artifact,
                        build / artifact.name], check=True)
        subprocess.run([llvm / f"llvm-readelf{suffix}", "-W", "-l", artifact], check=True)


if __name__ == "__main__":
    main()
