# B5-FEATURE-FLUTTER-10234 · 功能开发 · Flutter 移动端

A complete synthetic B5 “功能开发 · Flutter 移动端 · 中等” benchmark package: a
runnable game-library starter, a pure-Dart in-process repository, a four-round
task, two different complete implementations, two negative controls and an
independent hidden verifier.

- **Task/package id**: `B5-FEATURE-FLUTTER-10234`
- **Source listing**: ClawHunt problem `19247` / `#10234` (package only; not uploaded)
- **Stack**: Flutter 3.50.4, Dart 3.14.4, pure-Dart `ScoreRepository`
- **Difficulty**: medium
- **Scenario**: “拾点桌游角”, a synthetic tabletop-club scorekeeping app

The package contains no real customer data, production data, real brands,
personal information or credentials. Game names, player names, scores, dates,
game IDs and session IDs are synthetic.

## Contents

| Path | Purpose |
|---|---|
| `task.md` | Solver-facing task: four user rounds, repository/model contract, scoring rules, widget-key contract, acceptance and scope. |
| `app/` | Runnable, intentionally incomplete starter with game library, game detail and repository injection; Android/iOS/Web scaffolding. |
| `solutions/reference/` | Reference implementation (`ChangeNotifier` state, Material navigation/dialogs) and visible tests. |
| `solutions/alt/` | Alternative implementation (immutable `ValueNotifier` state, custom navigation, modal bottom-sheet setup, custom history overlay) and visible tests. |
| `negative/incomplete/` | Partial implementation: always-high scoring, dense ranking and no undo. |
| `negative/hardcoded/` | Cheat negative: ignores the injected repository and always renders the public sample. |
| `verifier/` | Independent hidden suite (15 tests), hidden `ScoreRepository` double, runner and evaluator README. |
| `verification-log.md` | Actual commands, versions, clean-run results, hidden matrix, Web build evidence and honest gaps. |
| `provenance.md`, `uniqueness.md`, `THIRD_PARTY_NOTICES.md`, `LICENSE` | Provenance, originality, notices and MIT license with explicit AI training/evaluation/modification permission. |
| `checksums.txt` | SHA-256 manifest of package files, written after the final content freeze. |

## Scenario and feature contract

“拾点桌游角” lets a club find a game, see its player limit and high/low-score
rule, start a session with validated player names, enter each player's score per
round, see cumulative totals/ranks/winners, undo a round, finish a session and
review read-only history. The starter already provides a searchable,
category-filtered game library with details and repository injection; its
session/history tabs are placeholders.

Required behavior (full detail in `task.md`):

- Game search matches name, summary and category label, with category filters,
  a `共 N 款` count and an empty state.
- Starting a session enforces the game's min/max player count, non-blank trimmed
  names, case-insensitive uniqueness and the one-active-session rule. A
  successful start opens the session tab.
- Each round requires an integer `0–999` for every player; invalid input shows an
  error and leaves totals/rounds untouched.
- Totals, high-score/low-score ordering, competition ranks (`1, 1, 3`), tied
  winners and round history are derived from the repository snapshot.
- Undo removes the last round. Finishing requires at least one round, moves the
  session to history and opens the history tab. Finished history is newest-first
  and read-only.
- Every successful mutation saves a complete snapshot through the injected
  `ScoreRepository`; loading, load failure/retry and initial-empty states work.
- An independent hidden `ScoreRepository` with a different game/session dataset
  and injected load delay/failure is used by the verifier. Sample IDs and data
  must not be hard-coded.
- No HTTP, authentication, real-time sync, server, database, platform plugin or
  durable device storage is required.

## Toolchain and dependencies

Verified on the Windows cloud PC:

```text
Flutter 3.50.4 · channel stable · revision fd84ba6db8
Dart 3.14.4 · DevTools 2.61.0
```

The app declares only:

- Flutter SDK
- `material_ui: ^1.14.0` (resolved to 1.14.0 by each `pubspec.lock`)
- `flutter_test` (SDK)

There is no HTTP client, database, state-management package, router, offline
queue, image pack, font pack or paid service. The repository uses no `dart:io`,
so the code remains Web-compatible. Android/iOS/Web scaffolding was generated
with Flutter 3.50.4.

## Running the starter

```bash
cd app
flutter pub get
flutter analyze
flutter test
```

Current visible result: **16 tests, 4 passed, 12 failed**. The passing cases are
the two repository tests, game-library search/filter and loading/error retry;
the other twelve describe the missing feature set and are behavior failures, not
compile/loading errors. See `app/README.md` for the list.

Optional manual/Web checks:

```bash
flutter run -d chrome
flutter build web --release
```

The Web release build of both the starter and reference was verified in the
final toolchain: **starter exit 0, 75.6 s; reference exit 0, 78.4 s**, with
Wasm dry run passing. Android/iOS/Web scaffolds are present, but no emulator or
device is required.

## Independent verifier

The evaluator-only suite is `verifier/tests/verifier_acceptance_test.dart`. It
contains **15 hidden tests** using its own `HiddenScoreRepository` fixture (6
games, 1 finished session, different IDs/titles/players/limits and load-failure
gating). The tests drive `ScoreboardApp(repository: ...)` through public keys,
text entry and button events. They do not import reference-only classes or
fixtures.

The runner assembles each candidate in a fresh scratch project from `lib/` plus
`pubspec.yaml`/`pubspec.lock`, installs only the hidden suite, and runs it with
Flutter's JSON reporter. Candidate-visible tests are not copied.

```bash
# from the package root; dart is the Dart SDK bundled with Flutter
dart verifier/run.dart --flutter /path/to/flutter/bin/flutter \
  --report verifier-report.json
```

