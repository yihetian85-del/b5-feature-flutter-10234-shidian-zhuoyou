library;

import 'package:flutter/foundation.dart';

import '../data/score_repository.dart';
import '../models/score_models.dart';

class AltScoreState {
  const AltScoreState({
    required this.snapshot,
    required this.loading,
    required this.loadError,
    required this.tabIndex,
    required this.gameQuery,
    required this.gameCategory,
  });

  const AltScoreState.initial()
      : snapshot = null,
        loading = true,
        loadError = null,
        tabIndex = 0,
        gameQuery = '',
        gameCategory = categoryAll;

  final ScoreSnapshot? snapshot;
  final bool loading;
  final String? loadError;
  final int tabIndex;
  final String gameQuery;
  final String gameCategory;

  AltScoreState copyWith({
    ScoreSnapshot? snapshot,
    bool? loading,
    String? loadError,
    bool clearLoadError = false,
    int? tabIndex,
    String? gameQuery,
    String? gameCategory,
  }) {
    return AltScoreState(
      snapshot: snapshot ?? this.snapshot,
      loading: loading ?? this.loading,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      tabIndex: tabIndex ?? this.tabIndex,
      gameQuery: gameQuery ?? this.gameQuery,
      gameCategory: gameCategory ?? this.gameCategory,
    );
  }

  List<ScoreGame> get visibleGames {
    final current = snapshot;
    if (current == null) return const [];
    final needle = gameQuery.trim().toLowerCase();
    return current.games.where((game) {
      if (gameCategory != categoryAll && game.category != gameCategory) {
        return false;
      }
      if (needle.isEmpty) return true;
      return '${game.name} ${game.summary} ${categoryLabels[game.category] ?? ''}'
          .toLowerCase()
          .contains(needle);
    }).toList(growable: false);
  }

  ScoreSession? get activeSession => snapshot?.activeSession;
  List<ScoreSession> get history => snapshot?.finishedSessions ?? const [];
  ScoreGame? get activeGame {
    final active = activeSession;
    if (active == null) return null;
    return snapshot?.gameById(active.gameId);
  }
}

/// Immutable-state alternative to the reference ChangeNotifier controller.
class AltScoreWorkspace {
  AltScoreWorkspace(this.repository);

  final ScoreRepository repository;
  final ValueNotifier<AltScoreState> value =
      ValueNotifier<AltScoreState>(const AltScoreState.initial());

  bool _disposed = false;

  Future<void> initialize() async {
    value.value = value.value.copyWith(loading: true, clearLoadError: true);
    try {
      final loaded = await repository.load();
      if (_disposed) return;
      value.value = value.value.copyWith(snapshot: loaded, loading: false);
    } catch (error) {
      if (_disposed) return;
      value.value = value.value.copyWith(
        loading: false,
        loadError: error.toString(),
      );
    }
  }

  Future<void> retry() => initialize();

  void setTab(int index) {
    if (value.value.tabIndex == index) return;
    value.value = value.value.copyWith(tabIndex: index);
  }

  void setGameQuery(String query) {
    if (value.value.gameQuery == query) return;
    value.value = value.value.copyWith(gameQuery: query);
  }

  void setGameCategory(String category) {
    if (value.value.gameCategory == category) return;
    value.value = value.value.copyWith(gameCategory: category);
  }

  Future<String?> startSession({
    required String gameId,
    required List<String> rawPlayerNames,
  }) async {
    final state = value.value;
    final current = state.snapshot;
    final game = current?.gameById(gameId);
    if (current == null || game == null) return '游戏不存在。';
    if (current.activeSession != null) return '已有一局正在进行，请先结算当前对局。';
    if (rawPlayerNames.length < game.minPlayers ||
        rawPlayerNames.length > game.maxPlayers) {
      return '${game.name} 需要 ${game.minPlayers}–${game.maxPlayers} 位玩家。';
    }
    final names = [for (final name in rawPlayerNames) name.trim()];
    if (names.any((name) => name.isEmpty)) return '玩家名字不能为空。';
    final seen = <String>{};
    for (final name in names) {
      if (!seen.add(name.toLowerCase())) return '玩家名字不能重复。';
    }
    final now = DateTime.now().toUtc();
    final session = ScoreSession(
      id: 'ALT-${now.microsecondsSinceEpoch}',
      gameId: game.id,
      players: List.unmodifiable(names),
      rounds: const [],
      finished: false,
      createdAt: now,
      finishedAt: null,
    );
    return _commit(
      ScoreSnapshot(
        games: current.games,
        sessions: [...current.sessions, session],
      ),
      tabIndex: 1,
    );
  }

  Future<String?> addRound(List<String> rawScores) async {
    final state = value.value;
    final current = state.snapshot;
    final session = current?.activeSession;
    if (current == null || session == null) return '当前没有进行中的对局。';
    if (rawScores.length != session.players.length) return '请为每位玩家填写本轮分数。';
    final scores = <int>[];
    for (final raw in rawScores) {
      final parsed = int.tryParse(raw.trim());
      if (parsed == null || parsed < 0 || parsed > 999) {
        return '每轮分数必须是 0–999 的整数。';
      }
      scores.add(parsed);
    }
    final updated = session.copyWith(
      rounds: [...session.rounds, ScoreRound(scores: List.unmodifiable(scores))],
    );
    return _commit(
      ScoreSnapshot(
        games: current.games,
        sessions: [
          for (final item in current.sessions)
            if (item.id == session.id) updated else item,
        ],
      ),
    );
  }

  Future<String?> undoLastRound() async {
    final state = value.value;
    final current = state.snapshot;
    final session = current?.activeSession;
    if (current == null || session == null) return '当前没有进行中的对局。';
    if (session.rounds.isEmpty) return '当前没有可撤回的轮次。';
    final updated = session.copyWith(
      rounds: session.rounds.sublist(0, session.rounds.length - 1),
    );
    return _commit(
      ScoreSnapshot(
        games: current.games,
        sessions: [
          for (final item in current.sessions)
            if (item.id == session.id) updated else item,
        ],
      ),
    );
  }

  Future<String?> finishActiveSession() async {
    final state = value.value;
    final current = state.snapshot;
    final session = current?.activeSession;
    if (current == null || session == null) return '当前没有进行中的对局。';
    if (session.rounds.isEmpty) return '至少记录一轮成绩后才能结算。';
    final finished = session.copyWith(
      finished: true,
      finishedAt: DateTime.now().toUtc(),
    );
    return _commit(
      ScoreSnapshot(
        games: current.games,
        sessions: [
          for (final item in current.sessions)
            if (item.id == session.id) finished else item,
        ],
      ),
      tabIndex: 2,
    );
  }

  Future<String?> _commit(ScoreSnapshot next, {int? tabIndex}) async {
    try {
      await repository.save(next);
    } catch (error) {
      return error.toString();
    }
    if (_disposed) return null;
    value.value = value.value.copyWith(
      snapshot: next,
      tabIndex: tabIndex,
    );
    return null;
  }

  void dispose() {
    _disposed = true;
    value.dispose();
  }
}
