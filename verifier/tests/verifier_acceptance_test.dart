import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shidian_score/scoreboard_app.dart';

import 'support/hidden_score_repository.dart';

void main() {
  Future<void> useViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> pumpApp(
    WidgetTester tester,
    HiddenScoreRepository repository, {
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

  int playerFieldCount(WidgetTester tester) {
    var count = 0;
    while (find.byKey(Key('player-name-$count')).evaluate().isNotEmpty) {
      count += 1;
    }
    return count;
  }

  Future<void> configurePlayers(
    WidgetTester tester,
    List<String> names,
  ) async {
    var count = playerFieldCount(tester);
    while (count < names.length) {
      await tapKey(tester, 'game-detail-add-player');
      count += 1;
    }
    while (count > names.length) {
      await tapKey(tester, 'game-detail-remove-player');
      count -= 1;
    }
    for (var index = 0; index < names.length; index++) {
      await tester.enterText(
        find.byKey(Key('player-name-$index')),
        names[index],
      );
      await tester.pump();
    }
  }

  Future<void> startSession(
    WidgetTester tester, {
    required String gameId,
    required List<String> names,
  }) async {
    await openGame(tester, gameId);
    await configurePlayers(tester, names);
    await tapKey(tester, 'session-setup-confirm');
  }

  Future<void> addRound(WidgetTester tester, List<String> scores) async {
    for (var index = 0; index < scores.length; index++) {
      await tester.enterText(
        find.byKey(Key('score-input-$index')),
        scores[index],
      );
      await tester.pump();
    }
    await tapKey(tester, 'add-round-button');
  }

  testWidgets('hidden: game library search, category and empty state',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());

    expect(find.byKey(const Key('game-search')), findsOneWidget);
    expect(textOfKey(tester, 'game-count'), '共 6 款');

    await tester.enterText(find.byKey(const Key('game-search')), '布偶');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-card-HGM-19247-002')), findsOneWidget);
    expect(textOfKey(tester, 'game-count'), '共 1 款');

    await tester.enterText(find.byKey(const Key('game-search')), '');
    await tester.pumpAndSettle();
    await tapKey(tester, 'game-category-strategy');
    expect(textOfKey(tester, 'game-count'), '共 2 款');

    await tapKey(tester, 'game-category-all');
    await tester.enterText(find.byKey(const Key('game-search')), '完全没有的游戏');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-empty')), findsOneWidget);
  });

  testWidgets('hidden: game detail shows player limits and scoring mode',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());

    await openGame(tester, 'HGM-19247-001');
    expect(find.byKey(const Key('game-detail')), findsOneWidget);
    expect(textOfKey(tester, 'game-detail-name'), '雨棚快线');
    expect(textOfKey(tester, 'game-detail-players'), '2–5 人');
    expect(textOfKey(tester, 'game-detail-mode'), '高分获胜');
    await tapKey(tester, 'session-setup-cancel');
    expect(find.byKey(const Key('game-detail')), findsNothing);
  });

  testWidgets('hidden: session setup rejects blank, duplicate and count errors',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await openGame(tester, 'HGM-19247-001');

    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('player-name-0')), 'Qing');
    await tester.enterText(find.byKey(const Key('player-name-1')), 'qing');
    await tester.pump();
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    await tapKey(tester, 'game-detail-remove-player');
    await tester.enterText(find.byKey(const Key('player-name-0')), '青禾');
    await tester.pump();
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'game-detail-add-player');
    }
    expect(find.byKey(const Key('player-name-4')), findsOneWidget);
    await tapKey(tester, 'game-detail-add-player');
    expect(find.byKey(const Key('player-name-5')), findsNothing);
    await tapKey(tester, 'session-setup-cancel');
  });

  testWidgets('hidden: a valid setup opens the active session', (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());

    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚'],
    );
    expect(find.byKey(const Key('game-detail')), findsNothing);
    expect(textOfKey(tester, 'session-game-name'), '雨棚快线');
    expect(find.byKey(const Key('score-input-0')), findsOneWidget);
    expect(find.byKey(const Key('session-empty')), findsNothing);
  });

  testWidgets('hidden: round input rejects invalid values and keeps totals',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚'],
    );

    await addRound(tester, ['abc', '5']);
    expect(find.byKey(const Key('round-error')), findsOneWidget);
    expect(find.byKey(const Key('round-row-1')), findsNothing);
    expect(textOfKey(tester, 'session-total-0'), '0');

    await addRound(tester, ['-1', '5']);
    expect(find.byKey(const Key('round-error')), findsOneWidget);
    expect(find.byKey(const Key('round-row-1')), findsNothing);

    await addRound(tester, ['1.5', '5']);
    expect(find.byKey(const Key('round-row-1')), findsNothing);

    await addRound(tester, ['0', '999']);
    expect(find.byKey(const Key('round-error')), findsNothing);
    expect(find.byKey(const Key('round-row-1')), findsOneWidget);
    expect(textOfKey(tester, 'session-total-0'), '0');
    expect(textOfKey(tester, 'session-total-1'), '999');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-winner'), '阿岚');
  });

  testWidgets('hidden: high-score rounds update totals, ranks and winner',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚'],
    );

    await addRound(tester, ['12', '8']);
    expect(textOfKey(tester, 'session-total-0'), '12');
    expect(textOfKey(tester, 'session-total-1'), '8');
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '2');
    expect(textOfKey(tester, 'session-winner'), '青禾');

    await addRound(tester, ['3', '10']);
    expect(textOfKey(tester, 'session-total-0'), '15');
    expect(textOfKey(tester, 'session-total-1'), '18');
    expect(textOfKey(tester, 'session-rank-0'), '2');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-winner'), '阿岚');
    expect(find.byKey(const Key('round-row-2')), findsOneWidget);
  });

  testWidgets('hidden: low-score game orders lower totals first',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-004',
      names: ['青禾', '阿岚', '小满'],
    );

    await addRound(tester, ['8', '5', '7']);
    expect(textOfKey(tester, 'session-total-0'), '8');
    expect(textOfKey(tester, 'session-total-1'), '5');
    expect(textOfKey(tester, 'session-total-2'), '7');
    expect(textOfKey(tester, 'session-rank-0'), '3');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-rank-2'), '2');
    expect(textOfKey(tester, 'session-winner'), '阿岚');

    await addRound(tester, ['3', '7', '4']);
    expect(textOfKey(tester, 'session-total-0'), '11');
    expect(textOfKey(tester, 'session-total-1'), '12');
    expect(textOfKey(tester, 'session-total-2'), '11');
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '3');
    expect(textOfKey(tester, 'session-rank-2'), '1');
    expect(textOfKey(tester, 'session-winner'), '青禾、小满');
  });

  testWidgets('hidden: tied leaders share rank and skip the next rank',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚', '小满'],
    );

    await addRound(tester, ['10', '10', '5']);
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-rank-2'), '3');
    expect(textOfKey(tester, 'session-winner'), '青禾、阿岚');
  });

  testWidgets('hidden: undo restores totals and removes the last round',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚'],
    );
    await addRound(tester, ['10', '2']);
    await addRound(tester, ['3', '4']);
    expect(textOfKey(tester, 'session-total-0'), '13');
    expect(textOfKey(tester, 'session-total-1'), '6');

    await tapKey(tester, 'undo-round-button');
    expect(find.byKey(const Key('round-row-2')), findsNothing);
    expect(find.byKey(const Key('round-row-1')), findsOneWidget);
    expect(textOfKey(tester, 'session-total-0'), '10');
    expect(textOfKey(tester, 'session-total-1'), '2');
    expect(textOfKey(tester, 'session-winner'), '青禾');
  });

  testWidgets('hidden: finish needs a round and moves the session to history',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-003',
      names: ['青禾', '阿岚'],
    );

    await tapKey(tester, 'finish-session-button');
    expect(find.byKey(const Key('session-action-error')), findsOneWidget);
    expect(find.byKey(const Key('session-game-name')), findsOneWidget);

    await addRound(tester, ['7', '2']);
    await tapKey(tester, 'finish-session-button');
    expect(find.byKey(const Key('history-entry-0')), findsOneWidget);
    await tapKey(tester, 'history-entry-0');
    expect(find.byKey(const Key('history-detail')), findsOneWidget);
    expect(textOfKey(tester, 'history-detail-game'), '窄巷词牌');
    expect(textOfKey(tester, 'history-detail-winner'), '青禾');
    expect(find.byKey(const Key('score-input-0')), findsNothing);
    await tapKey(tester, 'history-detail-close');
  });

  testWidgets('hidden: initial history is newest first and detail is read-only',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await tapKey(tester, 'nav-history');

    expect(find.byKey(const Key('history-entry-0')), findsOneWidget);
    await tapKey(tester, 'history-entry-0');
    expect(textOfKey(tester, 'history-detail-game'), '雨棚快线');
    expect(textOfKey(tester, 'history-detail-winner'), '青禾');
    expect(textOfKey(tester, 'history-total-0'), '14');
    expect(textOfKey(tester, 'history-total-1'), '13');
    expect(textOfKey(tester, 'history-total-2'), '9');
    expect(textOfKey(tester, 'history-rank-0'), '1');
    expect(find.byKey(const Key('score-input-0')), findsNothing);
    await tapKey(tester, 'history-detail-close');
  });

  testWidgets('hidden: rounds and history persist across a fresh app',
      (tester) async {
    await useViewport(tester);
    final repository = HiddenScoreRepository();
    await pumpApp(tester, repository);
    await startSession(
      tester,
      gameId: 'HGM-19247-005',
      names: ['青禾', '阿岚'],
    );
    await addRound(tester, ['5', '2']);

    await pumpApp(tester, repository);
    await tapKey(tester, 'nav-session');
    expect(textOfKey(tester, 'session-game-name'), '纸灯集市');
    expect(textOfKey(tester, 'session-total-0'), '5');
    expect(textOfKey(tester, 'session-winner'), '青禾');
    expect(repository.saveCalls, greaterThan(0));

    await tapKey(tester, 'finish-session-button');
    await pumpApp(tester, repository);
    await tapKey(tester, 'nav-history');
    await tapKey(tester, 'history-entry-0');
    expect(textOfKey(tester, 'history-detail-game'), '纸灯集市');
    await tapKey(tester, 'history-detail-close');
  });

  testWidgets('hidden: a second session is blocked while one is active',
      (tester) async {
    await useViewport(tester);
    await pumpApp(tester, HiddenScoreRepository());
    await startSession(
      tester,
      gameId: 'HGM-19247-001',
      names: ['青禾', '阿岚'],
    );

    await tapKey(tester, 'nav-games');
    await openGame(tester, 'HGM-19247-004');
    await configurePlayers(tester, ['阿岚', '小满', '青禾']);
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);
    await tapKey(tester, 'session-setup-cancel');

    await tapKey(tester, 'nav-session');
    expect(textOfKey(tester, 'session-game-name'), '雨棚快线');
  });

  testWidgets('hidden: loading indicator and load-error retry', (tester) async {
    await useViewport(tester);

    final gate = Completer<void>();
    final loadingRepository = HiddenScoreRepository()..loadGate = gate;
    await pumpApp(tester, loadingRepository, settle: false);
    expect(find.byKey(const Key('app-loading')), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-search')), findsOneWidget);

    final errorRepository = HiddenScoreRepository()..loadFailuresRemaining = 1;
    await pumpApp(tester, errorRepository);
    expect(find.byKey(const Key('app-error')), findsOneWidget);
    await tapKey(tester, 'app-retry-button');
    expect(errorRepository.loadCalls, 2);
    expect(find.byKey(const Key('game-search')), findsOneWidget);
  });

  testWidgets('hidden: empty active and history states are explicit',
      (tester) async {
    await useViewport(tester);
    await pumpApp(
      tester,
      HiddenScoreRepository(seed: hiddenEmptyScoreSnapshot()),
    );

    await tapKey(tester, 'nav-session');
    expect(find.byKey(const Key('session-empty')), findsOneWidget);
    await tapKey(tester, 'nav-history');
    expect(find.byKey(const Key('history-empty')), findsOneWidget);
  });
}
