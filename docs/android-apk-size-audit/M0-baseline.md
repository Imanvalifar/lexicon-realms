# M0 — Android release baseline

Fetched `origin/main` at `d45a5d14f64f7188104b1c5a2d9cc48b81398621` and built from that commit in the isolated `perf/android-apk-size-audit` worktree. The manager reference `684da2dbd222d3ce819906d0592deeb2b9447f8d` is an ancestor. The only tree difference is `.gitignore`. This checkpoint changes only this report.

Windows 11 x64, Flutter 3.50.4 (`fd84ba6db8`, engine `9cd60c2018`), Dart 3.14.4, Gradle 9.5.0, Android Gradle Plugin 9.3.1, JBR 25.0.2, NDK 28.2.13676358, Android Build Tools 36.0.0. APK manifests declare min SDK 24 and target SDK 36. Locked dependencies restored offline. Native build hooks verified the cached AVIF and SQLite binaries against their pinned checksums after the upstream download path failed.

| Unsigned release artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| Universal | 186,506,941 | `6ef5da4fcb32c69a22af5ed3de551867bc7238981ebeb9f2b39f820054f311bd` |
| ARM64 with Flutter size analysis | 97,649,051 | `fbf8d88b213c505b608d43c55ea2d5c3242e129ce3d133a3189c74dc82aff134` |
| Official ARM64 split | 97,649,059 | `c2d9aa99f6193de2a817d1677be631bfef61721af881e4fd59df19d32cb3deec` |
| Official ARMv7 split | 91,084,587 | `8116e54d2e692af59d9e2452bdf5b2990b3c370da2b827860c15b9ba5be79e33` |
| Official x86-64 split | 103,717,351 | `a0ce9f2e188cc719e00534fdbf4e27add82428cc3237c17370fb386593f7867c` |
| Compressed native libraries, ARM64 | 71,315,127 | `3a832a6604df898d9b9ffeeb361df386546cff90ce859a5fac8a41fd99512f78` |
| Compressed native libraries, ARMv7 | 70,667,611 | `06eff380aa5625b9d273f09b781574be5758ca10d1de497aae5e269a562bd9f2` |
| Compressed native libraries, x86-64 | 73,159,839 | `6c75c1ebb1a3a3845c5668f260d67a86dfd45a62be53ab60c11d578970892a03` |

- Build commands were `flutter build apk --no-pub --release`, the same command with `--split-per-abi`, and the split command with `--target-platform=android-arm64 --analyze-size`. The latter emitted the Flutter DevTools JSON. The compressed experiment rebuilt the three splits with only `packaging.jniLibs.useLegacyPackaging = true` temporarily set in the isolated Gradle file. The default configuration was restored after the build.
- The universal APK stores 44,613,592 native bytes for ARM64, 38,021,644 for ARMv7, and 50,668,608 for x86-64. Major compressed ZIP asset groups are images (20,471,993 bytes), vocabulary (20,006,195), environments (7,642,215), audio (2,022,114), and fonts (994,268). All 1,310 entries under `assets/flutter_assets/` matched the universal APK byte for byte in the standard and compressed splits. The single-target analysis build differs only in the Flutter native-assets manifest within that prefix. Each compressed split also preserved all eight matching ELF payloads byte for byte.
- The official ARM64 split saves 88,857,882 download bytes (47.64%) versus universal. Compression saves a further 26,333,932 bytes. The compressed ARM64 APK enables native extraction and has 44,613,592 bytes of native payload. APK plus extracted native bytes would total 115,928,719 bytes, 18,279,660 more than the standard split, before filesystem, ART, and app-data overhead. Installed footprint, install time and startup require device measurements.
- `zipalign -c -P 16 -v 4` passed on all eight APKs. Stored native entries start at 16 KiB ZIP offsets. The compressed entries are extracted and are exempt from the ZIP offset requirement. ELF inspection found 4 KiB load segments in the pinned `libavif_native.so` on all three ABIs and in `libonnxruntime4j_jni.so` on ARMv7. Compression retains those ELF segments. The baseline and experiments therefore lack verified native 16 KiB compatibility. [Android page-size requirements](https://developer.android.com/guide/practices/page-sizes)
- The package is `com.lexiconrealms.lexicon_realms`. The baseline universal version code is 1, and Flutter gave the ARM64 split version code 2001. Release distribution and upgrade checks need to account for those offsets. `apksigner verify` confirmed the baseline was unsigned. [Flutter Android release documentation](https://docs.flutter.dev/deployment/android)
- `flutter analyze --no-fatal-infos --no-pub` reported no issues. The focused host suite passed 313 tests covering games, Worlds, SVGs, themes, localization, and animated art. The full suite includes SQLite schema and data writes prohibited by the task instructions. ADB found no physical device or emulator, so install and startup timings and Android functionality remain unmeasured.

APKs, DevTools JSON, per-entry SHA-256 inventories, manifest dumps, and logs are in the local sibling folder `lexicon-realms-apk-evidence`. Next is the byte-for-byte seed compression experiment. Device acceptance remains gated on a test target and validated native alignment.
