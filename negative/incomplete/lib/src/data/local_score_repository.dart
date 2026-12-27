library;

import '../models/score_models.dart';
import 'sample_score_data.dart';
import 'score_repository.dart';

/// In-process implementation used by the runnable starter and public tests.
/// It intentionally uses no HTTP, file system or platform plugin.
class LocalScoreRepository implements ScoreRepository {
  LocalScoreRepository({ScoreSnapshot? seed})
      : _snapshot = seed ?? sampleScoreSnapshot();

  ScoreSnapshot _snapshot;

  @override
  Future<ScoreSnapshot> load() async => _snapshot;

  @override
  Future<void> save(ScoreSnapshot snapshot) async {
    _snapshot = snapshot;
  }
}
