import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shidian_score/scoreboard_app.dart';

class VisibleScoreRepository implements ScoreRepository {
  VisibleScoreRepository({ScoreSnapshot? seed})
      : snapshot = seed ?? sampleScoreSnapshot();

  ScoreSnapshot snapshot;
  Completer<void>? loadGate;
  int loadFailuresRemaining = 0;
  int saveCalls = 0;

  @override
  Future<ScoreSnapshot> load() async {
    final gate = loadGate;
    if (gate != null) await gate.future;
    if (loadFailuresRemaining > 0) {
      loadFailuresRemaining -= 1;
      throw StateError('测试用加载失败');
    }
    return snapshot;
  }

  @override
  Future<void> save(ScoreSnapshot next) async {
    saveCalls += 1;
    snapshot = next;
  }
}

Future<void> useScoreViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> pumpScoreApp(
  WidgetTester tester,
  ScoreRepository repository, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ScoreboardApp(key: UniqueKey(), repository: repository),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String textOfKey(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data ?? '';
}

Future<void> openGame(WidgetTester tester, String gameId) async {
  await tapKey(tester, 'game-card-$gameId');
}

Future<void> addPlayer(WidgetTester tester) async {
  await tapKey(tester, 'game-detail-add-player');
}

Future<void> removePlayer(WidgetTester tester) async {
  await tapKey(tester, 'game-detail-remove-player');
}

Future<void> fillPlayerNames(
  WidgetTester tester,
  List<String> names,
) async {
  for (var index = 0; index < names.length; index++) {
    await tester.enterText(find.byKey(Key('player-name-$index')), names[index]);
    await tester.pump();
  }
}

Future<void> startSession(
  WidgetTester tester, {
  required String gameId,
  required List<String> names,
}) async {
  await openGame(tester, gameId);
  await fillPlayerNames(tester, names);
  await tapKey(tester, 'session-setup-confirm');
}

Future<void> addScoreRound(
  WidgetTester tester,
  List<String> scores,
) async {
  for (var index = 0; index < scores.length; index++) {
    await tester.enterText(find.byKey(Key('score-input-$index')), scores[index]);
    await tester.pump();
  }
  await tapKey(tester, 'add-round-button');
}
