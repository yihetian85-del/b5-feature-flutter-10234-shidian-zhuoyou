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
