# First-play vocabulary • private feasibility checkpoint

Source is e26c25bf6e2c60a5cec1478a974d2c32bee5930a, including first visits and wardrobe. No Learning work was used. This checkpoint changes no runtime, deployment, native asset or build process. Run `python3 -B tool/probe_web_starter.py` with Python 3.11+ and SQLite serialization enabled. It calls the existing web seed builder in a separate process invocation of the probe, using a temporary output path. It never writes a player database.

## What the first game needs

1. Web startup opens the delayed Drift database. The first query in lib/app/di/platform_database_web.dart starts initialization. On a fresh browser, web/flutter_bootstrap.js currently requests and inflates the entire seed.
2. Home depends on CurriculumCubit. LoadCurriculumUseCase awaits getWords before the remaining curriculum assets. CurriculumRepositoryImpl routes this to getGameWordItems. The session independently awaits that same curriculum through GameSessionBloc._onStarted. Preloading campaign.json alone leaves both waits intact.
3. session_launcher.dart adds the user's placement level to the stage's levels. Scope the starter to a genuinely new guest taking the A1 path, no review or existing mastery. The first stage wildpaw_isle_1 is Pawprint Shore, Orchard Rush, A1 Animals, goal 5, four hearts. VocabularyQuestionSource selects up to 400 entries by level and category in frequency order, widening below 12. GameQuestionGenerator uses distinct candidates and can stop short of the requested 19. Keep the actual 16, including the non-curated entry “team”. Cutting to 12 would change the game. The settings, profile, guides and campaign remain authoritative.
4. PlayerProgressRepositoryImpl needs game_sessions, answer_history and learning_progress. The first two writes can be outstanding during a download. Web profile and rewards use a separate preferences store. Do not swap an open database file, reset the guest, replay completed answers or turn a failing download into an empty database.

## Local result

The probe projected the existing generated compact seed to the actual A1 query, kept its schema and marked the result incomplete. It compared the ordered pool and every dependent row with the full copy. It verified the original English and Persian data, pronunciations, categories, forms and curated records. The script wrapper is measured in memory only.

| Metric | Full | A1 first stage |
|---|---:|---:|
| Words | 4,602 | 16 |
| SQLite bytes | 13,058,048 | 299,008 |
| Gzip bytes | 5,319,420 | 33,731 |
| JS bytes | 7,092,593 | 45,009 |
| Gzip of JS, level 6 | 5,343,654 | 33,540 |

This removes 99.37% of the initial dictionary transfer in the experiment. It does not measure app speed. The full offline download is still needed. Raw SQLite SHA-256 was cadbb4a9aaa246a7dece65c5a4cb42e1f70514229070df76a180019531413ca7. Compression and wrapper digests may vary by toolchain. Pin each manifest to the actual release bytes.

The probe rejected a changed script against its original hash. It injected an exception after a partial dictionary copy, confirmed rollback, retried and checked both directions of all dictionary tables against the full database. A session, answer, saved word and learning record survived both operations. SQLite integrity and foreign keys passed. This was local SQLite with an attached file and synthetic progress. It does not establish browser worker file access, crash durability, Dart question generation, exact rendered gameplay or storage eviction behavior.

## Next integration decision

- Use the existing game, tutorials and generators. For fresh A1 only, supply the small verified database through the existing initializer and let normal queries run against it. Keep the starter isolated from the long-lived database until rollback compatibility is proven. Check a persistent pending-install marker at every open, including a browser restart. Never identify a starter as complete by the presence of one word. Existing complete databases bypass both downloads. Gate non-A1 placement, broader levels, dictionary search, review and cloud merges until their required data is present. Invalidate curriculum caches and refresh dependent UI after promotion without replacing a running question queue.
- First prove a restartable, same-origin Drift worker import. Do not assume a JS Blob URL is attachable as a SQLite path. Stage the full verified seed in worker-accessible storage, reusing the table boundary of AppDatabase.replaceDictionaryFrom. Serialize concurrent tabs, check free space, version, expected hashes, schema and foreign keys, then commit dictionary changes and the ready marker atomically. Never replace user tables or other app metadata. Preserve progress made while downloading through restart and rollback. Prove the previous build can still read newly earned progress before permitting any release. A separate starter store needs an idempotent handoff of its records and a retained recovery copy until verified.
- Build a release manifest of exact SHA-256 paths for the starter, complete seed and independent fixed-size pieces of the existing compressed seed. Prefer same-origin verified script transport to avoid download-manager interception. Start remaining pieces at low priority after first usable interaction and retain only verified pieces. Resume missing hashes on reconnect or manual retry. Check assembled digest before decompression and raw digest before import. On failure keep the starter playable, report actual saved bytes, provide retry and never claim complete offline access prematurely.
- Use immutable caching only at paths that include the actual content digest, such as /objects/<sha256>/part.js. Verify delivered bytes before caching. Keep index, worker update URL, release metadata and mutable aliases revalidated. Existing query parameters alone cannot guarantee immutable origin contents. Retain a verified previous generation for rollback. Test update, interrupted upgrade, eviction, mixed-version assets and offline revisit. Preserve exact staged and approved artifact checks. No cache or server policy was changed.

## Remaining acceptance

- Phase 2 check 1 is partial at the data layer. Full download resumption and real simultaneous guest play are pending. The other three checks remain open.
- Check 2 needs implemented immutable resource paths, browser cache behavior, update and rollback tests. Local SQL rollback is separate evidence.
- Check 3 needs the pinned Flutter release, real entry, mobile and wide cold/warm, EN/FA, interrupted offline/reconnect, shared 2 Mbps / 150 ms and 512 Kbps / 300 ms across workers as well as the page. Capture useful controls, first answered game, full dataset ready, bytes, CPU/compile and recovery time. The manager's live JS and Chromium WASM alone total roughly 3.78 MB. Their ideal transfer floors are 15.1 s and 59.1 s respectively. At 2 Mbps the 2.5 s and 5 s budgets allow 625 KB and 1.25 MB before latency. A seed split alone cannot meet them. Investigate a genuinely interactive lightweight entry only after the first-play path is verified.
- Check 4 and original live check 9 require actual Iranian ISP routes with VPN on and off, recorded host, latency and owner-approved delivery. No new live measurements or guarantees. No production action. The manager handles builds and dev verification. Only the owner can approve the exact artifact.
