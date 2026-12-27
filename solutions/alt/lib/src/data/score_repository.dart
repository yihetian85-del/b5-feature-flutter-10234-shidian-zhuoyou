library;

import '../models/score_models.dart';

/// The app only knows this data boundary. Evaluators can inject their own
/// implementation with a different catalogue and session history.
abstract class ScoreRepository {
  Future<ScoreSnapshot> load();

  Future<void> save(ScoreSnapshot snapshot);
}
