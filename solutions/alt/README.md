# Alternative implementation

A second correct implementation for B5-FEATURE-FLUTTER-10234. It preserves the
public `ScoreboardApp(repository:)` contract, model/repository types, visible
behavior and widget keys, but changes the state and presentation architecture.

```bash
flutter pub get
flutter analyze
flutter test
# 16 visible tests pass
```

Architecture differences:

- State is an immutable `AltScoreState` inside a `ValueNotifier`
  (`AltScoreWorkspace`), not a mutable `ChangeNotifier` controller.
- Navigation is a custom bottom bar with three interactive items, not a
  Material `NavigationBar`.
- The game library uses `CustomScrollView`/slivers and the game detail/player
  setup is a modal bottom sheet, not the reference's `Dialog`.
- History detail is a custom `showGeneralDialog` panel, not an `AlertDialog`.
- The session page is built from separate cards for game, round entry, ranking
  and round history, with its own controller lifecycle.
- Domain models, repository and the pure scoring helper are shared because they
  are the public data contract; no reference controller or UI is imported.

The hidden verifier passes all **15** tests against this implementation (visible
tests: 16/16).
