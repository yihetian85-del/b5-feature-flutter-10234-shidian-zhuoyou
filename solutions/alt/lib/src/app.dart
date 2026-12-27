library;

import 'package:material_ui/material_ui.dart';

import 'alt/alt_shell.dart';
import 'alt/alt_workspace.dart';
import 'data/score_repository.dart';

class ScoreboardApp extends StatefulWidget {
  const ScoreboardApp({super.key, required this.repository});

  final ScoreRepository repository;

  @override
  State<ScoreboardApp> createState() => _ScoreboardAppState();
}

class _ScoreboardAppState extends State<ScoreboardApp> {
  late AltScoreWorkspace _workspace;

  @override
  void initState() {
    super.initState();
    _workspace = AltScoreWorkspace(widget.repository);
    _workspace.initialize();
  }

  @override
  void didUpdateWidget(covariant ScoreboardApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _workspace.dispose();
      _workspace = AltScoreWorkspace(widget.repository);
      _workspace.initialize();
    }
  }

  @override
  void dispose() {
    _workspace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF7B4F2A),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: '拾点桌游角',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      ),
      home: AltScoreShell(workspace: _workspace),
    );
  }
}
