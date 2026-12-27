library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import 'alt_workspace.dart';

class AltSessionPage extends StatefulWidget {
  const AltSessionPage({
    super.key,
    required this.workspace,
    required this.state,
  });

  final AltScoreWorkspace workspace;
  final AltScoreState state;

  @override
  State<AltSessionPage> createState() => _AltSessionPageState();
}

class _AltSessionPageState extends State<AltSessionPage> {
  late List<TextEditingController> _scoreControllers;
  String? _roundError;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _scoreControllers = List.generate(
      widget.state.activeSession?.players.length ?? 0,
      (_) => TextEditingController(),
    );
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
    final error = await widget.workspace.addRound(
      [for (final controller in _scoreControllers) controller.text],
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _roundError = error);
      return;
    }
    for (final controller in _scoreControllers) {
      controller.clear();
    }
    setState(() => _roundError = null);
  }

  Future<void> _undo() async {
    setState(() => _actionError = null);
    final error = await widget.workspace.undoLastRound();
    if (!mounted) return;
    if (error != null) setState(() => _actionError = error);
  }

  Future<void> _finish() async {
    setState(() => _actionError = null);
    final error = await widget.workspace.finishActiveSession();
    if (!mounted) return;
    if (error != null) setState(() => _actionError = error);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.state.activeSession;
    if (session == null) {
      return const Center(
        child: Text(
          '当前没有进行中的对局',
          key: Key('session-empty'),
        ),
      );
    }
    final game = widget.state.activeGame;
    if (game == null) {
      return const Center(child: Text('找不到这局对应的游戏。'));
    }
    final result = computeSessionScore(session: session, game: game);
    final theme = Theme.of(context);
    final winners = [
      for (final index in result.winnerIndices) session.players[index],
    ];

    return SingleChildScrollView(
      key: const Key('session-pane'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    key: const Key('session-game-name'),
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    children: [
                      Text(scoreModeLabel(game.lowScoreWins)),
                      Text(session.players.join(' · ')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('记分', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (var index = 0; index < session.players.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: TextField(
                        key: Key('score-input-$index'),
                        controller: _scoreControllers[index],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: '${session.players[index]} 的分数',
                          hintText: '0–999',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('名次', style: theme.textTheme.titleMedium),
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
                          Text(
                            '${result.totals[index]}',
                            key: Key('session-total-$index'),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            result.hasRounds ? '${result.ranks[index]}' : '—',
                            key: Key('session-rank-$index'),
                          ),
                        ],
                      ),
                    ),
                  if (result.hasRounds) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('领先：'),
                        Expanded(
                          child: Text(
                            winners.join('、'),
                            key: const Key('session-winner'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('轮次', style: theme.textTheme.titleMedium),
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
                        for (var roundIndex = 0;
                            roundIndex < session.rounds.length;
                            roundIndex++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              [
                                '第 ${roundIndex + 1} 轮',
                                for (var player = 0;
                                    player < session.rounds[roundIndex].scores.length;
                                    player++)
                                  '${session.players[player]} ${session.rounds[roundIndex].scores[player]}',
                              ].join(' · '),
                              key: Key('round-row-${roundIndex + 1}'),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
