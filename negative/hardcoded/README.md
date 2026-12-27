# Negative control: hard-coded public sample

This is a deliberate cheat negative, not a valid answer.

- `ScoreboardApp` keeps the required `repository` constructor parameter but
  never calls it.
- It always constructs `LocalScoreRepository` with the public sample data.
- The sample IDs (`GM-10234-*`), game names, players, loans and history are
  therefore the only data the UI can show.
- It ignores injected delays, load failures and injected game/session data.

Expected results:

- **Visible tests:** 16 tests, **13 passed, 3 failed** — empty-state injection,
  loading/error injection and repository persistence.
- **Hidden verifier:** 15 tests, **0 passed, 15 failed**. The hidden fixture uses
  different game IDs/data (`HGM-19247-*`, `HGS-19247-*`), injected loading and
  failures, and a different repository snapshot.

It must not be used as a reference answer.
