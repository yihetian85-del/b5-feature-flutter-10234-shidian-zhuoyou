library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import '../state/score_controller.dart';

class GameDetailDialog extends StatefulWidget {
  const GameDetailDialog({
    super.key,
    required this.controller,
    required this.game,
  });

  final ScoreController controller;
  final ScoreGame game;

  @override
  State<GameDetailDialog> createState() => _GameDetailDialogState();
}

class _GameDetailDialogState extends State<GameDetailDialog> {
  late final List<TextEditingController> _players;
  String? _error;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _players = List.generate(
      widget.game.minPlayers,
      (_) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (final controller in _players) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addPlayer() {
    if (_players.length >= widget.game.maxPlayers || _submitting) return;
    setState(() {
      _players.add(TextEditingController());
      _error = null;
    });
  }

  void _removePlayer() {
    if (_players.length <= 1 || _submitting) return;
    setState(() {
      _players.removeLast().dispose();
      _error = null;
    });
  }

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final message = await widget.controller.startSession(
      gameId: widget.game.id,
      rawPlayerNames: [for (final controller in _players) controller.text],
    );
    if (!mounted) return;
    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _submitting = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = widget.game;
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
              Text('玩家', style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              for (var index = 0; index < _players.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: TextField(
                    key: Key('player-name-$index'),
                    controller: _players[index],
                    enabled: !_submitting,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: '玩家 ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    key: const Key('game-detail-add-player'),
                    onPressed: _players.length >= game.maxPlayers || _submitting
                        ? null
                        : _addPlayer,
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text('添加玩家'),
                  ),
                  TextButton.icon(
                    key: const Key('game-detail-remove-player'),
                    onPressed:
                        _players.length <= 1 || _submitting ? null : _removePlayer,
                    icon: const Icon(Icons.remove_circle_outline, size: 18),
                    label: const Text('移除末位'),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    key: const Key('session-setup-error'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(
                    key: const Key('session-setup-cancel'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  FilledButton(
                    key: const Key('session-setup-confirm'),
                    onPressed: _submitting ? null : _confirm,
                    child: Text(_submitting ? '开局中…' : '开始对局'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
