import 'package:flutter_test/flutter_test.dart';
import 'package:shidian_score/scoreboard_app.dart';

void main() {
  test('loads the synthetic catalogue and greatest history', () async {
    final repository = LocalScoreRepository();
    final snapshot = await repository.load();

    expect(snapshot.games, hasLength(8));
    expect(snapshot.sessions, hasLength(2));
    expect(snapshot.activeSession, isNull);
    expect(snapshot.finishedSessions.first.gameId, 'GM-10234-001');
    expect(snapshot.finishedSessions.last.gameId, 'GM-10234-004');
  });

  test('save replaces the in-memory snapshot', () async {
    final repository = LocalScoreRepository();
    final loaded = await repository.load();
    final next = ScoreSnapshot(games: loaded.games, sessions: const []);
    await repository.save(next);
    final reloaded = await repository.load();

    expect(reloaded.sessions, isEmpty);
    expect(reloaded.games, hasLength(8));
  });
}
