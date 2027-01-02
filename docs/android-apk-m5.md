# M5 Android release size integration

M5 starts at M4 `26334310d835e3f82d1956cc9186759b24261b6a`. `main` resolved to `d45a5d14f64f7188104b1c5a2d9cc48b81398621`, the direct parent of M4. [Draft PR #15](https://github.com/Imanvalifar/lexicon-realms/pull/15) · [M4 comparisons and provenance](android-apk-m4.md)

## Ordinary builds

Use Flutter 3.50.4 as pinned by CI, its Dart 3.14.4 SDK, and the repository's Gradle 9.5.0 and AGP 9.3.1. Install Android APIs 35 and 36, Build Tools 36.0.0, NDK 28.2.13676358, and SDK CMake 3.22.1. The JNI plugin uses API 35. Run from the repository root in an isolated checkout for unsigned evidence builds.

```sh
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter build apk --no-pub --release
flutter build apk --no-pub --release --split-per-abi --target-platform=android-arm64
flutter build appbundle --no-pub --release
```

The `avif_native` dependency is a checked-in snapshot of upstream `bb97b27fd9d74c41b45175d57d2b3752787d7698`. Only its three Android decode-only manifest entries select new files. The unchanged upstream hook checks their SHA-256 and fails if a file is missing or differs. It still selects the original artifacts for other platforms. The asset ID and Dart integration stay the same.

Gradle checks the original ONNX Runtime 1.23.2 AAR against the verified SHA-256 before building a release. The Gradle release variant uses AGP's extracted native-library packaging for direct APKs and bundle delivery. The ordinary app ID is `com.lexiconrealms.lexicon_realms`, and existing owner signing still comes from `android/key.properties`. A review build in a checkout without that file is unsigned. Store signing and version-code policy carry over from the existing distribution.

Set `ORG_GRADLE_PROJECT_lexiconCompressNative=false` on the same APK or AAB command to keep native libraries uncompressed and page-aligned. Use that distribution fallback if runtime, install or storage measurements warrant it. It keeps both pinned native dependencies. `ORG_GRADLE_PROJECT_lexiconLab=true` selects the separate `.lab` package and label and prevents release signing through the owner configuration. Use a dedicated test key to sign the LAB APK once and verify with `apksigner verify --verbose --print-certs`.

## Rebuild and independently verify

The AVIF snapshot pins decode-only libavif 1.4.2 at `c5240fc79fe5c2407e10afd35f5505ef6333ea49` and dav1d 1.5.3 at `b546257f770768b2c88258c533da38b91a06f737`, with the upstream shim revision above. The original source checkouts and toolchain must be present. The normal app build consumes the checked-in outputs. To audit their provenance, use SDK CMake 3.22.1 and Ninja 1.10.2, Meson 1.8.2, NASM 2.16.03, and the same NDK as above.

```sh
python3 tool/build_android_avif.py \
  --avif-native "$SHIM_CHECKOUT" --libavif "$LIBAVIF_CHECKOUT" \
  --dav1d "$DAV1D_CHECKOUT" --sdk "$ANDROID_HOME" --output "$NEW_OUTPUT_DIR"
sha256sum "$NEW_OUTPUT_DIR"/android-*/libavif_native.so
sha256sum third_party/avif_native/native/android-*/libavif_native.so
```

The app consumes the official full ONNX Android AAR with SHA-256 `82048d1f462218adae4ba76477089ab0ba76093d84f733540066db1a8ba6b827`. Reproducing the M4 ONNX input means resolving that AAR. The Android release assets include the AVIF shim and codec licenses plus the ONNX license and third-party notices. The snapshot retains the upstream shim source and notices. [ONNX Android AAR 1.23.2](https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.23.2/)

| Rebuilt AVIF ABI | SHA-256 |
| --- | --- |
| ARMv7 | `e3163bc26a564009cf0227214265467fdf531c5a59ba61f8081a9778a97fd088` |
| ARM64 | `2a366a7766d5fd997180a2b967fea0aeb7f48a9f74917691a692b09accac09eb` |
| x86-64 | `03f26723902e5e282c82f12aac0db301b4fd72155b403fcb80af4e6e4a9532fd` |

Each rebuilt AVIF library preserves the upstream 30 exported symbols and the same three dynamic dependencies. All three of its load segments use 16 KiB alignment. Both ONNX libraries have 16 KiB load segments for all four AAR ABIs. The Flutter release ships ARMv7, ARM64 and x86-64. The 318 existing `OrtApi` member offsets match across the two ONNX versions on all four ABIs. ONNX publishes versioned ELF symbols with the corresponding release suffix, and the default exported names from 1.22.0 remain available in 1.23.2. The app resolves `OrtGetApiBase` by name and requests API v17.

An independent rebuild in a second output directory matched all three stripped AVIF files byte for byte outside the 20-byte GNU build ID. The table pins the first build's complete files, including those IDs. Android releases use those exact checked-in inputs.

The tracked asset tree matches current `main`. The bundled dictionary seed has SHA-256 `349f511fa18a92cf81df5a45361fb624b48a00718304ea40a23c02030c99b667` and expands to 49,819,648 bytes. SQLite's read-only integrity check returned `ok`, with 20,962 words and 36,085 senses in the database.

For matching size comparisons, use the same toolchain, ABI set, app ID, version, signing state and checkout on both builds. Save each output before running the next Flutter build. The baseline for asset comparison is an ordinary universal APK built at current `main` with the same toolchain.

```sh
python3 tool/verify_android_apk.py candidate.apk --baseline main-universal.apk \
  --zipalign "$ZIPALIGN" --native-packaging compressed
python3 tool/verify_android_apk.py candidate.aab --baseline main-universal.apk
java -jar "$BUNDLETOOL" validate --bundle=candidate.aab
java -jar "$BUNDLETOOL" dump config --bundle=candidate.aab
```

For ARM64 add `--abi arm64-v8a`. Use `--native-packaging stored` for a fallback APK. An AAB is a delivery input. Run `bundletool build-apks` with a disposable signing key, then check both its universal APK and its generated ABI splits with `zipalign -c -P 16 4`. Check the generated manifests for `extractNativeLibs` and verify their signatures. A stored `.so` must be page-aligned inside its output APK. For a compressed `.so`, the ELF load alignment applies after installation extracts it.

## Verification checkpoint

Locked package restore and Flutter analysis completed on Linux. Analysis reported two informational lints in the unchanged upstream AVIF hook. All 40 focused host tests passed. The full host suite, ordinary APK and AAB size and integrity checks, and CI for the M5 checkpoint are tracked separately in the review evidence as they finish.

## Device acceptance — BLOCKED

This Cloud machine has no Android emulator, virtual device, or attached Android hardware available. Device and OS measurements are pending. Keep the candidate in draft until review of the static evidence and the following device matrix.

1. Use dedicated 4 KiB and 16 KiB test targets. Record model, build fingerprint, Android release/API, ABI and `adb shell getconf PAGE_SIZE`. Disable page-size compatibility for Lexicon Realms LAB on the 16 KiB target and record how you verified it. Check the LAB SHA-256, signer, application ID and version before installing.
2. For the fresh install on each target, turn off Wi-Fi and mobile data before the first launch. Install the LAB APK using ADB. Complete guest onboarding. Check both worlds and enter a stage in each. Check AVIF backgrounds, masks, animated characters, English and Persian fonts, dictionary lookup and search results, packed ambient audio, and local ONNX voice playback. Exercise narration controls and verify background playback, audio focus interruption and resume. Record any crash, decoder error, missing asset, compatibility warning, download prompt or unexpected network dependency.
3. For the upgrade on a 4 KiB test device, install the same-key version-2001 LAB fixture first. Save a concrete set of guest progress, including a world or stage milestone, vocabulary state, settings and a reading position. Capture the state, then use `adb install -r candidate.apk` and repeat the cold launch offline. Compare every saved value and confirm the installed version code. The old 4 KiB fixture is intended for the 4 KiB device. Confirm an upgrade between already aligned builds on a 16 KiB device using a same-key, lower-version aligned LAB fixture when available.
4. Capture install duration for each run, five cold and five warm launches for each matching packaging variant on the same device, and foreground memory after first run and after voice playback. Use `adb shell am force-stop com.lexiconrealms.lexicon_realms.lab` for cold runs, `adb shell am start -W -n com.lexiconrealms.lexicon_realms.lab/com.lexiconrealms.lexicon_realms.MainActivity` for launch timing, and `adb shell dumpsys meminfo com.lexiconrealms.lexicon_realms.lab` for PSS. Record first-interactive time as well as Android activity timing and confirm that the process survives before recording a warm sample. Record Android Settings app, data and cache storage after equivalent operations. Retain the raw timings and notes by device, page size and exact APK hash.
5. The LAB fixture tests data migration using its disposable signing identity. The owner should verify the actual distribution upgrade separately with artifacts from the same authorized signing lineage before any rollout.
