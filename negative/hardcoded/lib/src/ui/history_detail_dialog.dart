library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import 'formatters.dart';

class HistoryDetailDialog extends StatelessWidget {
  const HistoryDetailDialog({
    super.key,
    required this.session,
    required this.game,
  });

  final ScoreSession session;
  final ScoreGame? game;

  @override
  Widget build(BuildContext context) {
    final currentGame = game;
    if (currentGame == null) {
      return AlertDialog(
        key: const Key('history-detail'),
        title: const Text('对局详情'),
        content: const Text('找不到这局对应的游戏。'),
        actions: [
          TextButton(
            key: const Key('history-detail-close'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      );
    }
    final score = computeSessionScore(session: session, game: currentGame);
    final winners = [
      for (final index in score.winnerIndices) session.players[index],
    ];
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('history-detail'),
      title: const Text('已结算对局'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
              Text(
                currentGame.name,
                key: const Key('history-detail-game'),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 10,
                children: [
                  Text(scoreModeLabel(currentGame.lowScoreWins)),
                  Text(formatDate(session.finishedAt ?? session.createdAt)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('胜者：'),
                  Text(
                    winners.join('、'),
                    key: const Key('history-detail-winner'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < session.players.length; index++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          session.players[index],
                          key: Key('history-player-$index'),
                        ),
                      ),
                      Text(
                        '${score.totals[index]}',
                        key: Key('history-total-$index'),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        score.hasRounds ? '${score.ranks[index]}' : '—',
                        key: Key('history-rank-$index'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              for (var index = 0; index < session.rounds.length; index++)
                Text(
                  '第 ${index + 1} 轮：${[
                    for (var player = 0;
                        player < session.rounds[index].scores.length;
                        player++)
                      '${session.players[player]} ${session.rounds[index].scores[player]}',
                  ].join(' / ')}',
                  key: Key('history-round-row-${index + 1}'),
                ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('history-detail-close'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
