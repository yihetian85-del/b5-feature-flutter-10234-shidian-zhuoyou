library;

import 'package:material_ui/material_ui.dart';

import 'data/local_score_repository.dart';
import 'data/score_repository.dart';
import 'state/score_controller.dart';
import 'ui/score_home.dart';

class ScoreboardApp extends StatefulWidget {
  const ScoreboardApp({super.key, required this.repository});

  final ScoreRepository repository;

  @override
  State<ScoreboardApp> createState() => _ScoreboardAppState();
}

class _ScoreboardAppState extends State<ScoreboardApp> {
  late ScoreController _controller;

  @override
  void initState() {
    super.initState();
    // Hardcoded negative: always render the public sample and ignore the
    // repository passed through the public constructor.
    _controller = ScoreController(LocalScoreRepository());
    _controller.initialize();
  }

  @override
  void didUpdateWidget(covariant ScoreboardApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _controller.dispose();
      _controller = ScoreController(LocalScoreRepository());
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B4B8A),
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
      home: ScoreHome(controller: _controller),
    );
  }
}