On Windows use `...\flutter\bin\flutter.bat`. Exit code 0 means the matrix
matched. The suite covers game search/filter, detail metadata, player setup
validation, active-session start, round validation, high/low-score totals and
ranks, ties that skip ranks, undo, finish prerequisites, history ordering and
read-only detail, repository persistence across a fresh app, active-session
locking, loading/load-error retry and empty states. There is no separate
performance benchmark; this package has no numeric performance budget.

Verified hidden matrix (15 tests, Flutter 3.50.4 / Dart 3.14.4):

| Candidate | Expected | Tests | Passed | Failed | Result |
|---|---|---:|---:|---:|---|
| `starter` | FAIL | 15 | 3 | 12 | feature gaps reproduced |
| `reference` | PASS | 15 | 15 | 0 | pass |
| `alt` | PASS | 15 | 15 | 0 | pass |
| `negative-incomplete` | FAIL | 15 | 12 | 3 | partial scoring/ranking rejected |
| `negative-hardcoded` | FAIL | 15 | 0 | 15 | sample-only control rejected |

Visible-test matrix:

| Package | Visible tests | Passed | Failed |
|---|---:|---:|---:|
| `app/` starter | 16 | 4 | 12 |
| `solutions/reference` | 16 | 16 | 0 |
| `solutions/alt` | 16 | 16 | 0 |
| `negative/incomplete` | 16 | 12 | 4 |
| `negative/hardcoded` | 16 | 13 | 3 |

Both complete implementations and both negatives analyze cleanly and compile
all tests; the negatives fail only intended behavioral assertions.

## B5 acceptance coverage

| Requirement | How this package covers it |
|---|---|
| Complete task, initial workspace, reference and verifier | `task.md`; `app/`; `solutions/reference/`; `solutions/alt/`; independent `verifier/`; negative controls |
| Independently runnable and repeatable | Pinned Flutter/Dart and lockfiles; pure-Dart repository; clean `flutter test`/`flutter analyze` runs; Web build evidence in `verification-log.md` |
| Verifier designed independently; functionality, regression, correctness | 15 hidden tests only at the public `ScoreboardApp(repository:)`/widget-key boundary; independent `HiddenScoreRepository` data and failure injection; no reference imports |
| Incomplete and cheat implementations fail; different correct implementations pass | Hidden matrix: reference 15/15, alt 15/15, starter 3/15, incomplete 12/15, hardcoded 0/15 |
| Source and authorization | `provenance.md`; `uniqueness.md`; `LICENSE`; `THIRD_PARTY_NOTICES.md`; explicit AI training/evaluation/modification permission |
| Performance / interaction | No numeric performance budget. Interaction is covered by text entry, score boundaries, button presses, loading/error and persistence assertions |
| Android/iOS builds | Not run, per task scope; standard Flutter 3.50.4 scaffolding is present |

## Implementation notes

- **Reference**: `ScoreController` is a central `ChangeNotifier` over the injected
  repository. `GameLibraryView` filters/search, `GameDetailDialog` validates and
  starts a session, `SessionView` derives totals/ranks/winners through
  `computeSessionScore`, and `HistoryView`/`HistoryDetailDialog` show read-only
  newer-first history. The controller saves a complete snapshot before changing
  visible state.
- **Alternative**: `AltScoreWorkspace` holds an immutable `AltScoreState` in a
  `ValueNotifier`. It uses a custom bottom navigation bar, a `CustomScrollView`
  game library, `showModalBottomSheet` for game setup, a custom
  `showGeneralDialog` history detail and cards for the session sections.
- **Negative-incomplete**: computes all ordering as if low-score games were
  high-score, uses dense ranking instead of competition ranking, and has no undo
  button. Hidden failures: low-score, ties and undo.
- **Negative-hardcoded**: ignores the injected repository and always displays
  the public sample. It fails all 15 hidden tests while still passing 13 visible
  tests based on the public sample.
- The starter keeps only the existing library/detail shell; the hidden game and
  session fixtures expose unimplemented features.

## Evaluator guidance

Give the solver only:

- `task.md`
- `app/` (including Android/iOS/Web scaffolding and its visible tests)
- top-level license/provenance material if required

Do **not** expose `solutions/`, `verifier/` or `negative/`. Hidden evaluation
uses a different `ScoreRepository` implementation and dataset from the starter
sample and visible tests. Matching sample IDs, names or counts does not pass.

`app/test/` is intentionally a visible, partly failing acceptance suite. Grade
with the hidden suite; do not require the initial starter to pass its own missing
feature tests unchanged.

## Boundaries and honest gaps

- Verified in this environment: `flutter analyze` for all five packages, all
  visible tests, the independent hidden matrix and Web release builds for starter
  and reference. No Android emulator, physical Android device, iOS Simulator,
  Xcode, APK/IPA build, Gradle build or app-store packaging was run.
- Android/iOS/Web scaffolding comes from Flutter 3.50.4 templates. Signing and
  native customization are out of scope.
- The repository is in-memory and process-local. “Persistence” means saving and
  reloading snapshots through the injected repository inside the test process; no
  durable disk or OS storage is implemented, by design. There is no
  authentication, network, database, push, location, camera or payment system.
- No screenshot or pixel-perfect visual regression is claimed. The acceptance
  contract is public keys plus visible data/state and repository assertions.
- The Web builds prove compilation, not browser interaction.
- This is a phone-focused feature-development task; responsive/adaptive layout
  behavior is not required.

## License

All original code, tests, data and documentation are released under the MIT
License (see `LICENSE`). The copyright holder explicitly grants permission for
use in AI model training, evaluation, benchmarking and modification. See
`provenance.md` for source records and `THIRD_PARTY_NOTICES.md` for Flutter and
other generated/tooling components.
