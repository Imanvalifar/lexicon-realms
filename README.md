# Lexicon Realms: English Odyssey

A production-grade, offline-first English-learning RPG built with **Flutter**, **Flame**, and **Clean Architecture**. Learners journey through four fantasy realms and 24 stages, mastering **482 CEFR-graded words (A1–B2)** and **99 grammar sentences** through four distinct arcade mini-games plus a **Smart SRS Review Dojo** — powered by **SM-2 spaced repetition**, active recall, dual coding, bilingual (EN/FA) scaffolding, immediate corrective feedback, adaptive difficulty, and a full progression/gamification loop.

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
10. [Testing & Quality](#testing--quality)
11. [Troubleshooting](#troubleshooting)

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

Four Flame mini-games map to four realms, plus a review mode selector:

| Realm | Mini-game | Mechanic | Challenge types |
| --- | --- | --- | --- |
| **Whispering Woods** | **Word Catcher** | Drag/move the catcher to collide with floating word bubbles matching the target | Receptive recognition, synonym/antonym, Persian→English |
| **Crystal Forge** | **Spell Forge** | Drag letter crystals onto the anvil in order to spell the target word | Spelling, collocation completion |
| **Skyward Ruins** | **Rune Bridge** | Place word runes in the correct sequence so the hero can cross the bridge | Syntax / word ordering, cloze grammar |
| **Citadel of Babel** | **Boss Battle** | Answer 2×2 rune choices to cast spells at the Babel Titan before the turn timer / hearts run out | Grammar cloze, definition, synonym, collocation |

**Smart SRS Review Dojo** pulls due cards from `SrsCubit` and lets the learner review them in Word Catcher, Spell Forge, or Boss Battle mode, with priority sampling of overdue words.

### Bundled offline assets

- `assets/database/vocabulary_seed.sqlite.gz` — Openjam offline dictionary snapshot (dataset v0.8.9: **20,962 words**, **36,085 senses** with Persian translations, 20,950 IPA/audio entries, 35 categories, 151 expressions, plus 482 curated game words linked to their dictionary senses). Extracted to app storage on first launch — works 100% offline. Audio MP3s are never bundled; they are cached on demand (40 MB LRU) with offline TTS fallback.
- `assets/data/vocabulary.json` — 482 curated game words with IPA, POS, CEFR level, category, emoji, EN/FA definitions, EN/FA examples, synonyms, antonyms, collocations.
- `assets/data/grammar.json` — 99 grammar sentences, 33 cloze items.
- `assets/data/campaign.json` — 4 realms, 24 stages.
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
    ├── settings/              # SettingsCubit + SettingsDialog
    ├── session/               # domain (ChallengeFactory, strategies, difficulty, config)
    │                          # / presentation (GameSessionBloc, HUD, pages, launcher)
    ├── games/                 # Flame worlds (shared + 4 mini-games)
    └── home/                  # RootShellPage + Journey / Realms / Lexicon / Trophies tabs
```

**Key architectural rules:**
- Domain entities are pure Dart — zero Flutter/widget dependencies.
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
- Flutter 3.47.7 (stable) / Dart 3.13.5 (or compatible)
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

**Playing on a phone:** the game uses a landscape `1280 × 720` virtual stage scaled uniformly with `FittedBox`, so rotate your phone to landscape for the intended full-screen experience. Touch drags (Word Catcher, Spell Forge, Rune Bridge) are converted through the Flame camera so they stay accurate at any scale; keyboard shortcuts (`←/→`, `A–Z`, `Backspace`, `Esc/P`) work on desktop.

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
