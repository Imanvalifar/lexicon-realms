# Guided visits and game practice

Select the compass on a screen, use the compass in Pause, or open **Settings → Guides & practice**. Tapping a first-visit tip opens that lesson. Its close button hides the tip. A tap elsewhere goes to the original control. Back moves one step. System Back or Escape leaves a lesson in progress. Skip ends it and the compass remains available. At the end of a game exercise, **Play now** starts the actual round only when entering from a game. Finishing in Settings or Pause returns to that screen.

## Coverage and reproduction

The app enters through `lib/main.dart` → `bootstrap` → `LexiconRealmsApp` → `_AppGate`. After the existing introduction, `RootShellPage` keeps Journey, Map, Library, Lexicon and Trophies in an indexed stack. A tab must be active before its tip is eligible. Most screens use local Material routes or sheets. The table names real widgets and openers rather than inventing URL paths.

There are 26 feature guides and six game guides with 71 steps in total. Every row has English and Persian text, a Citadel and Kingdom presentation, contextual replay and a Settings entry. Each numbered item below is one step. Exercises in a lesson affect only the sample. A Settings replay has no live target and uses a centred card. A contextual replay uses the screen that opened it.

The test references are files in `test/guides/`. **S** is `tour_test.dart`, **R** is `reading_test.dart`, **N** is `navigation_test.dart`, **A** is `accessibility_test.dart`, **G** is `practice_test.dart`. **P** is `guide_cubit_test.dart`. `registry_test.dart` checks both languages, icon availability in each world, unique wire IDs and every `GameMode`. The capture driver writes PNGs under `adult-en/` and `children-fa/` unless another folder is specified. Files named in the table are produced by the tests, outside source control.

### Journey, equipment and campaign

| Entry and readiness | Stable ID | What to do, in order | World details | Test and capture |
|---|---|---|---|---|
| `JourneyTab` after the profile and Continue Adventure stage are ready | `journey` | 1. Tap the hero and read player level. 2. Find upgrade cost and customization. 3. Compare companion level and XP and coin bonuses. 4. Continue or replay on the map. | Buddy invitation in Kingdom, rank and hero in Citadel | S, A, N, P / `first-visit.png`, `journey.png` |
| Profile avatar → `ProfileSheet` | `profile` | 1. Edit and confirm the display name. 2. Choose a hero already owned in this world. | Current roster and world art | S / `profile.png` |
| Landscape button → `BackdropPicker` | `scenery` | 1. Find available scenery. 2. Distinguish island locks from coin prices. | Current island art and ownership | S / `scenery.png` |
| Customize → `showCompanionArmorySheet` → `_CompanionArmorySheet` heroes or looks | `armory` | 1. Compare selection, recruitment and upgrades. 2. Find complete looks and individual slots. | Buddy and coin caution for children | S / `armory.png` |
| Any of the five individual gear tabs | `gear` | 1. Filter owned pieces, equip and remove. 2. Choose the free try-on button in a price exercise. | Kingdom toys, badges and wings use the existing slots. Copy distinguishes buddy gear. | S / `gear.png` |
| Tap a piece or a look → `FittingRoom` | `fitting` | 1. Toggle a sample hat and compare piece and set view. 2. Inspect bonus and cost before choosing a set. | Lyra and Rosalie hat or fox and Jubilee hat, rendered with `CompanionFigure.preview` | S / `fitting.png` |
| Map → `TreasureMapTab` with visible HUD | `map` | 1. Choose an open marker in the sample. 2. Check the previous stage star and find Atlas. | Current route and current marker, star or crown | S / `map.png` |
| Atlas control → `showTreasureAtlasSheet` → `_TreasureAtlasSheet` | `atlas` | 1. Revisit an open island and learn the all-stages star rule. | Active island in the current atlas | S / `atlas.png` |
| Stage marker → `showStagePreviewSheet` | `stage` | 1. Check the goal, hearts and available study words. 2. Start the displayed game and find practice in Pause. | Real authored mode and preview, including boss stages | S / `stage.png` |
| Results → `SessionResultPage` | `result` | 1. Inspect the real reward summary. 2. Choose a daily goal to see its progress. 3. Review errors when present and choose replay or the next stage. | Shared progression rules and automatic quest credit | N / `adult-en/result.png`, `adult-en/daily.png` |
| Trophies → `TrophiesTab` | `trophies` | 1. Find stars, accuracy and records. 2. Choose an achievement to work toward. | Current learner stats and world palette | S / `trophies.png` |

