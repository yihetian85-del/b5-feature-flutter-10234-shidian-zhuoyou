library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import '../state/score_controller.dart';

class SessionView extends StatefulWidget {
  const SessionView({super.key, required this.controller});

  final ScoreController controller;

  @override
  State<SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  late List<TextEditingController> _scoreControllers;
  String? _roundError;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    final session = widget.controller.activeSession;
    _scoreControllers = List.generate(
      session?.players.length ?? 0,
      (_) => TextEditingController(),
    );
  }

  @override
  void didUpdateWidget(covariant SessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      for (final controller in _scoreControllers) {
        controller.dispose();
      }
      final session = widget.controller.activeSession;
      _scoreControllers = List.generate(
        session?.players.length ?? 0,
        (_) => TextEditingController(),
      );
      _roundError = null;
      _actionError = null;
    }
  }

  @override
  void dispose() {
    for (final controller in _scoreControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addRound() async {
    setState(() {
      _roundError = null;
      _actionError = null;
    });
    final message = await widget.controller.addRound(
      [for (final controller in _scoreControllers) controller.text],
    );
    if (!mounted) return;
    if (message != null) {
      setState(() => _roundError = message);
      return;
    }
    for (final controller in _scoreControllers) {
      controller.clear();
    }
    setState(() => _roundError = null);
  }

  Future<void> _undo() async {
    setState(() => _actionError = null);
    final message = await widget.controller.undoLastRound();
    if (!mounted) return;
    if (message != null) {
      setState(() => _actionError = message);
    }
  }

  Future<void> _finish() async {
    setState(() => _actionError = null);
    final message = await widget.controller.finishActiveSession();
    if (!mounted) return;
    if (message != null) {
      setState(() => _actionError = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final session = controller.activeSession;
    if (session == null) {
      return const Center(
        child: Text(
          '当前没有进行中的对局',
          key: Key('session-empty'),
        ),
      );
    }
    final game = controller.activeGame;
    if (game == null) {
      return const Center(child: Text('找不到这局对应的游戏。'));
    }
    final theme = Theme.of(context);
    final score = computeSessionScore(session: session, game: game);
    final winners = [
      for (final index in score.winnerIndices) session.players[index],
    ];

    return SingleChildScrollView(
      key: const Key('session-pane'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            game.name,
            key: const Key('session-game-name'),
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(scoreModeLabel(game.lowScoreWins)),
          const SizedBox(height: 4),
          Text(session.players.join(' · ')),
          const SizedBox(height: 14),
          Text('本轮分数', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (var index = 0; index < session.players.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextField(
                key: Key('score-input-$index'),
                controller: _scoreControllers[index],
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${session.players[index]} 的分数',
                  hintText: '0–999',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          const SizedBox(height: 4),
          FilledButton.icon(
            key: const Key('add-round-button'),
            onPressed: _addRound,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('记录这一轮'),
          ),
          if (_roundError != null) ...[
            const SizedBox(height: 8),
            Text(
              _roundError!,
              key: const Key('round-error'),
            ),
          ],
          const SizedBox(height: 16),
          Text('当前总分与名次', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (var index = 0; index < session.players.length; index++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      session.players[index],
                      key: Key('session-player-$index'),
                    ),
                  ),
                  const Text('总分 '),
                  Text(
                    '${score.totals[index]}',
                    key: Key('session-total-$index'),
                  ),
                  const SizedBox(width: 12),
                  const Text('名次 '),
                  Text(
                    score.hasRounds ? '${score.ranks[index]}' : '—',
                    key: Key('session-rank-$index'),
                  ),
                ],
              ),
            ),
          if (score.hasRounds) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Text('领先：'),
                Text(
                  winners.join('、'),
                  key: const Key('session-winner'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text('轮次记录', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          if (session.rounds.isEmpty)
            const Text(
              '尚未记录任何一轮',
              key: Key('session-no-rounds'),
            )
          else
            Column(
              key: const Key('session-rounds'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < session.rounds.length; index++)
                  Text(
                    '第 ${index + 1} 轮：${[
                      for (var player = 0;
                          player < session.rounds[index].scores.length;
                          player++)
                        '${session.players[player]} ${session.rounds[index].scores[player]}',
                    ].join(' / ')}',
                    key: Key('round-row-${index + 1}'),
                  ),
              ],
            ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const Key('undo-round-button'),
                onPressed: _undo,
                child: const Text('撤回上一轮'),
              ),
              FilledButton(
                key: const Key('finish-session-button'),
                onPressed: _finish,
                child: const Text('结算本局'),
              ),
            ],
          ),
          if (_actionError != null) ...[
            const SizedBox(height: 8),
            Text(
              _actionError!,
              key: const Key('session-action-error'),
            ),
          ],
        ],
      ),
    );
  }
}
