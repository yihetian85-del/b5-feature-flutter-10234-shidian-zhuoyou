# Reference implementation

A complete Flutter implementation for B5-FEATURE-FLUTTER-10234.

```bash
flutter pub get
flutter analyze
flutter test
# 16 visible tests pass
```

Design:

- `ScoreController` is a `ChangeNotifier` over the public `ScoreRepository`.
  The loaded snapshot, game search/category filter, active tab, loading/error
  state and active/history views share one state owner.
- The game library filters by name, summary and category. Opening a game shows
  its player range, high/low-score mode and summary and starts a player setup
  dialog.
- Session setup trims names, rejects blanks, case-insensitive duplicates and
  count violations, enforces one active session, and persists a new session
  through the repository.
- Rounds accept 0–999 integer scores for every player. Totals, ranks and winners
  are derived by `computeSessionScore`; higher scores or lower scores win
  according to the game's mode. Ties use competition ranking (1, 1, 3).
- A session can be undone one round at a time. Finishing requires at least one
  round and moves the session to history; the history detail dialog is
  read-only. History is newest first.
- Every mutation saves a complete snapshot before the visible state changes.
  Loading errors show a retry surface. System back is handled by the app shell.
- There is no HTTP, real-time sync or production data.

The hidden verifier passes all **15** tests against this implementation (visible
tests: 16/16).
