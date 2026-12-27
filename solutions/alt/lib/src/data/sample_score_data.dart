library;

import '../models/score_models.dart';

ScoreSnapshot sampleScoreSnapshot() {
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

  ScoreRound round(List<int> scores) => ScoreRound(scores: scores);

  return ScoreSnapshot(
    games: [
      game(
        id: 'GM-10234-001',
        name: '环城快线',
        category: categoryStrategy,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: false,
        summary: '修一条穿过老城的线路，停靠点越多越好。',
      ),
      game(
        id: 'GM-10234-002',
        name: '果园夜话',
        category: categoryParty,
        minPlayers: 3,
        maxPlayers: 6,
        lowScoreWins: false,
        summary: '每轮摘果，凑出最热闹的组合。',
      ),
      game(
        id: 'GM-10234-003',
        name: '灯下拾词',
        category: categoryWord,
        minPlayers: 2,
        maxPlayers: 5,
        lowScoreWins: false,
        summary: '用有限字母拼词，词越长得分越高。',
      ),
      game(
        id: 'GM-10234-004',
        name: '低处摘星',
        category: categoryStrategy,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: true,
        summary: '分数越低越接近星空，别做过头。',
      ),
      game(
        id: 'GM-10234-005',
        name: '骰子邮局',
        category: categoryParty,
        minPlayers: 2,
        maxPlayers: 6,
        lowScoreWins: false,
        summary: '骰子分拣成包裹，先寄完者胜。',
      ),
      game(
        id: 'GM-10234-006',
        name: '共享山谷',
        category: categoryFamily,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: true,
        summary: '少修多留，保持山谷的安静。',
      ),
      game(
        id: 'GM-10234-007',
        name: '巷口拍卖',
        category: categoryStrategy,
        minPlayers: 3,
        maxPlayers: 5,
        lowScoreWins: false,
        summary: '竞拍巷口摊位，出价与估值一样重要。',
      ),
      game(
        id: 'GM-10234-008',
        name: '纸桥建筑师',
        category: categoryFamily,
        minPlayers: 2,
        maxPlayers: 4,
        lowScoreWins: false,
        summary: '纸桥越稳，承重分越高。',
      ),
    ],
    sessions: [
      ScoreSession(
        id: 'GS-10234-001',
        gameId: 'GM-10234-001',
        players: const ['玩家甲', '玩家乙', '玩家丙'],
        rounds: [
          round([12, 8, 15]),
          round([9, 14, 7]),
        ],
        finished: true,
        createdAt: DateTime.utc(2026, 12, 18, 19),
        finishedAt: DateTime.utc(2026, 12, 18, 21),
      ),
      ScoreSession(
        id: 'GS-10234-002',
        gameId: 'GM-10234-004',
        players: const ['玩家甲', '玩家乙'],
        rounds: [
          round([8, 5]),
          round([3, 7]),
        ],
        finished: true,
        createdAt: DateTime.utc(2026, 12, 12, 19),
        finishedAt: DateTime.utc(2026, 12, 12, 20),
      ),
    ],
  );
}