### Language, books and audio

| Entry and readiness | Stable ID | What to do, in order | World details | Test and capture |
|---|---|---|---|---|
| Lexicon → `LexiconBookTab` after curriculum load | `lexicon` | 1. Search or filter by level and learning status. 2. Find a category or word card and optionally hear “sun”. 3. Find due reviews. | Shared offline dictionary and pronunciation preference | S, R / `lexicon.png` |
| Due cards → `showSrsModePicker` | `review` | 1. Recall, reveal and rate a sample. 2. Pick one of the actual review games. | Same due queue and allowed modes | S / `review.png` |
| `LibraryTab` active shelf with content | `library` | 1. Search titles or authors and browse genres. 2. Open details, Continue or Downloads. | The existing catalog policy determines suitable books | R / `library.png` |
| Library Downloads filter | `downloads` | 1. Find available text, translation and audio. 2. Check saved files and understand removal. | Current eligible editions only | R / `downloads.png` |
| Cover → `DetailsPage` | `details` | 1. Choose reading, listening or a part. 2. Check available offline tracks. | Included and downloadable editions share availability rules | R / `details.png` |
| `StoryReaderPage` or `BookReaderPage` once text is ready | `reader` | 1. Tap a sample English word. 2. Add a bookmark and distinguish it from automatic resume. 3. Find headphones and reading settings. | The same reader bar handles approved editions in either world | R / `reader.png`, `adult-en/chapter.png` |
| Reader, details or player → `showBookmarks` after loading the list | `bookmarks` | 1. Identify the listening icon among sample reading and listening marks. 2. Learn what deleting one bookmark does. | Matching book and headphones icons | R / `bookmarks.png` |
| Tap a word → loaded `WordDetailSheet` | `word` | 1. Pronounce, save when available or mark Known. 2. Reveal and rate a sample word in Learn or Review. | Shared word status and age-appropriate icon | R / `word.png` |
| Listen or media navigation → `PlayerPage` at `/library/player` with part ready | `player` | 1. Play, pause and move between parts. 2. Practise pairing English then Persian. 3. Use the sleep timer, rate where available and repeat. 4. Minimise, stop or read along. | Real narration menu reflects edition and voice availability | R / `player.png`, `paired.png` |
| Minimise → `LibraryMiniPlayer` with an eligible title | `mini` | 1. Expand by title, pause or dismiss. | Existing child catalog checks remain in force | R / `mini.png` |
| Reading settings → `ReaderSettingsPage` when voices have loaded | `voices` | 1. Choose language and preview supported voices. 2. Check native availability. 3. Adjust reading size, pauses and speed. | English and Persian support varies by device | R / `voices.png` |

### Preferences and learner safety

| Entry and readiness | Stable ID | What to do, in order | World details | Test and capture |
|---|---|---|---|---|
| Gear button → `SettingsDrawer` | `settings` | 1. Find world, theme, motion and quality controls. 2. Find language, hints and speech. 3. Check offline vocabulary data. 4. Find replay and reset. | World changes keep the existing parental gate | S, A / `settings.png`, `center.png`, `replay.png` |
| Settings retake → `PlacementIntroPage` → question in `PlacementExamPage` | `placement` | 1. Answer for an appropriate difficulty. The initial onboarding exam already has its own introduction. | No lesson during first launch, loading or results | N / `adult-en/placement.png` |
| Profile → idle `CloudAccountSection` | `account` | 1. Compare guest play and optional sign-in. 2. Check sync state on a signed-in device. | Manual compass only, with guest or signed-in anchors when present | S / `account.png` |
| Store → `StorePage` after provider activity | `store` | 1. Identify free learning and optional extras. 2. Check pending verification before retrying. | Kingdom asks the learner to involve a grown-up | N / `adult-en/store.png` |

### Games

Every `GameSessionPage` goes through `GameGuideGate`. This includes Continue, map stages, review, restart and result navigation. The first step explains the goal and controls. The second runs the corresponding board. A wrong answer allows retry. A correct answer enables **Play now** or **Done**. The replay button in `SessionPauseDialog` leaves the live session paused. Tests G and N also produce `first-game.png` and `adult-en/pause-replay.png`.

