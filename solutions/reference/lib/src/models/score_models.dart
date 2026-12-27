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

/// The derived totals, ranks and winners for one session.
///
/// Rank uses competition ordering: tied players share a rank and following
/// players skip the gap (for example 1, 1, 3).
class SessionScoreResult {
  const SessionScoreResult({
    required this.hasRounds,
    required this.totals,
    required this.ranks,
    required this.order,
    required this.winnerIndices,
  });

  final bool hasRounds;
  final List<int> totals;
  final List<int> ranks;
  final List<int> order;
  final List<int> winnerIndices;
}

SessionScoreResult computeSessionScore({
  required ScoreSession session,
  required ScoreGame game,
}) {
  final playerCount = session.players.length;
  final totals = List<int>.generate(playerCount, (index) {
    var total = 0;
    for (final round in session.rounds) {
      if (index < round.scores.length) total += round.scores[index];
    }
    return total;
  });

  final order = List<int>.generate(playerCount, (index) => index);
  final hasRounds = session.rounds.isNotEmpty;
  if (hasRounds) {
    order.sort((left, right) {
      final comparison = game.lowScoreWins
          ? totals[left].compareTo(totals[right])
          : totals[right].compareTo(totals[left]);
      return comparison != 0 ? comparison : left.compareTo(right);
    });
  }

  final ranks = List<int>.filled(playerCount, 0);
  if (hasRounds) {
    for (var index = 0; index < playerCount; index++) {
      var better = 0;
      for (var other = 0; other < playerCount; other++) {
        if (other == index) continue;
        final isBetter = game.lowScoreWins
            ? totals[other] < totals[index]
            : totals[other] > totals[index];
        if (isBetter) better += 1;
      }
      ranks[index] = better + 1;
    }
  }

  final winners = <int>[];
  if (hasRounds) {
    for (final index in order) {
      if (ranks[index] == 1) winners.add(index);
    }
  }

  return SessionScoreResult(
    hasRounds: hasRounds,
    totals: totals,
    ranks: ranks,
    order: order,
    winnerIndices: winners,
  );
}

String scoreModeLabel(bool lowScoreWins) =>
    lowScoreWins ? '低分获胜' : '高分获胜';
