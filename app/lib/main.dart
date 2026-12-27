library;

import 'package:material_ui/material_ui.dart';

import 'scoreboard_app.dart';

void main() {
  runApp(ScoreboardApp(repository: LocalScoreRepository()));
}
