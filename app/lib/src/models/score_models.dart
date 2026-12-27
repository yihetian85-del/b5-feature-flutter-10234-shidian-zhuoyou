library;

const String categoryAll = 'all';
const String categoryStrategy = 'strategy';
const String categoryParty = 'party';
const String categoryWord = 'word';
const String categoryFamily = 'family';

const Map<String, String> categoryLabels = {
  categoryAll: '全部',
  categoryStrategy: '策略',
  categoryParty: '聚会',
  categoryWord: '文字',
  categoryFamily: '家庭',
};

class ScoreGame {
  const ScoreGame({
    required this.id,
    required this.name,
    required this.category,
    required this.minPlayers,
    required this.maxPlayers,
    required this.lowScoreWins,
    required this.summary,
  });

  final String id;
  final String name;
  final String category;
  final int minPlayers;
  final int maxPlayers;
  final bool lowScoreWins;
  final String summary;
}

class ScoreRound {
  const ScoreRound({required this.scores});

  final List<int> scores;
}

class ScoreSession {
  const ScoreSession({
    required this.id,
    required this.gameId,
    required this.players,
    required this.rounds,
    required this.finished,
    required this.createdAt,
    required this.finishedAt,
  });

  final String id;
  final String gameId;
  final List<String> players;
  final List<ScoreRound> rounds;
  final bool finished;
  final DateTime createdAt;
  final DateTime? finishedAt;

  ScoreSession copyWith({
    List<ScoreRound>? rounds,
    bool? finished,
    DateTime? finishedAt,
  }) {
    return ScoreSession(
      id: id,
      gameId: gameId,
      players: players,
      rounds: rounds ?? this.rounds,
      finished: finished ?? this.finished,
      createdAt: createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }
}

class ScoreSnapshot {
  const ScoreSnapshot({required this.games, required this.sessions});

  final List<ScoreGame> games;
  final List<ScoreSession> sessions;

  ScoreGame? gameById(String? gameId) {
    if (gameId == null) return null;
    for (final game in games) {
      if (game.id == gameId) return game;
    }
    return null;
  }

  ScoreSession? get activeSession {
    for (final session in sessions) {
      if (!session.finished) return session;
    }
    return null;
  }

  List<ScoreSession> get finishedSessions {
    final result = <ScoreSession>[
      for (final session in sessions)
        if (session.finished) session,
    ];
    result.sort((a, b) {
      final left = a.finishedAt ?? a.createdAt;
      final right = b.finishedAt ?? b.createdAt;
      return right.compareTo(left);
    });
    return result;
  }
}

String scoreModeLabel(bool lowScoreWins) =>
    lowScoreWins ? '低分获胜' : '高分获胜';
