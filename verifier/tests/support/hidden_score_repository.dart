import 'dart:async';

import 'package:shidian_score/scoreboard_app.dart';

ScoreSnapshot hiddenScoreSnapshot() {
  ScoreGame game({
    required String id,
    required String name,
    required String category,
    required int minPlayers,
    required int maxPlayers,
    required bool lowScoreWins,
    required String summary,
  }) {
    return ScoreGame(
      id: id,
      name: name,
      category: category,
      minPlayers: minPlayers,
      maxPlayers: maxPlayers,
      lowScoreWins: lowScoreWins,
      summary: summary,
    );
  }

  return ScoreSnapshot(
    games: [
      game(
        id: 'HGM-19247-001',
        name: '雨棚快线',
        category: categoryStrategy,
        minPlayers: 2,
        maxPlayers: 5,
        lowScoreWins: false,
        summary: '在雨棚下修一条更短的线路。',
      ),
      game(
        id: 'HGM-19247-002',
        name: '布偶茶会',
        category: categoryParty,
        minPlayers: 3,
        maxPlayers: 6,
        lowScoreWins: false,
        summary: '给布偶排座，凑出最热闹的一桌。',
      ),
      game(
        id: 'HGM-19247-003',
        name: '窄巷词牌',
        category: categoryWord,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: false,
        summary: '用窄巷里的字牌拼出长词。',
      ),
      game(
        id: 'HGM-19247-004',
        name: '低空织网',
        category: categoryStrategy,
        minPlayers: 3,
        maxPlayers: 5,
        lowScoreWins: true,
        summary: '网织得越少，越接近清晨。',
      ),
      game(
        id: 'HGM-19247-005',
        name: '纸灯集市',
        category: categoryFamily,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: false,
        summary: '把纸灯挂到最合适的位置。',
      ),
      game(
        id: 'HGM-19247-006',
        name: '静水渡口',
        category: categoryFamily,
        minPlayers: 2,
        maxPlayers: 3,
        lowScoreWins: true,
        summary: '少划一桨，让船安静靠岸。',
      ),
    ],
    sessions: [
      ScoreSession(
        id: 'HGS-19247-001',
        gameId: 'HGM-19247-001',
        players: const ['青禾', '阿岚', '小满'],
        rounds: const [
          ScoreRound(scores: [6, 9, 2]),
          ScoreRound(scores: [8, 4, 7]),
        ],
        finished: true,
        createdAt: DateTime.utc(2026, 12, 20, 19),
        finishedAt: DateTime.utc(2026, 12, 20, 21),
      ),
    ],
  );
}

ScoreSnapshot hiddenEmptyScoreSnapshot() {
  final snapshot = hiddenScoreSnapshot();
  return ScoreSnapshot(games: snapshot.games, sessions: const []);
}

class HiddenScoreRepository implements ScoreRepository {
  HiddenScoreRepository({ScoreSnapshot? seed})
      : snapshot = seed ?? hiddenScoreSnapshot();

  ScoreSnapshot snapshot;
  Completer<void>? loadGate;
  int loadFailuresRemaining = 0;
  int loadCalls = 0;
  int saveCalls = 0;

  @override
  Future<ScoreSnapshot> load() async {
    loadCalls += 1;
    final gate = loadGate;
    if (gate != null) await gate.future;
    if (loadFailuresRemaining > 0) {
      loadFailuresRemaining -= 1;
      throw StateError('隐藏测试加载失败');
    }
    return snapshot;
  }

  @override
  Future<void> save(ScoreSnapshot next) async {
    saveCalls += 1;
    snapshot = next;
  }
}
