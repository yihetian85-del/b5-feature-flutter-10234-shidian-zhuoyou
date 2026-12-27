# Uniqueness and non-overlap statement

## Task profile

- Package: `B5-FEATURE-FLUTTER-10234`
- Source listing: ClawHunt `#10234` / problem `19247`
- Type: B5 功能开发 · Flutter 移动端 · 中等
- Scenario: “拾点桌游角” — a tabletop-club scorekeeping app
- Core technical axes: game catalogue/search/filter, player setup, active-session
  lifecycle, per-round integer score entry, high/low-score rules, cumulative
  totals, competition ranking with ties, undo, finish locking, history detail,
  loading/error/retry, repository persistence and anti-hardcoding
- Verification: 15-test independent hidden Flutter suite with its own
  `ScoreRepository`, data and failure injection; 16 visible tests; two different
  complete implementations; two negative controls

## Why this belongs to the target B5 category

This is a medium Flutter feature-development task, not a static UI exercise. It
requires a stateful, testable vertical feature slice:

- game catalogue with search, category filters, counts and empty state;
- a complete game-detail → player setup flow with validation and one-active-session
  rule;
- integer score entry with boundary validation;
- game-specific high-score/low-score ordering;
- cumulative totals, ranks, winners and tied leaders with competition ranking
  gaps;
- undo of rounds;
- finish prerequisites, immutable finished sessions and newest-first history;
- persistence of complete snapshots through an injected repository;
- initial loading and error/retry behavior;
- no HTTP, no auth, no external service or platform plugin.

The starter is a genuinely runnable game-library app with a repository, rather
than an empty project, and the task preserves that library while adding features.

## Distinction from earlier packages in this workspace

- `B5-API-FLUTTER-11678` is a separate listing (`#11678` / problem `20691`) for
  HTTP interface integration: cursor pagination, optimistic concurrency,
  idempotency, offline queuing and conflict resolution. It has a mock HTTP
  server. This package has no HTTP/network layer at all.
- `B5-XPLAT-FLUTTER-11923` is a separate listing (`#11923` / problem `20936`) for
  cross-platform layout adaptation of a library circulation app: breakpoints,
  bottom/rail navigation, two-pane layouts, sheets/dialogs, cards/table and
  keyboard shortcuts. This package is a phone-focused feature-development task
  about a game scorekeeper, with no responsive-breakpoint requirement.
- The source listing, scenario, domain vocabulary, data model, public keys,
  scoring rules, fixture IDs, tests and hidden verifier are new for this package.
- No application code, task text, fixtures, visible tests or hidden tests from
  either earlier package are shared. The generic CLI mechanics of the verifier
  runner were adapted, by the same author, and are disclosed in `provenance.md`.
- Other B5/RN and B1 packages in the workspace have different stacks, scenarios
  and verification designs. No source or data was taken from them.
- No ClawHunt platform data, bids, messages, workrooms, credentials or private
  workroom material is included.

## Deliberate uniqueness features

1. **Original scorekeeper domain** with synthetic game names and two scoring
   directions; neither prior scenario is reused.
2. **Scoring and ranking correctness**: 0–999 round validation, high/low rules,
   cumulative totals, competition ranking (1, 1, 3), tied winners, and a hidden
   low-score fixture.
3. **Lifecycle rules**: one active session, at-least-one-round finish rule,
   immutable finished history, newest-first list.
4. **Undo** of the last round with derived state restoration.
5. **Repository injection** of complete snapshots and recovery across a fresh
   app; loading delay/failure injection.
6. **Two independent complete architectures**: reference `ChangeNotifier` +
   Material navigation/dialogs + `SingleChildScrollView`; alt immutable
   `ValueNotifier` + custom navigation + `showModalBottomSheet` game setup +
   custom `showGeneralDialog` history + sliver catalogue.
7. **Targeted negatives**: a partial implementation with wrong low-score/dense-rank
   behavior and no undo, and a hard-coded sample implementation that ignores the
   injected repository.

## Anti-duplication verification

- Hidden fixture IDs (`HGM-19247-*`, `HGS-19247-001`), games, players, limits,
  scores, timestamps and counts differ from the public sample.
- The hidden suite only imports the public `ScoreboardApp`/model/repository
  surface; it does not import reference controllers, widgets, sample data or
  tests.
- The `HiddenScoreRepository` is an independent implementation with load gating
  and failure injection.
- Both complete implementations pass all 15 hidden tests; both use different
  state and UI architecture.
- The starter passes 3/15 hidden tests and fails the feature-development cases;
  it is not an accidental pass.
- The hard-coded negative passes 0/15 hidden tests, showing that matching the
  public sample or sample IDs is insufficient.
- Candidate-visible tests are not copied into verifier scratch projects, so
  weakening visible tests cannot influence hidden grading.

## How to check uniqueness

1. Compare `task.md`, `README.md` and the fixtures with the two earlier B5
   packages; the listing, scenario, data path, UI contract and hidden acceptance
   areas are different.
2. Inspect `app/lib/src/data/sample_score_data.dart` and
   `verifier/tests/support/hidden_score_repository.dart`; IDs, counts and data
   are disjoint.
3. Confirm `negative/hardcoded/lib/src/app.dart` ignores its injected repository
   and passes 0/15 hidden tests.
4. Run `dart verifier/run.dart` and confirm the matrix in
   `verification-log.md`.
