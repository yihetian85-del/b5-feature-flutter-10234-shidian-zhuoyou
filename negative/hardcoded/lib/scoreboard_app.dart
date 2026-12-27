/// Public entry point for the 拾点桌游角 benchmark app.
///
/// The stable contract used by the verifier is:
///   * `ScoreboardApp(repository: ScoreRepository)`
///   * the models and repository interface exported here
///   * the documented widget keys and visible states in `task.md`.
library;

export 'src/app.dart' show ScoreboardApp;
export 'src/data/local_score_repository.dart';
export 'src/data/sample_score_data.dart' show sampleScoreSnapshot;
export 'src/data/score_repository.dart';
export 'src/models/score_models.dart';
