library;

import 'package:material_ui/material_ui.dart';

import '../models/score_models.dart';
import '../state/score_controller.dart';
import 'game_detail_dialog.dart';

class GameLibraryView extends StatefulWidget {
  const GameLibraryView({super.key, required this.controller});

  final ScoreController controller;

  @override
  State<GameLibraryView> createState() => _GameLibraryViewState();
}

class _GameLibraryViewState extends State<GameLibraryView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.gameQuery);
  }

  @override
  void didUpdateWidget(covariant GameLibraryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _searchController.text = widget.controller.gameQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openGame(ScoreGame game) async {
    await showDialog<void>(
      context: context,
      builder: (_) => GameDetailDialog(
        controller: widget.controller,
        game: game,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final games = controller.visibleGames;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            key: const Key('game-search'),
            controller: _searchController,
            onChanged: controller.setGameQuery,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: '搜索游戏名或玩法关键词',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final entry in categoryLabels.entries)
                ChoiceChip(
                  key: Key('game-category-${entry.key}'),
                  label: Text(entry.value),
                  selected: controller.gameCategory == entry.key,
                  onSelected: (_) => controller.setGameCategory(entry.key),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Text(
            '共 ${games.length} 款',
            key: const Key('game-count'),
            style: theme.textTheme.labelLarge,
          ),
        ),
        Expanded(
          child: games.isEmpty
              ? const Center(
                  child: Text(
                    '没有符合条件的游戏',
                    key: Key('game-empty'),
                  ),
                )
              : ListView.builder(
                  key: const Key('game-list'),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: InkWell(
                        key: Key('game-card-${game.id}'),
                        onTap: () => _openGame(game),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(game.name, style: theme.textTheme.titleMedium),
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
