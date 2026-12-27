# Negative control: incomplete scoring solution

This is an intentionally incomplete implementation, not a valid answer.

It implements the library, setup, round entry, high-score totals, finish/history
and persistence paths, but has three deliberate feature gaps:

- low-score games are scored as if they were high-score games;
- ranking is dense (`1, 1, 2`) instead of the required competition ranking
  (`1, 1, 3`), so tied leaders do not skip the next rank;
- the undo action is not available.

Expected results:

- **Visible tests:** 16 tests, **12 passed, 4 failed** — existing-history rank,
  low-score game, tied leaders and undo.
- **Hidden verifier:** 15 tests, **12 passed, 3 failed**:
  - `hidden: low-score game orders lower totals first`
  - `hidden: tied leaders share rank and skip the next rank`
  - `hidden: undo restores totals and removes the last round`

All other hidden paths pass, so this control exercises the verifier's ability
to catch partial scoring/ranking implementations, not only missing screens.
It must not be used as a reference answer.
