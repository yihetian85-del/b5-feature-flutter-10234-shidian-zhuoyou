library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import 'alt_workspace.dart';

class AltGameLibrary extends StatefulWidget {
  const AltGameLibrary({
    super.key,
    required this.workspace,
    required this.state,
  });

  final AltScoreWorkspace workspace;
  final AltScoreState state;

  @override
  State<AltGameLibrary> createState() => _AltGameLibraryState();
}

class _AltGameLibraryState extends State<AltGameLibrary> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.state.gameQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openGame(ScoreGame game) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.86,
          child: Material(
            key: const Key('game-detail'),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            clipBehavior: Clip.antiAlias,
            child: _AltGameSetup(
              workspace: widget.workspace,
              game: game,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = widget.state.visibleGames;
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('game-search'),
                  controller: _searchController,
                  onChanged: widget.workspace.setGameQuery,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: '搜索游戏名或玩法关键词',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final entry in categoryLabels.entries)
                      ChoiceChip(
                        key: Key('game-category-${entry.key}'),
                        label: Text(entry.value),
                        selected: widget.state.gameCategory == entry.key,
                        onSelected: (_) =>
                            widget.workspace.setGameCategory(entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '共 ${games.length} 款',
                  key: const Key('game-count'),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
        if (games.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                '没有符合条件的游戏',
                key: Key('game-empty'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            sliver: SliverList.builder(
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: scheme.surface,
                  child: InkWell(
                    key: Key('game-card-${game.id}'),
                    onTap: () => _openGame(game),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 10,
                            runSpacing: 2,
                            children: [
                              Text(categoryLabels[game.category] ?? game.category),
                              Text('${game.minPlayers}–${game.maxPlayers} 人'),
                              Text(scoreModeLabel(game.lowScoreWins)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(game.summary),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _AltGameSetup extends StatefulWidget {
  const _AltGameSetup({
    required this.workspace,
    required this.game,
  });

  final AltScoreWorkspace workspace;
  final ScoreGame game;

  @override
  State<_AltGameSetup> createState() => _AltGameSetupState();
}

class _AltGameSetupState extends State<_AltGameSetup> {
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

  Future<void> _start() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final message = await widget.workspace.startSession(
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('游戏详情', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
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
          Text(game.summary, key: const Key('game-detail-summary')),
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
                onPressed:
                    _submitting ? null : () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
              FilledButton(
                key: const Key('session-setup-confirm'),
                onPressed: _submitting ? null : _start,
                child: Text(_submitting ? '开局中…' : '开始对局'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