| Real engine and stable ID | Practice input and success | World details | Evidence |
|---|---|---|---|
| `OrchardBoard` · `play.orchard` | Tap or swipe through the fruit labelled apple. The real orchard resolves the hit. | World-specific fruit and pace controls | G, N / `play.orchard.png` |
| `SpellForgeGame` · `play.forge` | Select or trace C, A and T. Use the keyboard or undo before filling the last socket. | Current hero, forge or storybook | G, A, S / `play.forge.png`, `children-en/desktop-keyboard.png`, `children-en/desktop-feedback.png` |
| `RuneBridgeGame` · `play.bridge` | Place “I”, “like”, “cats” in subject, verb, object order. Tap a placed word to undo. | Current hero and bridge art | G / `play.bridge.png` |
| `BossBattleGame` · `play.boss` | Fill “I ___ happy” with “am”. Rhythm is introduced as an optional live boost. The practice timer cannot expire. | Child wording, arena and opponent for the selected world | G / `play.boss.png` |
| `PrismPuttBoard` · `play.prism` | Choose blue and roll, or drag to aim and release. The real trajectory must reach the correct pocket. | World course and aim assistance | G / `play.prism.png` |
| `TreasureQuestBoard` · `play.treasure` | Trace an optional gem trail around rocks. Open the chest with the opposite of hot, “cold”. | World trail and chest art | G / `play.treasure.png` |


## Existing instruction and safety boundaries

- **First launch.** `OnboardingPage` already covers language, world, hero, placement and optional account in that order. Its hero previews, starter choices, assessment introduction, results and return path stay in charge. `GuideHost` enables the compass only after `hasCompletedOnboarding`. See `test/widget/onboarding_flow_test.dart`. A later placement retake has an idle question guide. The guide does not select an answer, place a learner or choose a starter.
- **Learning and progress.** Journey keeps its character interaction, identity, currencies and bonus explanations. Atlas and the stage preview cover locks, activities and word preparation. Existing feedback, pause instructions, results, reward details and trophy descriptions still use game data. Grammar is practised in Rune Bridge and Boss Battle. Daily quests come from `ProgressionDomainService.dailyQuestsFor` and appear with results. There is no separate grammar or daily tab. The shell does not mount the older `WorldSelectionPage`, `StoryLibraryPage`, `BookLibraryPage`, `DailyQuestsCard`, `WordOfDayCard` or `QuickPracticeRow`.
- **Books.** Search results, filters, availability and rights notices, the transfer panel and removal confirmation belong to Library, Downloads and Details. Reading keeps its word hint, automatic cursor and narration follow. Both text readers use the same guide. The chapter regression opens a saved 62% position with an offline fixture. The complete header, text and footer must be measured before resuming. Opening a guide must not write a new position. Playback, part, speed, paired language, repeat and sleep menus stay with the player. Reading settings own native voice availability. A demonstration never downloads a book, creates a bookmark or changes the language preference. The optional sample pronunciation respects speech settings and active playback.
- **Sensitive actions.** Account help is manual on the idle account section. There is no lesson inside `AuthPage`, phone verification, password changes, parental challenges, redeem-code entry, purchase confirmation, restore, platform permission prompts or destructive confirmations. Store education is read-only. It does not dispatch a billing operation or change settlement policy. Equipment practice uses a local preview and a sample choice. The real recruit, equip, buy and upgrade callbacks stay on their existing screens.
- **Interruptions.** The shell and readers need no tutorial route of their own. A different modal, an incoming media route, hidden tab, text input or ongoing account work suppresses automatic offers. A lesson owns only its own dialog. It does not pop a covering route. A player can close the tip, tap outside it or use the compass later. Guide navigation uses labelled focusable controls. The body scrolls independently of navigation at large text sizes. Reduced motion removes the dialog transition.

## Code map

