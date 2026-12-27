# Independent verifier · B5-FEATURE-FLUTTER-10234

This directory is the evaluator-only verification harness. It is not part of
the solver workspace and must not be supplied with the starter app.

## Design

- `tests/verifier_acceptance_test.dart` contains **15 hidden acceptance tests**.
- `tests/support/hidden_score_repository.dart` is an independent implementation
  of the public `ScoreRepository` contract. It contains a different catalogue
  (`HGM-19247-001` … `HGM-19247-006`), a different finished session
  (`HGS-19247-001`) and independent players/totals from the public sample. It
  can gate `load()` with a `Completer` and inject a load failure.
- Hidden tests import only `package:shidian_score/scoreboard_app.dart` and the
  support double. They instantiate `ScoreboardApp(repository: ...)` and drive
  the public widgets through documented keys, viewport sizes and text input.
  They do not import the reference controller, UI, sample data or tests.
- The task has no HTTP boundary; `ScoreRepository` is the injection boundary.
  That is what stops a sample-only implementation from passing.
- Each candidate is assembled in a fresh scratch project from its `lib/`,
  `pubspec.yaml` and `pubspec.lock`, plus this hidden suite. Candidate `test/`
  directories are not copied. The package name must remain `shidian_score` and
  the public entry point `ScoreboardApp`.

## Covered behaviors

| Area | Hidden test |
|---|---|
| Game search, category filtering, count and empty state | `hidden: game library search, category and empty state` |
| Game details: limits and high/low-score mode | `hidden: game detail shows player limits and scoring mode` |
| Setup validation: blank, duplicate and player bounds | `hidden: session setup rejects blank, duplicate and count errors` |
| Valid setup creates the active session | `hidden: a valid setup opens the active session` |
| Round input validation leaves totals untouched | `hidden: round input rejects invalid values and keeps totals` |
| High-score rounds, totals, ranks, winner | `hidden: high-score rounds update totals, ranks and winner` |
| Low-score ordering | `hidden: low-score game orders lower totals first` |
| Ties share rank and skip the next rank | `hidden: tied leaders share rank and skip the next rank` |
| Undo round and total restoration | `hidden: undo restores totals and removes the last round` |
| Finish prerequisite and move to history | `hidden: finish needs a round and moves the session to history` |
| Finished-history ordering and read-only detail | `hidden: initial history is newest first and detail is read-only` |
| Repository persistence across a fresh app | `hidden: rounds and history persist across a fresh app` |
| Single active-session rule | `hidden: a second session is blocked while one is active` |
| Initial loading and load-error retry | `hidden: loading indicator and load-error retry` |
| Empty active and history surfaces | `hidden: empty active and history states are explicit` |

## Running

From the package root:

```bash
flutter --version
dart verifier/run.dart --flutter /path/to/flutter/bin/flutter \
  --report verifier-report.json
```

On Windows pass `...\flutter\bin\flutter.bat`. The Dart executable is the one
bundled with Flutter. The runner creates temporary projects, runs
`flutter pub get`, executes the hidden suite with Flutter's JSON reporter, and
prints/writes the matrix. Temporary projects are removed unless `--keep-work` is
passed.

Options:

```text
--flutter <path>    flutter executable (or FLUTTER_ROOT / PATH)
--report <json>    write a machine-readable report
--only <name>      run one candidate for debugging (matrix is partial)
--keep-work        retain scratch projects
```

Exit code 0 means every selected candidate matches its expected outcome and all
15 hidden tests executed. A compile/load failure is invalid, not an accepted
negative.

## Expected matrix

Verified with Flutter 3.50.4 / Dart 3.14.4:

| Candidate | Expected | Tests | Passed | Failed | Result |
|---|---|---:|---:|---:|---|
| `starter` | FAIL | 15 | 3 | 12 | feature gaps reproduced |
| `reference` | PASS | 15 | 15 | 0 | pass |
| `alt` | PASS | 15 | 15 | 0 | pass |
| `negative-incomplete` | FAIL | 15 | 12 | 3 | partial scoring/ranking rejected |
| `negative-hardcoded` | FAIL | 15 | 0 | 15 | sample-only control rejected |

The exact counts and commands are recorded in `../verification-log.md`.

## Scope notes

- The verifier intentionally does not run candidate-visible tests; those are
  solver feedback and could be weakened by a candidate. Only the hidden suite is
  copied into a scratch project.
- No real network, database, device build, screenshot or performance benchmark
  is used. The project uses an in-memory repository; the Web build is checked
  separately in `../verification-log.md`.
- Viewports are set with `tester.view.physicalSize` and a 1.0 device pixel ratio.
  The task is phone-focused; it has no adaptive-breakpoint requirement.
- The hidden repository is the entire data/failure boundary for this task; no
  hidden reference code path is imported.
