library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import '../state/score_controller.dart';
import 'formatters.dart';
import 'history_detail_dialog.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.controller});

  final ScoreController controller;

  @override
  Widget build(BuildContext context) {
    final sessions = controller.history;
    if (sessions.isEmpty) {
      return const Center(
        child: Text(
          '还没有已结算的对局',
          key: Key('history-empty'),
        ),
      );
    }
    final theme = Theme.of(context);
    final snapshot = controller.snapshot;
    return ListView.builder(
      key: const Key('history-list'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        final game = snapshot?.gameById(session.gameId);
        final score = game == null
            ? null
            : computeSessionScore(session: session, game: game);
        final winners = score == null
            ? const <String>[]
            : [
                for (final playerIndex in score.winnerIndices)
                  session.players[playerIndex],
              ];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            key: Key('history-entry-$index'),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => HistoryDetailDialog(
                session: session,
                game: game,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game?.name ?? '未知游戏',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.players.join(' · ')} · '
                    '${formatDate(session.finishedAt ?? session.createdAt)}',
                  ),
                  if (winners.isNotEmpty)
                    Text('胜者：${winners.join('、')}'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
