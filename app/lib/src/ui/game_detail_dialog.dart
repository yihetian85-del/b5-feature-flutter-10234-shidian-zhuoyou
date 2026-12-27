library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';

class GameDetailDialog extends StatelessWidget {
  const GameDetailDialog({
    super.key,
    required this.game,
  });

  final ScoreGame game;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      key: const Key('game-detail'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('游戏详情', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(
                game.name,
                key: const Key('game-detail-name'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(
                    '${game.minPlayers}–${game.maxPlayers} 人',
                    key: const Key('game-detail-players'),
                  ),
                  Text(
                    scoreModeLabel(game.lowScoreWins),
                    key: const Key('game-detail-mode'),
                  ),
                  Text(categoryLabels[game.category] ?? game.category),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                game.summary,
                key: const Key('game-detail-summary'),
              ),
              const SizedBox(height: 14),
              const Text('玩家、记分、结算与历史功能尚未实现。'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('session-setup-cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('关闭'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
