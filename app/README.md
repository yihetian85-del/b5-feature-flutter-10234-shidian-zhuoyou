# 拾点桌游角 — Flutter starter workspace

This is the intentionally incomplete starter for the B5 feature-development
task described in `../task.md`. It is a runnable game-library app; the session,
scoring and history features are still to be built.

```bash
flutter pub get
flutter analyze
flutter test
```

Initial visible-test result: **16 tests, 4 passed, 12 failed**. The four passing
tests are the two local-repository tests, game-library search/filter and the
loading/error retry path. The failing tests describe the missing feature set:
player setup, active session, round validation, scoring/ranking, undo, finish,
history, persistence, active-session locking and empty-state handling.

What already exists:

- a synthetic, in-memory `ScoreRepository` and sample game/session data;
- a searchable, category-filtered game library with a detail dialog;
- a bottom-navigation shell with game/session/history tabs;
- loading, error and retry states and the public `ScoreboardApp(repository:)`
  injection point.

What is not implemented:

- starting a session from a game's player form;
- round entry, score totals, leaderboard, undo and finish;
- history list/detail and the finished-session/active-session rules;
- persistence through the injected repository.

The app deliberately uses a pure-Dart, in-process repository; there is no HTTP
server or network contract. The hidden evaluation injects its own
`ScoreRepository` with a different game catalogue, players, sessions and
failure behavior. Do not hard-code the sample IDs (`GM-10234-*`), counts, names
or history.

The project includes Flutter 3.50.4 Android/iOS/Web scaffolding. The Web target
is optional but should remain compilable:

```bash
flutter build web --release
```
