library;

import 'package:flutter/foundation.dart';

import '../data/score_repository.dart';
import '../models/score_models.dart';

class ScoreController extends ChangeNotifier {
  ScoreController(this.repository);

  final ScoreRepository repository;

  ScoreSnapshot? _snapshot;
  bool _loading = true;
  String? _loadError;
  int _tabIndex = 0;
  String _gameQuery = '';
  String _gameCategory = categoryAll;
  bool _disposed = false;

  bool get loading => _loading;
  String? get loadError => _loadError;
  int get tabIndex => _tabIndex;
  String get gameQuery => _gameQuery;
  String get gameCategory => _gameCategory;
  ScoreSnapshot? get snapshot => _snapshot;

  ScoreSession? get activeSession => _snapshot?.activeSession;
  List<ScoreSession> get history => _snapshot?.finishedSessions ?? const [];
  ScoreGame? get activeGame {
    final session = activeSession;
    if (session == null) return null;
    return _snapshot?.gameById(session.gameId);
  }

  List<ScoreGame> get visibleGames {
    final current = _snapshot;
    if (current == null) return const [];
    final needle = _gameQuery.trim().toLowerCase();
    return current.games.where((game) {
      if (_gameCategory != categoryAll && game.category != _gameCategory) {
        return false;
      }
      if (needle.isEmpty) return true;
      final categoryLabel = categoryLabels[game.category] ?? '';
      return '${game.name} ${game.summary} $categoryLabel'
          .toLowerCase()
          .contains(needle);
    }).toList(growable: false);
  }

  Future<void> initialize() async {
    _loading = true;
    _loadError = null;
    _safeNotify();
    try {
      final loaded = await repository.load();
      if (_disposed) return;
      _snapshot = loaded;
      _loading = false;
    } catch (error) {
      if (_disposed) return;
      _loading = false;
      _loadError = _messageFor(error);
    }
    _safeNotify();
  }

  Future<void> retry() => initialize();

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    _safeNotify();
  }

  void setGameQuery(String value) {
    if (_gameQuery == value) return;
    _gameQuery = value;
    _safeNotify();
  }

  void setGameCategory(String value) {
    if (_gameCategory == value) return;
    _gameCategory = value;
    _safeNotify();
  }

  Future<String?> startSession({
    required String gameId,
    required List<String> rawPlayerNames,
  }) async {
    final current = _snapshot;
    final game = current?.gameById(gameId);
    if (current == null || game == null) return '游戏不存在。';
    if (current.activeSession != null) {
      return '已有一局正在进行，请先结算当前对局。';
    }
    if (rawPlayerNames.length < game.minPlayers ||
        rawPlayerNames.length > game.maxPlayers) {
      return '${game.name} 需要 ${game.minPlayers}–${game.maxPlayers} 位玩家。';
    }
    final players = [for (final name in rawPlayerNames) name.trim()];
    if (players.any((name) => name.isEmpty)) return '玩家名字不能为空。';
    final normalized = <String>{};
    for (final name in players) {
      if (!normalized.add(name.toLowerCase())) {
        return '玩家名字不能重复。';
      }
    }
    final started = DateTime.now().toUtc();
    final session = ScoreSession(
      id: 'GS-${started.microsecondsSinceEpoch}',
      gameId: game.id,
      players: List.unmodifiable(players),
      rounds: const [],
      finished: false,
      createdAt: started,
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
    final current = _snapshot;
    final session = current?.activeSession;
    if (current == null || session == null) return '当前没有进行中的对局。';
    if (rawScores.length != session.players.length) return '请为每位玩家填写本轮分数。';
    final scores = <int>[];
    for (final raw in rawScores) {
      final text = raw.trim();
      final value = int.tryParse(text);
      if (value == null || value < 0 || value > 999) {
        return '每轮分数必须是 0–999 的整数。';
      }
      scores.add(value);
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
    final current = _snapshot;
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
    final current = _snapshot;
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
      return _messageFor(error);
    }
    if (_disposed) return null;
    _snapshot = next;
    if (tabIndex != null) _tabIndex = tabIndex;
    _safeNotify();
    return null;
  }

  String _messageFor(Object error) {
    final text = error.toString();
    if (text.isEmpty) return '操作没有完成，请稍后再试。';
    return text;
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