| Files under `lib/` unless indicated | Responsibility |
|---|---|
| `app/app.dart`, `app/di/service_locator.dart` | Supply the offline repository and scoped coordinator after onboarding. |
| `features/guides/domain/guide.dart`, `data/local_guides.dart` | Stable versions, states, modes, serialization, migration and reset. |
| `features/guides/presentation/guide_host.dart`, `guide_cubit.dart`, `guide_button.dart` | Scope and anchor registration, offer scheduling, progress, local writes and manual help. |
| `guide_content.dart`, `guide_lesson.dart`, `guide_card.dart`, `guide_exercise.dart`, `guide_center.dart` in the same directory | Bilingual lessons, adaptive positioning, focus, actions, practice samples and replay list. |
| `game_guide_gate.dart`, `practice_bloc.dart`, `practice_view.dart` in the same directory | Delay live session creation, accept deterministic input from Flutter and Flame boards and clean up on exit. |
| `features/session/` and `features/games/` | Session entry, Pause and results, practice-aware clock and HUD, keyboard focus and input adapters. Keep scoring and gameplay in the existing engines. |
| `features/home/`, `companions/`, `profile/`, `cloud/`, `billing/`, `placement/`, `settings/` | Place screen anchors, compass buttons and entry to Settings help. The billing change is confined to presentation in `store_page.dart`. |
| `features/books/`, `story_reader/`, `library/` | Guide hooks, text readiness and chapter measurement, title availability, playback state and reader controls. |
| `l10n/app_en.arb`, `l10n/app_fa.arb`, `l10n/generated/` | Canonical translations and generated accessors. |
| `test/guides/`, `test/widget/onboarding_flow_test.dart`, `test/library/{media_entry_test,test_clip_decoder}.dart` | Test scenarios in the matrix, test-only capture driver, starter hand-off and shared decoder for audio channel regression tests. |

## Integration and maintenance

The code lives in `lib/features/guides/`. `domain/guide.dart` defines wire IDs, versions, states, the repository contract and game mapping. `data/local_guides.dart` uses the existing `StorageService` registered through the app service locator. The app builder hosts one scoped `GuideCubit` above the navigator. Replacing a scope does not recreate the navigator or live gameplay. Presentation is shared by contextual lessons, the Settings centre and game practice.

### Add a lesson or move a control

1. Add a stable string key to `GuideId`. Define a `Lesson` in `presentation/guide_content.dart` with an existing game icon and a short purpose for each step. Keep step order aligned across languages. Use `kids` only when the wording or visual cue changes. Add text to both canonical ARBs and run `flutter gen-l10n`.
2. Put a `GuideButton(id, ready: contentReady)` in the visible header. Use the same data and eligibility guards as the real controls. Home can paint while Drift is opening. Journey waits for the saved profile and the recommended stage. The map and dictionary wait for their curriculum. A failed load or retry does not consume the invitation. Use `automatic: false` for manual help only. Wrap a real control in `GuideTarget(id, zeroBasedStep, child: control)`. For a lazy collection use `GuideTarget.when` on one representative visible item. Keep the original keys, layout parents, semantics and callbacks.
3. The button checks route, layout and visibility after a frame and a quiet 850 ms. The cubit queues offers by owner and shows one at a time for up to five seconds. The lesson finds targets on the originating route, clips against scroll viewports, remeasures after layout changes and briefly retries late targets. It can reveal a mounted scroll target except in a reader. Missing or hidden targets get a readable unanchored card. Settings uses that same fallback for independent replay. Do not store screen coordinates.
4. For a hands-on step, add an `Exercise` and a local response in `guide_exercise.dart`. Keep inputs deterministic and separate from real commands. The current activities teach marker choice, fitting, price checks, daily goals, listening, recall, lookup, bilingual order and bookmark types. Test a retry, success, skip, interrupted return and replay on the actual screen. Add the row and a capture above. The centre lists the registry automatically.

### Add a game

Give the real `GameMode` exactly one guide ID, its own control and goal copy and a deterministic challenge in `practice_bloc.dart`. Reuse the production board in `practice_view.dart`. Handle its actual input, wrong-answer feedback, success condition and an accessible input alternative. Keep clocks and boosts off. Never create a real session, charge entry, award progress or update the review queue inside practice.

`GameGuideGate` surrounds the live session at its common entry point. It waits for the current route and mounts the live child only after explicit skip or successful completion, or for an already finished guide. Exiting during training leaves its step in progress. Replay from Pause uses the existing paused session and a separate disposable practice board. Settings replay has no live session. Extend `practice_test.dart` in both worlds and check the real live transition, cancellation, pause and rewards in `navigation_test.dart`.

### Save compatibility

A local key `guided_tours.<guest or SHA-256 of account ID>.<citadel or kingdom>` stores schema 1 and a map keyed by stable guide ID. Each entry contains a material lesson version, status and zero-based step. No account ID, learner response, real score or payment data is stored in the document. Language and layout are independent of the key.

