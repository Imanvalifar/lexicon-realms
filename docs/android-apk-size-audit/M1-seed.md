# M1 — Vocabulary seed compression

Baseline `d45a5d14f64f7188104b1c5a2d9cc48b81398621`. Parent checkpoint `9824e02e055c194d864f2dd97b17679ba9596baa`. This checkpoint changes only this report. Release APK sizes and checksums remain those in M0.

Tested the full seed with CPython 3.15 and its Zstd implementation. The experiment streamed 128 KiB chunks and capped the Zstd compression and decompression window at 8 MiB. All four candidates decoded to 49,819,648 bytes with SHA-256 `fbbc3032d4a1ad8c8ebb473aa223ba5412d7ef52a19a5c7582b190b668a8c7ff`, identical to the decompressed gzip. The timing observed on this host includes hashing and overlapped other audit work.

| Seed archive | Bytes | SHA-256 |
| --- | ---: | --- |
| Bundled gzip | 20,189,135 | `349f511fa18a92cf81df5a45361fb624b48a00718304ea40a23c02030c99b667` |
| Zstd level 3 | 18,784,081 | `3ea2ebea191499be878aa44857e7d20a2afadc68d157493ad1572cedfd99f9b3` |
| Zstd level 9 | 13,804,240 | `5a69e4ba4600bc9c844da4008ae44dc196833c7ddbccc63800a826c0d1f1b866` |
| Zstd level 15 | 12,482,938 | `259c98b07290c31cce7bb6170c8fd062b56875fda1e13509874b5fb4b1cf271b` |
| Zstd level 19 | 11,550,169 | `993c224fd2e38a8f6d023c0028d1102788b98bbe09801e6d292763854cbf9be5` |

- Level 19 reduced the raw seed by 8,638,966 bytes. The shipping gzip entry occupies 20,005,567 bytes in the baseline APK. The level 19 file occupied 11,466,888 bytes in an independent raw DEFLATE trial. Android packaging and the extra decoder may change the APK delta.
- Five host recovery checks passed. Truncated and corrupted frames left no installed file on fresh initialization and preserved an existing target. A subsequent offline retry streamed and validated the complete file, flushed it, and used a same-directory atomic replacement. Files were treated as opaque bytes throughout.
- The Dart installer currently reads the full compressed asset via `AssetBundle.load`, decodes the full gzip payload, and deletes an old target before renaming a replacement. A production candidate needs streaming Android asset input, checksum validation before atomic publication, and tests for interruption and prior user progress. The host prototype exercises file replacement only. Actual SQLite migration and progress-recovery tests execute SQL writes and are blocked by the task's database rule. No Android startup or memory measurement was available.

The APK continues to bundle the existing gzip. Local logs and scripts are in `lexicon-realms-apk-evidence`. Next is the mask decode and bundled audio, font, and ONNX audit.
