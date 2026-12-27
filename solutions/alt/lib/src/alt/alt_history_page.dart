library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import 'alt_workspace.dart';

class AltHistoryPage extends StatelessWidget {
  const AltHistoryPage({
    super.key,
    required this.workspace,
    required this.state,
  });

  final AltScoreWorkspace workspace;
  final AltScoreState state;

  Future<void> _openDetail(BuildContext context, ScoreSession session) {
    final game = state.snapshot?.gameById(session.gameId);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭历史详情',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 360,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.76,
            ),
            child: Material(
              key: const Key('history-detail'),
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: _AltHistoryDetail(session: session, game: game),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessions = state.history;
    if (sessions.isEmpty) {
      return const Center(
        child: Text(
          '还没有已结算的对局',
          key: Key('history-empty'),
        ),
      );
    }
    final theme = Theme.of(context);
    return ListView.builder(
      key: const Key('history-list'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        final game = state.snapshot?.gameById(session.gameId);
        final result = game == null
            ? null
            : computeSessionScore(session: session, game: game);
        final winners = result == null
            ? const <String>[]
            : [
                for (final playerIndex in result.winnerIndices)
                  session.players[playerIndex],
              ];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            key: Key('history-entry-$index'),
            onTap: () => _openDetail(context, session),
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
                    '${_date(session.finishedAt ?? session.createdAt)}',
                  ),
                  if (winners.isNotEmpty) Text('胜者：${winners.join('、')}'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AltHistoryDetail extends StatelessWidget {
  const _AltHistoryDetail({required this.session, required this.game});

  final ScoreSession session;
  final ScoreGame? game;

  @override
  Widget build(BuildContext context) {
    final currentGame = game;
    final theme = Theme.of(context);
    if (currentGame == null) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('找不到这局对应的游戏。'),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('history-detail-close'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
          ],
        ),
      );
    }
    final result = computeSessionScore(session: session, game: currentGame);
    final winners = [
      for (final index in result.winnerIndices) session.players[index],
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('已结算对局', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            currentGame.name,
            key: const Key('history-detail-game'),
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 10,
            children: [
              Text(scoreModeLabel(currentGame.lowScoreWins)),
              Text(_date(session.finishedAt ?? session.createdAt)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('胜者：'),
              Expanded(
                child: Text(
                  winners.join('、'),
                  key: const Key('history-detail-winner'),
                ),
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
                    '${result.totals[index]}',
                    key: Key('history-total-$index'),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    result.hasRounds ? '${result.ranks[index]}' : '—',
                    key: Key('history-rank-$index'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          for (var round = 0; round < session.rounds.length; round++)
            Text(
              [
                '第 ${round + 1} 轮',
                for (var player = 0;
                    player < session.rounds[round].scores.length;
                    player++)
                  '${session.players[player]} ${session.rounds[round].scores[player]}',
              ].join(' · '),
              key: Key('history-round-row-${round + 1}'),
            ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('history-detail-close'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime value) {
  final utc = value.toUtc();
  String two(int part) => part.toString().padLeft(2, '0');
  return '${utc.year}-${two(utc.month)}-${two(utc.day)}';
}
