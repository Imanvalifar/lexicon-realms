# Lexicon Realms: English Odyssey

A production-grade, offline-first English-learning RPG built with **Flutter**, **Flame**, and **Clean Architecture**. Learners journey through 24 maps and 240 stages, mastering **482 CEFR-graded words (A1–B2)** and **99 grammar sentences** through six arcade games plus a **Smart SRS Review Dojo** — powered by **SM-2 spaced repetition**, active recall, dual coding, bilingual (EN/FA) scaffolding, immediate corrective feedback, adaptive difficulty, and a full progression/gamification loop.

---

## Table of Contents

1. [Pedagogy & Learning Design](#pedagogy--learning-design)
2. [Game Modes & Content](#game-modes--content)
3. [Architecture](#architecture)
4. [SOLID Principles](#solid-principles)
5. [Design Patterns](#design-patterns)
6. [Project Structure](#project-structure)
7. [Getting Started](#getting-started)
8. [Building & Running](#building--running)
9. [Content Generation](#content-generation)
10. [In-App Billing](#in-app-billing)
11. [Cloud Account & Sync](#cloud-account--sync-optional-arianet-baas)
12. [Testing & Quality](#testing--quality)
13. [Troubleshooting](#troubleshooting)

---

## Pedagogy & Learning Design

The design is grounded in second-language-acquisition research and translated into concrete mechanics:

| Principle | Implementation |
| --- | --- |
| **CEFR-graded input (A1 → B2)** | 482 words split across A1 (140), A2 (125), B1 (114), B2 (103); 99 grammar sentences; 33 cloze items. Campaign stages ramp through CEFR bands. |
| **Spaced repetition (SM-2)** | `Sm2ReviewScheduler` maintains per-word `easeFactor` (initial `2.5`, floor `1.3`), `repetitions`, `intervalDays`, `mastery`. Quality `q < 3` resets reps and increments lapses; `q >= 3` schedules `1d → 6d → round(prev * EF)`. Session answers map to `q = 5` (combo ≥ 3), `4` (correct), or `1` (wrong). |
| **Active recall** | Every challenge requires retrieval (recognition, spelling, ordering, syntax, collocation, synonym/antonym, cloze, Persian translation) rather than passive reading. |
| **Dual coding** | Emoji + English word + IPA + Persian gloss + TTS audio + example sentence, so each item is encoded through multiple channels. |
| **Bilingual scaffolding (toggleable)** | English definitions plus Persian `translationFa` glosses and Persian grammar tips; toggleable in Settings (`persianHintsEnabled`). |
| **Immediate corrective feedback** | Every answer reveals correctness, the right answer, an English explanation, an optional Persian explanation, and a TTS replay button before advancing. |
| **Flow-state adaptive difficulty** | `FlowDifficultyStrategy` adapts speed multiplier (`0.78–1.5`), option cap (`5–6`), and turn seconds (`24–30`) from recent performance. |
| **Gamification loop** | XP, levels, 7 rank titles, streaks, coins, stars, 12 achievements, 3 daily quests, hint system, and SRS mastery tracking. |

### SM-2 scheduling details

```
EF' = max(1.3, EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)))
if q < 3:  repetitions = 0; intervalDays = 1; lapses += 1
else:      repetitions += 1
           repetitions == 1 → intervalDays = 1
           repetitions == 2 → intervalDays = 6
           repetitions >= 3 → intervalDays = round(prevInterval * EF')
```

---

## Game Modes & Content

### First-launch start flow

New players enter a five-step, fully animated onboarding flow (`lib/features/onboarding/`) instead of the old single world chooser:

1. **Languages** — choose a mother tongue and a language to learn. Flags are hand-drawn for consistent rendering on Android, Windows and web. Persian → English is the only fully available path today and is preselected by default; every other language is visible with a clear **Coming soon** badge and cannot be selected.
2. **World** — pick **Knight's Citadel** (adults & teens) or **Animal Kingdom** (kids & young explorers), each with a full description, feature list and live hero preview. Choosing a world applies its signature palette.
3. **Hero** — type a name (or roll an idea) and choose any of the eight characters in the selected world. The active character card and preview stay in sync with the entered name. **Every character is free**; only outfits and gear are purchasable in the Armory.
4. **Placement** — take the 10-question CEFR exam to reveal a level, or skip and start at A1. The exam can be retaken later from Settings.
5. **Account** — create an account, sign in, or continue as a guest. Both the exam and the account step are skippable.

Every step uses a two-column layout, including on phones, and scales to fit the viewport instead of scrolling; a scroll fallback only appears on extremely short viewports. Every choice (language, world, onboarding step, name, hero) is persisted, so an interrupted first launch resumes on the same step. Legacy saves that already picked a world skip onboarding automatically, and the app now honours the saved Persian locale instead of resetting to English on each launch.

### Illustrated campaign map

See [Living background coverage](docs/living-background-coverage.md) for all 60 artwork profiles, scene selection, motion settings and Chrome performance checks.

Each of the 24 islands has three dedicated landscape panels and a matching Home painting in each world. The order in `MapArtStyle.landmarks` runs from the boss down to the starting shore. The game draws one route for both the markers and the equipped hero. Tap the island name to return to the hero, or tap the hero to open the stage preview.

Original AVIF textures now move through registered wind, water and lighting masks. Wider displays reveal shared terrain at the same scale as the banks. Choose Automatic, Low, Medium, High or Ultra in Settings. Device motion preferences take priority.

The 492 × 1024 AVIF panels have an overlapping lower edge. Keep the middle clear for the trail and preserve the lower 160 pixels of transparency when replacing a panel. Maps, game backgrounds and atlas thumbnails use the same AVIF loader. Native builds use the decode-only dav1d profile pinned in the manifest. The build hook downloads and verifies the platform library on the first build. Web builds use the browser's AVIF decoder and transfer the decoded bitmap to Flutter. The six platform sprites cover locked, cleared and occupied stages in both worlds. Run `flutter test test/widget/map_scenery_test.dart test/widget/treasure_map_test.dart` after changing the route, art or camera.

### Arcade games

The campaign mixes three Flutter playfields with three Flame worlds.

| Game | How to play |
| --- | --- |
| **Orchard Rush** | Pick the matching fruit by swiping or tapping. Collect a star first for 40 bonus points. Kids get a second try. |
| **Prism Putt** | Aim a marble at the word pocket. Bank shots earn 30 extra points and a star earns 20. Kids get a full preview, wider pockets and a second try. |
| **Treasure Quest** | Lead your character through gems to the matching chest. Backtrack to undo, or tap a chest directly. Adults navigate rocks. |
| **Spell Forge** | Tap, trace or type a word. Finish without hints or undo for 35 extra points. |
| **Rune Bridge** | Tap or trace words to build a sentence. A clean crossing earns 35 extra points. Kids get a cue after a slip. |
| **Boss Battle** | Tap the star when its ring turns gold, then answer correctly for 50 extra points. Adults have one attempt. In the kids’ world, the timer offers help. |

**Smart SRS Review Dojo** pulls due cards from `SrsCubit` and lets the learner review them in Orchard Rush, Spell Forge, or Boss Battle mode, with priority sampling of overdue words.

### Bundled offline assets

- `assets/database/vocabulary_seed.sqlite.gz` — Openjam offline dictionary snapshot (dataset v0.8.9: **20,962 words**, **36,085 senses** with Persian translations, 20,950 IPA/audio entries, 35 categories, 151 expressions, plus 482 curated game words linked to their dictionary senses). Extracted to app storage on first launch — works 100% offline. Audio MP3s are never bundled; they are cached on demand (40 MB LRU) with offline TTS fallback.
- `assets/data/vocabulary.json` — 482 curated game words with IPA, POS, CEFR level, category, emoji, EN/FA definitions, EN/FA examples, synonyms, antonyms, collocations.
- `assets/data/grammar.json` — 99 grammar sentences, 33 cloze items.
- `assets/data/campaign.json` — 24 islands, 240 stages.
- `assets/audio/sfx/*.wav` — 12 synthesized SFX (`tap`, `pop`, `correct`, `wrong`, `coin`, `level_up`, `spell_cast`, `boss_hit`, `forge`, `bridge`, `victory`, `defeat`).
- `assets/audio/music/ambient_loop.wav` — 16-second crossfaded ambient loop.
- Fonts: `Fredoka` (display), `Nunito` (body).

### Interactive Story Reader

Accessible from the Journey dashboard ("Stories / داستان‌ها"). Built as a reusable, provider-agnostic feature (`lib/features/story_reader/`):

- **No bundled story data:** the APK contains **zero** pre-packed stories, story catalog files or narration MP3s. Users browse the **Online Stories** tab (live catalog from official `global-asp/lida-source` and `global-asp/sbc-source` GitHub repositories) and explicitly download stories.
- **Downloaded & persisted locally:** downloaded story text, lemma-mapped tokens and metadata are stored in SQLite (`reader_stories`, `reader_sections`); optional narration MP3 downloads are saved to app storage (`story_audio/`). They appear in the **Downloaded** tab and work offline across restarts. Users can delete individual downloads or wipe all downloaded stories with one tap (vocabulary knowledge is preserved).
- **Tokenization & rendering:** `StoryTokenizer` produces individually tappable `TextSpan` tokens whose concatenation equals the exact original text (punctuation, spacing, sentence and paragraph boundaries preserved). Only sections containing a changed lemma or spoken word rebuild (`buildWhen` on per-section version counters), and scroll position is preserved.
- **Lemma mapping:** `StoryLemmaResolver` uses Openjam `word_forms` inflections and exact `words.english` lemmas (`went → go`, `children → child`), explicit possessive/contraction rules, and `expressions` multiword matching. No blind stemming; unresolved words stay unlinked. Multi-candidate forms (`better → good/well`) expose alternative lemma chips.
- **Knowledge model:** explicit `ReaderWordStatus` (`unknown`, `learning`, `known`, `ignored`) stored per canonical `words.id` in `reader_word_knowledge` and merged with `learning_progress`. Self-reviews feed SM-2 `learning_progress` via `PlayerProgressRepository`. Colors come from `StoryReaderTheme` (`ThemeExtension`).
- **Audio & word timings:** downloaded narration MP3s play offline from local files (`DeviceFileSource`); remote audio streams only when online; failures never affect reading (non-blocking message + offline device TTS fallback). Word-level playback highlighting runs **only** when verified forced-alignment timings exist (never duration-ratio estimates).
- **Licenses & attribution:** per-story Creative Commons licenses read from official Markdown metadata; attribution credits and license/source URLs are displayed in the library and in every story footer. (Non-commercial / share-alike story licenses are shown as-is and never redistributed inside the app binary.)

Developer build-time forced alignment pipeline (optional, outputs outside `assets/`):

```bash
pip install "faster-whisper>=1.2" "av<16"
python tool/build_stories.py --model base.en     # writes manifest/audio to tool/.story_cache/
python tool/align_story_audio.py --model base.en # verified word timings (separate JSON)
# Optional manual corrections: tool/story_alignment_overrides.json
```


No network connection is required at runtime.

---

## Architecture

Feature-first **Clean Architecture**, strict layering, and a single composition root.

```
lib/
├── app/                       # Composition root, theme, router, DI
│   ├── di/service_locator.dart    # GetIt — ONLY place wiring happens
│   ├── router/app_router.dart
│   ├── theme/                     # AppColors, AppTheme, ModeVisuals
│   └── app.dart, bootstrap.dart, main.dart
├── core/                      # Cross-cutting concerns
│   ├── constants/             # AppConstants (storage keys, XP math, virtual resolution)
│   ├── error/                 # Failure sealed hierarchy
│   ├── result/                # Result<T> sealed type (Success / ErrorResult)
│   ├── services/              # StorageService, AudioService, SpeechService (+ impls)
│   ├── utils/                 # AppLogger, AppBlocObserver, PersianText
│   └── widgets/               # JuicyButton, GlassCard, AmbientBackground, XpProgressBar
└── features/
    ├── curriculum/            # domain / data / presentation (CurriculumCubit)
    ├── srs/                   # domain (Sm2ReviewScheduler) / data / presentation (SrsCubit)
    ├── progression/           # domain (ProgressionDomainService, StageUnlockPolicy)
    │                          # / data / presentation (ProgressionBloc)
    ├── settings/              # SettingsCubit + SettingsDrawer
    ├── session/               # domain (ChallengeFactory, strategies, difficulty, config)
    │                          # / presentation (GameSessionBloc, HUD, pages, launcher)
    ├── games/                 # Flutter and Flame games with shared layouts
    └── home/                  # RootShellPage + Journey / Realms / Lexicon / Trophies tabs
```

**Key architectural rules:**
- Domain code keeps feature rules independent of widgets, SQL, and network clients. Data sources translate external records into domain values.
- Keep a screen's navigation and state wiring in the screen. Put self-contained UI in feature widgets with explicit inputs and callbacks.
- Use enums for closed sets and named constants for shared identifiers. Keep serialized values explicit so a rename does not change saved data.
- Layers communicate through repository interfaces and `Result<T>` (no exceptions thrown across boundaries).
- State management is BLoC/Cubit; `GetIt` is used only at the composition root and for BLoC factory params (`sl<GameSessionBloc>(param1: config)`).
- Fixed virtual game resolution `1280 × 720` via `CameraComponent.withFixedResolution(width: 1280, height: 720)`; HUD and Flame world share one `FittedBox` around a `SizedBox(width: 1280, height: 720)` so there is zero coordinate drift across devices.

---

## SOLID Principles

- **Single Responsibility** — `GameSessionBloc` owns rules/score/hearts/FSM; Flame worlds own rendering/input/physics; `Sm2ReviewScheduler` owns interval math; `ProgressionDomainService` owns rewards; `StageUnlockPolicy` owns unlock rules.
- **Open/Closed** — new challenge modes are added via `ChallengeStrategy` implementations registered in `ChallengeFactory` without modifying existing strategies.
- **Liskov Substitution** — test fakes cleanly substitute `StorageService`, `AudioService`, `SpeechService`, `ReviewScheduler`, and `DifficultyStrategy`.
- **Interface Segregation** — narrow service and repository contracts; no fat interfaces.
- **Dependency Inversion** — domain services depend on constructor-injected interfaces; concrete implementations are wired only in `service_locator.dart`.

---

## Design Patterns

| Pattern | Where |
| --- | --- |
| **Strategy** | `ChallengeStrategy` (4 challenge generators), `DifficultyStrategy` (`FlowDifficultyStrategy`) |
| **Factory** | `ChallengeFactory`, JSON model `fromJson` factories |
| **Repository** | Curriculum, SRS, Progression repositories |
| **Use Case / Interactor** | `LoadCurriculumUseCase`, `ReviewBatchUseCase`, `GetDueCardsUseCase` |
| **Finite State Machine** | `SessionPhase` (`loading → countdown → playing ⇄ feedback ⇄ paused → won/lost`) in `GameSessionBloc` |
| **Object Pool** | `ParticlePoolComponent` with 360 preallocated particles |
| **Adapter** | `ReviewCardModel`, `PlayerProfileModel`, curriculum JSON models |
| **Cache-aside** | `CurriculumLocalDataSourceImpl` caches parsed JSON asset data in memory |

---

## Getting Started

**Requirements**
- Flutter 3.50.4 (stable) / Dart 3.13.5 (or compatible)
- Android SDK 35+ (compileSdk from `flutter.compileSdkVersion`), Java 17+
- For Windows desktop builds: NuGet on PATH (`flutter_tts` Windows plugin)

```bash
flutter pub get
flutter run
```

---

## Building & Running

```bash
# Analyze & test
flutter analyze
flutter test

# Android (debug APK)
flutter build apk --debug
flutter run -d <device-id>

# Android (release APK / App Bundle)
flutter build apk --release
flutter build appbundle --release

# Windows desktop
flutter build windows
```

**Prism Putt controls** — Drag toward a pocket and release. Return to the ball to cancel. A missed shot resets without costing a heart. Tap a label or use keys 1–4 to line up an assisted shot, then use Roll or Enter. Arrow keys fine-tune manual aim. Assisted shots and hints earn base points only.

**Phone controls** support portrait and landscape. In Orchard Rush, use the slow-motion button to give the fruit a longer flight. Reduced motion keeps the targets still. On a keyboard, keys 1–4 select fruit in reading order from the left.

---

## Content Generation

The offline datasets and audio are reproducible from the scripts in `tool/`:

```bash
python tool/vocab_a1_a2.py
python tool/vocab_b1_b2.py
python tool/grammar_data.py
python tool/build_curriculum.py     # writes vocabulary.json, grammar.json, campaign.json
python tool/build_audio.py          # synthesizes SFX + ambient loop WAVs
```

### Openjam dictionary seed & online sync

The app is **local-first**: runtime reads hit SQLite first and only fall back to the Openjam REST API for missing words. Bulk dataset updates download the JSON exports listed in `/v1/bulk/manifest` (hosted on GitHub, independent of Cloudflare D1 quota) and atomically swap the local database while preserving player progress, favorites and reports.

```bash
python tool/build_openjam_database.py   # rebuild the gzipped SQLite seed from Openjam GitHub exports
python tool/update_openjam_seed.py      # clear cached JSON exports and force-refresh the seed
dart run tool/verify_openjam_live.dart  # live-check /v1/meta, /v1/bulk/manifest, D1 endpoints and audio CDN
```

---

## In-App Billing

Provider-agnostic billing built on Clean Architecture. The app depends only on domain contracts, so switching payment providers later requires replacing an adapter rather than rewriting UI or gameplay.

| Layer | Component | Responsibility |
| --- | --- | --- |
| Domain | `BillingRepository`, `PurchaseVerifier`, `RedeemCodeCodec`, `BillingCatalog` | Provider-neutral contracts, SKU catalog, entitlements |
| Data | `CafeBazaarMethodChannelDataSource`, `PlatformPurchaseVerifier`, `HmacRedeemCodeCodec`, `EntitlementStore` | Platform bridge, `SHA1withRSA` verification, HMAC gift codes, idempotent persistence |
| Native | `CafeBazaarBillingPlugin` (Kotlin) | Thin `MethodChannel` wrapper over official `Poolakey 2.3.0` (CafeBazaar IAB v3) |
| Presentation | `BillingCubit`, `StorePage`, `RedeemCodeDialog` | Store UI, restore, gift-code activation |

### CafeBazaar panel setup

- App package: `com.lexiconrealms.lexicon_realms` (must match the uploaded signed AAB certificate).
- Create and publish these products under **Products/Services** (prices in IR Rials):
  - `premium_lifetime` — non-consumable, grants `premium_lifetime` entitlement.
  - `gem_pack_50` — consumable, grants 50 gems.
  - `coin_pack_500` — consumable, grants 500 coins.
- The RSA public key from the CafeBazaar **In-App Billing** tab (`RSA Key For Inside Payment.txt`) is embedded XOR-obfuscated in `BillingConfig` and passed to Poolakey's `SecurityCheck.Enable`. CafeBazaar signs purchase JSON with `SHA1withRSA`.
- `MainActivity` extends `FlutterFragmentActivity` (AppCompat themes in `res/values*/styles.xml`) because Poolakey 2.x launches Bazaar checkout through the Android Activity Result API.
- ProGuard keeps `com.android.vending.billing.**` and `ir.cafebazaar.poolakey.**` in release builds.

### Gift / redeem codes

Offline HMAC-SHA256 signed codes use the 32-byte key from `Redeme Code Key.txt` (also XOR-obfuscated in `BillingConfig`). Format: `LR1.<base64url(payload)>.<base64url(hmac)>`.

```bash
python tool/generate_redeem_code.py --id ORDER-001 --entitlement premium_lifetime
python tool/generate_redeem_code.py --count 5 --expires-days 30
```

Codes are single-use per device (tracked by code ID in `EntitlementStore`) and support optional expiry.

### Security and migration notes

- `EntitlementStore` records an installation ID, processed purchase tokens, used code IDs, and pending consumables. Consumables are persisted before consumption so a crash between Bazaar consumption and local reward granting is recovered on the next launch without double-granting. Writes roll back in memory if persistence fails, and malformed fields are ignored individually.
- Recovery distinguishes "already consumed" from "still owned" by re-querying Bazaar ownership when a consume call fails, so a crash in the consume/commit window never strands a reward.
- If Bazaar disconnects during a purchase or restore, `BillingCubit` reconnects once and keeps the error notice visible; the store page disables Buy/Restore until billing is ready while gift-code activation stays available offline.
- On-device RSA checks are the practical limit of an offline-first app. CafeBazaar's security guidance recommends moving verification to a server using `https://pardakht.cafebazaar.ir/devapi/v2/api/validate/<package>/inapp/<product_id>/purchases/<purchase_token>/` (OAuth 2.0). To migrate, replace `PurchaseVerifier` with an HTTP implementation; no domain or UI code changes are required.
- To add Myket or Google Play, implement `BillingPlatformDataSource` and `PurchaseVerifier` for that store and switch the DI registrations in `service_locator.dart`.

## Cloud Account & Sync (optional, Arianet BaaS)

The game stays fully offline-first and **guest mode is the default**. SQLite and SharedPreferences remain the single source of truth; Arianet PostgreSQL stores only account data and cloud backups of user progress. Signing in is voluntary, and signing out never touches local data.

| Layer | Component | Responsibility |
| --- | --- | --- |
| Domain | `CloudAuthRepository`, `CloudSyncRepository`, `LocalSyncSource`, `CloudDoc`/`CloudSession`/`SyncReport` | Provider-neutral contracts for auth and sync |
| Data | `ArianetApiClient`, `CloudAuthRepositoryImpl`, `CloudSyncRepositoryImpl`, `SyncMerger`, `LocalSyncSourceImpl`, `SyncStateStore`, `SecureTokenStore` | REST/Auth calls (`/auth/v1`, `/rest/v1`), versioned sync, per-domain merge rules, secure session storage |
| Presentation | `CloudCubit`, `CloudAccountSection` (profile sheet), `AuthPage`, `ChangePasswordDialog` | Guest/signed-in status, sign in / sign up / reset, sync now, last sync time, sign out |

### Cloud schema

`docs/arianet/schema.sql` (paste into the Arianet project's SQL Editor once; idempotent):

- `public.profiles` — one row per `auth.users` user (`display_name`, timestamps), auto-created by trigger.
- `public.user_documents` — one row per user and document (`doc_key` ∈ `profile`, `srs`, `vocabulary`, `reader`, `settings`; `payload jsonb`; `version bigint`; `client_id`; `updated_at`), primary key `(user_id, doc_key)`.
- RLS is enabled on both tables with owner-only policies (`auth.uid() = user_id`); `anon` has no grants.
- `version` provides optimistic concurrency; `updated_at` is maintained by trigger.

### Sync engine

- **Changed documents only**: each document is hashed (canonical JSON → SHA-256) and compared with the last synced hash stored in `cloud_sync_state_v1`; unchanged documents are neither uploaded nor downloaded.
- **Idempotent & resumable**: documents are synced one at a time; a document is marked synced only after the server confirms. A failed or interrupted sync leaves local data untouched and resumes from the last successful document. Inserts use `POST` with `version = 1`; updates use `PATCH` filtered by `version=eq.<expected>` so a concurrent write returns zero rows and the engine refetches, merges and retries (bounded).
- **Merge instead of blind overwrite**: `SyncMerger` merges conflicting documents per domain — profile keeps the further-progressed side as base and unions achievements/words/stages (max stars/scores/counters); SRS keeps the most recent review per word; vocabulary/reader union keys and max counters (newest note / override wins); settings OR progress flags and keep device preferences for an existing local player.
- **Auth resilience**: access tokens are refreshed on expiry and once on `401`; refresh tokens rotate on every use. `503 project_resuming` (Free plan idle wake-up) is retried once after 5 s.
- **Background sync**: `CloudCubit.scheduleAutoSync()` debounces 12 s after a completed game session; manual **Sync now** is always available. Gameplay never waits for the network.

### Setup

1. `docs/arianet/schema.sql` and `docs/arianet/notifications.sql` are **already applied** to the live project (`iwxyk92qjitkgz65rv3u`) via the management API; they can also be run in the SQL Editor on a fresh project.
2. Configure Auth email delivery using **`docs/arianet/email-setup.md`**: app name is `✨ قلمرو واژگان ✨`, configure custom SMTP for sender name and inbox deliverability (the shared Arianet mailer lands in spam), set **Site URL** to a real page (the project root returns 404 for email links), and put `{{ .Token }}` in the sign-up confirmation template so the app's 6-digit code entry works. Keep sign-ups open.
3. Endpoint and Anon Key live in `lib/features/cloud/data/config/cloud_config.dart`. Only the **Anon Key** ships in the app — never the Service/Secret Key.
4. Verify the project: `dart run tool/verify_arianet.dart --signup` (requires the schema and email confirmation off; for the default confirmation-on setup, test through the app's code entry and resend flow).

### Sign-in & sign-up methods
The single identifier field accepts an **email or an Iranian phone number** (`AuthIdentifier` normalizes `09xxxxxxxxx` → `+989xxxxxxxxx`). Both **Sign in** and **Sign up** offer **Password** and **One-time code (OTP)** modes:
- **Password:** `POST /auth/v1/token?grant_type=password` or `/auth/v1/signup` with either `email` or `phone` plus password.
- **OTP:** `POST /auth/v1/otp` (`create_user: true` for sign-up, `false` for sign-in) followed by `POST /auth/v1/verify` with `type: email` or `type: sms` and the 6-digit code.
- Confirmation/resend (`POST /auth/v1/resend`, `type: signup` or `sms`) and a 60-second countdown are handled in-app; `email_not_confirmed` / `phone_not_confirmed` offer resend + code entry.

### Login notifications (email + SMS)

After each successful sign-in, `CloudCubit` fires `LoginNotifier` → `POST /functions/v1/notify-login` in the background (never blocks auth or gameplay). The deployed Edge Function (`docs/arianet/functions/notify-login/index.ts`) dispatches **email and SMS together** through config-driven providers in `notification_providers` (SQL), logging each result in `notification_deliveries`. Built-in `platform_otp` fallback providers are enabled with zero credentials (Arianet Auth OTP → branded SMS + email); dedicated transactional providers at priority 100 take precedence when configured. Switching or adding a provider is a DB row + function secret change — no Flutter or function redeploy. Signed-in email accounts can add a confirmed phone number via **Settings → Cloud Sync → Add phone for SMS alerts** so SMS alerts can be delivered. See **`docs/arianet/notifications.md`**.

### Free plan limits (Arianet, verified)

1 project, 30 MB PostgreSQL, 200 monthly active auth users, 10 req/s, 20 GB ingress/month, egress unlimited, 50 auth emails/month, 10 SMS OTP/month. An idle project pauses after 7 days (data kept, first request wakes it) and a paused Free project is deleted after 30 days. Paid plans keep the same endpoint and keys.

## Testing & Quality

- `flutter analyze` → **No issues found!**
- `flutter test` → **89 tests passed**, covering:
  - SM-2 scheduler (intervals, EF, lapses, `Result.fold`)
  - `ProgressionDomainService` (level-up loops, streaks, daily rollover, quests, achievements, loss consolation)
  - `StageUnlockPolicy`
  - `ChallengeFactory` over the real 482-word curriculum (unique options, letter coverage, token permutation, SRS priority, deterministic seeding, difficulty bounds)
  - `GameSessionBloc` FSM with `bloc_test`
  - JSON persistence roundtrips and failure handling
  - Full app smoke test / navigation
  - Mounted `GameWidget` integration tests for all four Flame worlds

---

## Troubleshooting

**Android / Gradle artifact downloads fail behind a proxy**
Gradle reads proxy settings from `~/.gradle/gradle.properties` (`systemProp.http.proxyHost` / `proxyPort`, `https.proxyHost` / `proxyPort`). If the port is stale or the proxy is slow, update the port to the active local proxy, restart the daemon (`cd android && ./gradlew --stop`), and raise timeouts if needed:

```properties
systemProp.org.gradle.internal.http.connectionTimeout=180000
systemProp.org.gradle.internal.http.socketTimeout=600000
systemProp.org.gradle.internal.repository.max.retries=10
```

**Windows build: `nuget.exe not found. Please install it.`**
The `flutter_tts` Windows plugin requires NuGet. Install NuGet (e.g. via `choco install nuget.commandline` or download `nuget.exe` from nuget.org and put it on `PATH`), then rerun `flutter build windows`.

**Text-to-speech on MIUI / Android**
TTS depends on the device's installed English voice engine. If pronunciation is silent, install an English TTS voice in Android Settings → Additional settings → Text-to-speech, or disable TTS in the in-app Settings dialog. Audio and TTS services are fault-tolerant — a missing voice engine never interrupts gameplay.
