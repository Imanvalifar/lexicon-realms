# M2 — Masks and bundled media

Baseline `d45a5d14f64f7188104b1c5a2d9cc48b81398621`. Parent checkpoint `8aa55e7df4ece83c843d06f0ad609c9c3c49081f`. This checkpoint changes only this report. Release APK sizes and checksums remain those in M0.

- Pillow 13 converted all 236 PNG masks in memory with WebP lossless encoding, exact transparent pixels, and method 6. Pillow decoded all 236 copies to identical RGBA pixels. Original total size was 2,206,089 bytes, which matches the APK payload, and the WebP copies totaled 1,447,244 bytes. The per-file sizes and SHA-256 digests are recorded in `masks.tsv` in the local evidence folder.
- Flutter 3.50.4 on Windows opened the same WebP payloads at their original `.png` names. Dimensions matched for all 236. Both straight and premultiplied RGBA differed for 217 masks, so the exact-pixel test failed. The app keeps the original PNGs.
- The Android ONNX runtime currently supports the optional offline voice packs. The app opens `libonnxruntime.so` through Dart FFI for CPU inference. The baseline ARM64 APK includes 18,214,224 bytes for the runtime and 75,720 bytes for the Java JNI library. There is no validated substitute for the runtime. The Java JNI library needs a consumer and compatibility review before removal. Existing voice routing and the full AAR were retained.
- The baseline and all three compressed splits contain identical audio and fonts. The packaged audio directory has 13 entries totaling 2,022,114 ZIP bytes. The font directory has eight entries totaling 994,268 ZIP bytes. Bundled library content has ten entries totaling 272,194 ZIP bytes and includes the local story audio. Existing Flutter release icon tree shaking was active. Required media and font assets were retained.

Next is the candidate packaging comparison and Android acceptance status. Android device decode, playback, and TTS remain unmeasured.
