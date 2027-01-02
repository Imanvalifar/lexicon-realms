# M4 — Android native 16 KiB alignment and APK size

Implementation base `d45a5d14f64f7188104b1c5a2d9cc48b81398621` from `origin/main`. Audit reference `68a8f864a583b36cf718da28517b2ba852ca055b` is preserved on the audit branch and in [draft PR #14](https://github.com/Imanvalifar/lexicon-realms/pull/14).

## Dependency provenance

- The app pins `avif_native` 0.2.0 at `bb97b27fd9d74c41b45175d57d2b3752787d7698`. Its manifest downloads the `native-v0.2.0` decode-only dav1d profile. Upstream HEAD still points to this commit and no newer native release tag was present. Those libraries have 4 KiB `PT_LOAD` alignment on ARM64, ARMv7 and x86-64. The upstream sources pin libavif 1.4.2 at `c5240fc79fe5c2407e10afd35f5505ef6333ea49` and dav1d 1.5.3 at `b546257f770768b2c88258c533da38b91a06f737`. The pinned release script also lists libaom 3.14.1, which the decode-only profile excludes. The shim is MIT, libavif is BSD-2-Clause, and dav1d is BSD-2-Clause. [Pinned release manifest](https://github.com/Zhangw1998/avif_native/blob/bb97b27fd9d74c41b45175d57d2b3752787d7698/native/manifest.json) · [Build versions](https://github.com/Zhangw1998/avif_native/blob/bb97b27fd9d74c41b45175d57d2b3752787d7698/native/versions.json) · [Licenses](https://github.com/Zhangw1998/avif_native/tree/bb97b27fd9d74c41b45175d57d2b3752787d7698/LICENSES)
- The reproducible AVIF build uses the same shim and codec revisions, Android API 21, SDK CMake 3.22.1, Ninja 1.10.2, Meson 1.8.2, NASM 2.16.03, and NDK 28.2.13676358. It builds dav1d as a static library with assembly enabled, links the decode-only shim at `MinSizeRel` with `-Wl,-z,max-page-size=16384`, and strips unused symbols. The packaged outputs are checked again after Gradle processes them. [Upstream CMake profile](https://github.com/Zhangw1998/avif_native/blob/bb97b27fd9d74c41b45175d57d2b3752787d7698/native/CMakeLists.txt) · [Android page-size verification](https://developer.android.com/guide/practices/page-sizes)
- The app used `com.microsoft.onnxruntime:onnxruntime-android:1.22.0`. Its ARMv7 `libonnxruntime4j_jni.so` had 4 KiB ELF alignment. The patch updates the full MIT-licensed AAR to 1.23.2. Every load segment from both ONNX libraries in that AAR passed 16 KiB static verification. AAR SHA-256 is `82048d1f462218adae4ba76477089ab0ba76093d84f733540066db1a8ba6b827`. Its SHA-1 matched Maven Central's published checksum. NDK Clang confirmed 318 named `OrtApi` C member offsets from 1.22.0 are unchanged in 1.23.2 across all three Android ABIs. Android voice inference remains a device gate. [Official 1.23.2 AAR and POM](https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.23.2/) · [ONNX Runtime licenses](https://github.com/microsoft/onnxruntime/blob/v1.23.2/LICENSE) · [Third-party notices](https://github.com/microsoft/onnxruntime/blob/v1.23.2/ThirdPartyNotices.txt)
- APK ABIs are `arm64-v8a`, `armeabi-v7a`, and `x86_64`. Flutter release packaging excludes 32-bit `x86`, although the ONNX AAR carries it. There is no new ABI exclusion. ARMv7 alignment was checked as a static packaging requirement.

## Build and verification

Run `tool/build_android_avif.py --help` to build the AVIF libraries from the three pinned Git checkouts. Use Python 3.11 or newer, Meson 1.8.2 and NASM 2.16.03, plus the SDK versions above. Run locked `flutter pub get` and `flutter gen-l10n` before building. Then run `tool/build_android_m4.py --help` in an isolated checkout and pass the rebuilt AVIF output and a fresh APK output directory. Flutter 3.50.4, Dart 3.14.4, Gradle 9.5.0, AGP 9.3.1, and JBR 25.0.2 were used for the APKs.

The comparison script temporarily selects the upstream AVIF hook's local-library override and Gradle packaging options. It restores both files afterward. The compatible comparison APKs require that wrapper and the rebuilt AVIF files. A normal Flutter release build still selects the original upstream AVIF prebuilt, which has 4 KiB load segments. Keep the wrapper or secure an aligned upstream AVIF release before adopting the candidate in regular Android packaging. [Upstream local-library hook](https://github.com/Zhangw1998/avif_native/blob/bb97b27fd9d74c41b45175d57d2b3752787d7698/hook/build.dart)

Use `tool/verify_android_apk.py --help` to check the complete APK against the M0 universal baseline. It checks ELF class, machine, ABI inventory and every `PT_LOAD`, runs `zipalign -c -P 16 4`, and compares decompressed asset SHA-256 for each path. A single-ABI build may have a target-specific Flutter native-assets manifest. All bundled maps, artwork, masks, characters, fonts, audio, and database payloads are expected to match byte for byte.

## Build results

| Variant | Exact bytes | SHA-256 |
| --- | ---: | --- |
| ARM64 standard | 98,795,931 | `a70528ebbf5c304e846f0c67acc41579fcdecd2a063d5ce4634c0462d4addc12` |
| ARM64 compressed | 71,730,115 | `ae9c85bd16d0be39fd5a7462e599c288c63a1e1fe0dd1ceaa1472390f4984084` |
| Universal standard | 189,718,205 | `cf880257a6d67c42dd1c50546ab887a3f1026dffc51c52ac08fc3227620d1f04` |
| Universal compressed | 110,431,785 | `27ccb07ab621728361dd164b7cc78b2f0c569cd6d0b7790c5c578900a51b3c8d` |
| Signed LAB ARM64 candidate | 71,880,950 | `4a02b0516d3e58b8164fa3876be68f7da6231b9dd63096a793171cb0f84bdc08` |

Compression reduced the ARM64 APK by 27,065,816 bytes and the universal APK by 79,286,420 bytes against matching standard M4 builds. Against the M0 compressed artifacts, the newer runtime and aligned libraries add 414,988 ARM64 bytes and 1,228,016 universal bytes. The M4 compressed ARM64 package would extract 45,749,544 native bytes, so APK plus extracted native bytes is 117,479,659 before filesystem, ART, and application-data overhead. Installed footprint and launch timings still require device measurements.

All four release variants passed the checks. There are 8 ELF files in each ARM64 APK and 24 in each universal APK. Standard and compressed variants preserve every ELF payload SHA-256 for the same ABI set. Every rebuilt AVIF library has three load segments aligned at `0x4000` and preserves the prebuilt's 30 exported symbols and its `libc.so`, `libdl.so`, and `libm.so` dependencies. Universal APKs match all 1,310 Flutter asset entries from the audit baseline. ARM64 APKs have one expected difference, the Flutter native-assets target manifest. Asset contents are unchanged.

The published ONNX full AAR settings at both versions target SDK 34 with min SDK 24, Java/JNI and shared libraries, Ninja, LTO, NNAPI and XNNPACK across four ABIs. The app uses only its existing CPU path. [1.22.0 build settings](https://github.com/microsoft/onnxruntime/blob/v1.22.0/tools/ci_build/github/android/default_full_aar_build_settings.json) · [1.23.2 build settings](https://github.com/microsoft/onnxruntime/blob/v1.23.2/tools/ci_build/github/android/default_full_aar_build_settings.json)

## LAB acceptance

The candidate reports package `com.lexiconrealms.lexicon_realms.lab`, label **Lexicon Realms LAB**, and version code 2002. The dedicated LAB certificate SHA-256 is `402e5e2aaafb585c4b9cb6b3565167b50044bba70fb2399908c19a0e425cf1a9`. The signed APK passed `apksigner verify` and the static alignment and asset-hash checks. The test key stays outside the repository and artifact folder. The LAB handoff includes upstream license notices for the rebuilt codec and updated runtime, while in-app Flutter assets retain their audited hashes.

The signed LAB upgrade fixture uses the same package and certificate with version code 2001 and the original 1.22.0 ONNX and 4 KiB AVIF libraries. It is 97,800,438 bytes with SHA-256 `e18f50b844e2237ec7dbeb2a6225af5a3afb68e0fe7f6d03b8d089bc27b70f6e`. Install it on a 4 KiB test device for upgrade testing. Use the version-2002 candidate alone for the 16 KiB fresh-launch test.

ADB listed no device, and the SDK listed no configured Android virtual device. Fresh launch offline, upgrade, Android audio or TTS, install timing, startup and gameplay performance, and execution with compatibility mode off on a verified 16 KiB device remain pending. This checkpoint measures static alignment only.

The M4 checkout passed `flutter analyze --no-fatal-infos --no-pub`. The relevant Windows host test rerun passed 266 tests across Worlds, animation, narration, voice routing, ambient audio, and media sessions. The run used the audited Dart and asset source because M4 changes only Android packaging and build tooling. The Python tools compiled, caught the four known bad libraries in the original APK, and passed the new candidate checks. The full suite includes prohibited SQL schema and data writes and was skipped.

Build logs, manifests, complete per-entry SHA-256 JSON, license files, and test instructions are in the local sibling folder `lexicon-realms-m4-evidence`.
