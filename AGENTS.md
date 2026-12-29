# Lexicon Realms: repository instructions

These rules apply throughout the repository. Read them before changing code.

## Study before editing

- Inspect the worktree and preserve existing changes. Read the relevant code, callers, tests, and nearby examples before deciding what to change. For broad requests, map the affected features and run the analyzer and full test suite first to establish a baseline.
- Before consolidating a rule or value, search for every copy, including in settings, sync, and persistence code. Trace the callers so they keep the same defaults and fallback behavior.
- Keep the change focused. Reuse existing utilities, widgets, and conventions. Avoid speculative abstractions, unrelated rewrites, and new dependencies when the existing code can do the job.

## Keep the architecture clean

- Follow the existing feature structure under `lib/features/`. Put business rules and contracts in `domain/`, SQL, network access, and serialization in `data/`, and pages, widgets, BLoCs, and Cubits in `presentation/`. Domain code must not import data or presentation implementations.
- Apply SOLID through clear responsibilities, small interfaces, and constructor injection. Keep `GetIt` registration in `lib/app/di/`; resolve dependencies at composition and UI boundaries. Keep rules in the domain and game rendering and input in the existing Flutter or Flame components.
- Use small, descriptive methods. Give substantial widgets their own files in the owning feature. Pass data and callbacks explicitly, and keep navigation and lifecycle coordination with the owning screen. Reuse proven shared components; keep one-off code local.
- Keep layout calculations in named helpers or presentation models when the same measurements drive both the playfield and HUD. Reuse existing theme tokens and widgets before introducing replacements.

## Use types and named values

- Use enums or sealed types for closed sets such as steps, modes, statuses, and actions. Use named constants for storage keys, API codes, asset identifiers, defaults, and meaningful thresholds. Keep definitions near their owners and reuse them instead of scattering raw strings or magic numbers through logic.
- Preserve exact wire and storage values. Use explicit mappings for serialized enum values instead of relying on `.name` or `.index`, so renaming or reordering members cannot break existing saves or API contracts. Keep support for existing unknown and legacy values.
- Use the existing localization workflow (`lib/l10n/`) for new user-facing copy. During refactors, preserve existing wording and locale behavior. Keep content and fixtures in their existing sources, and regenerate generated files through their tooling when needed.

## Preserve behavior and verify

- Unless the task explicitly calls for a behavior change, preserve UI and accessibility behavior, navigation, game rules, saved data, API contracts, and the order of async side effects. Pay particular attention to timers, subscriptions, and disposal when moving code.
- Format changed Dart code with `dart format`. Run focused tests while working, then run `flutter analyze --no-fatal-infos` and the full `flutter test --no-pub --reporter expanded` suite before finishing code changes. Use the Flutter version pinned in `.github/workflows/flutter.yml`. Check affected platform builds when platform-specific code changes. Documentation-only edits do not require Flutter tests.
- Review the final diff, including new files. When extracting widgets, compare keys, focus, semantics, and callback timing with the original. Keep test assertions intact during refactors; update test imports or fixtures only as needed to exercise the same behavior.
- Report the checks that actually ran. If a check fails or cannot run, state why and distinguish pre-existing failures from regressions.