- A missing entry is eligible for an invitation. A shown invitation writes `notStarted` so it can be dismissed without repeating or claiming completion. Starting and moving steps writes `inProgress`. On interruption the next contextual visit can resume the saved step. Reopening practice starts a fresh sample for that step.
- Only explicit Skip or finishing sets `skipped` or `completed`. Cancelling a replay preserves the prior terminal record. The centre resumes an unfinished lesson and replays a finished or skipped one from step zero. Confirmed reset removes only this scope's guide key. Writes are ordered. Storage failure leaves the interface usable and the centre reports the error.
- Pre-guide installs need no destructive migration. The reader accepts unwrapped version-one entries, validates statuses and versions and bounds the resume step against the current lesson. Unknown or malformed records do not stop startup. Preserve wire keys and versions through translations, restyling and compatible changes. For materially different teaching, increment only that lesson's version and add a migration test. For a new storage shape, add a compatible reader before changing the writer and test repeated loading of the old format.

## Verification and evidence

```sh
bash tool/test_verify_web_release.sh
flutter pub get --enforce-lockfile
flutter gen-l10n
python3 tool/campaign_data.py
git diff --exit-code -- assets/data/campaign.json
flutter test --no-pub --reporter expanded --concurrency=2 --dart-define=GUIDE_CAPTURES=/tmp/lexicon-guides test/guides
flutter analyze --no-fatal-infos
flutter test --no-pub --reporter expanded
python3 tool/build_web_release.py
python3 tool/profile_living_web.py
flutter build appbundle --no-pub --release
```

The capture flag is test-only. The guide driver also verifies that rendered spotlights clear the lesson card, including narrow targets in landscape. `app_driver.dart` loads project fonts, assets, the app's dependency graph and `LexiconRealmsApp` with a disposable local guest and offline vocabulary. It captures the rendered Flutter tree after interacting with controls. Tests use an in-memory database and a test audio decoder for deterministic playback. No microphone, paid account, real transaction or live notification is required.

| Evidence | Reproduction |
|---|---|
| Adult English, dark, 390 × 844 and child Persian, light, 844 × 390 | S, R, G. Tap the Journey tip, visit the tabs and sheets above, open an included story and use Listen. Open a new game and advance to its practice board. |
| Child English, 390 × 844, 768 × 1024 with safe insets, 1366 × 768 | A. See `children-en/phone.png`, `tablet.png`, `desktop-keyboard.png` and `desktop-feedback.png`. Use keyboard focus and type CAT. |
| Adult Persian, 320 × 568 at 200% text, rotated to 844 × 390, and 1280 × 720 | N, A. See `adult-fa/large-200.png` and `adult-fa/desktop.png`. Change worlds during a guide, then check the old step. |
| Offline chapter, 800 × 600 | R. Compare the scroll fraction before and after reader help and verify the saved cursor. |
| Restart, legacy saves, isolation and version changes | P. Recreate the coordinator with the same offline store, interrupt a step, replay and reset. Check unrelated keys. |
| Eligibility, timing, alternatives and exit | N, A, G. Delay curriculum loading, fail and retry. Cover and uncover a route, delay or hide a target, show the keyboard, background the app, change text scale, finish or cancel a practice, then check normal play. |

### Release entry point

The evidence folder contains 80 app-driver frames and 20 browser frames. The latter come from the staged release of `lib/main.dart` served on loopback, in separate Chromium profiles. To reproduce, serve `web_release/` locally with a cacheable static server on localhost. Use disposable, onboarding-complete guests. Keep the same origin and service worker for the offline reload.

1. In English Citadel at 390 × 844, hold the first `vocab_seed.js` response with an empty browser database. Home can render but Continue shows loading and there is no Journey offer. Release the response. Open the invitation and advance to the upgrade step. See `web/01-home-loading.png` to `web/04-journey-upgrades.png`.
2. Reload without completing the guide. Use the compass to resume the second step and Enter to reach the third. Escape returns to the shell. Choose Continue Adventure, start Orchard practice and select the apple with 2. The profile should stay unchanged. See `web/05-resume-invitation.png` to `web/09b-orchard-feedback.png`.
3. Leave practice, switch the browser offline, then reload. Both lesson records should retain their steps. Use the compass to resume Journey at step three and Enter to reach step four. See `web/10-offline-resume.png` to `web/11b-offline-advance.png`.
4. In Persian Kingdom at 844 × 390, dismiss the invitation, open the compass, skip Journey, switch to the map and choose the open example. Resize to 390 × 844. The selected sample and feedback persist and the spotlight clears the marker. See `web/12-fa-invitation.png` to `web/17-fa-rotated.png`.

This matrix follows the supplied assignment. The separate checklist on [Trello](https://trello.com/c/9vaCRflw) was unavailable for cross-checking. Its individual acceptance items have not been inferred.
