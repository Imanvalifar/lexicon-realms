# M3 — Candidate and acceptance

Baseline `d45a5d14f64f7188104b1c5a2d9cc48b81398621`. Parent checkpoint `8909a23c3fdcbbb8f9a037614806611acf559438`. The additional universal experiment was built from the M1 checkpoint, with an identical app source tree and the same temporary Gradle native-library compression option used for the splits. This checkpoint changes only this report.

| Distribution | Before | Experimental APK | Download reduction | Experimental SHA-256 |
| --- | ---: | ---: | ---: | --- |
| Universal | 186,506,941 B | 109,203,769 B | 77,303,172 B | `e92f791e3d8f48fee7317fc44e5065e96615fa42abea72e20bf9c121377a1d5b` |
| ARM64 from universal | 186,506,941 B | 71,315,127 B | 115,191,814 B | `3a832a6604df898d9b9ffeeb361df386546cff90ce859a5fac8a41fd99512f78` |
| ARM64 from standard split | 97,649,059 B | 71,315,127 B | 26,333,932 B | `3a832a6604df898d9b9ffeeb361df386546cff90ce859a5fac8a41fd99512f78` |

Baseline checksums are in M0. The 71,315,127-byte split is the smallest ARM64 candidate measured. The 109,203,769-byte universal candidate retains all three ABIs and version code 1. Its 1,310 Flutter asset entries and 24 native payloads match the original universal artifact byte for byte after ZIP decompression. ZIP alignment passed. On an ARM64 device, APK plus extracted native payload would occupy 153,817,361 bytes for the compressed universal candidate, before filesystem, ART, and app-data overhead.

- Host analyzer passed. Flutter host tests passed 313 game, art, and localization checks plus 24 voice routing, narration, ambient audio, and media session checks with test doubles. Host checks exercise both Worlds and animated assets. The mask conversion failed Flutter's pixel-equality gate and was excluded. The Zstd experiment was excluded pending Android extraction and migration validation.
- Android device acceptance is pending. ADB showed no connected devices and the SDK listed no Android virtual devices. Install size and time, cold and warm startup, first guest launch in airplane mode, offline vocabulary, both Worlds and game screens, animation frame delivery, audio/TTS, local persistence, and in-place upgrade were not measured on Android. Tests that create, migrate, or update SQLite databases are also blocked by the task's no-write rule.
- The candidate retains the baseline AVIF 4 KiB ELF segments. Direct support on 16 KiB devices is unverified. An aligned AVIF build and verification of supported-ABI dependencies are needed before the compatibility gate can pass. Measure the standard and compressed packages side by side on an authorized Android test target before choosing a release configuration. Upgrade testing must use an authorized test build and account for the ABI-split version code.

APKs and raw verification logs stay in the local sibling `lexicon-realms-apk-evidence` folder. Candidate builds are unsigned experiments. The branch contains four audit reports. Packaging changes were reverted after the experiments, and release adoption is pending the Android checks above.
