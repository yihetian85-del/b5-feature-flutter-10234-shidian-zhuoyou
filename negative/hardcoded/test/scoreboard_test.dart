import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shidian_score/scoreboard_app.dart';

import 'support/score_test_harness.dart';

void main() {
  testWidgets('game library searches, filters and shows an empty state',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());

    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.byKey(const Key('game-search')), findsOneWidget);
    expect(textOfKey(tester, 'game-count'), '共 8 款');

    await tester.enterText(find.byKey(const Key('game-search')), '词');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-card-GM-10234-003')), findsOneWidget);
    expect(textOfKey(tester, 'game-count'), '共 1 款');

    await tester.enterText(find.byKey(const Key('game-search')), '');
    await tester.pumpAndSettle();
    await tapKey(tester, 'game-category-strategy');
    expect(textOfKey(tester, 'game-count'), '共 3 款');

    await tapKey(tester, 'game-category-all');
    await tester.enterText(find.byKey(const Key('game-search')), '不存在的游戏');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-empty')), findsOneWidget);
  });

  testWidgets('game detail shows limits and validates player forms',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());

    await openGame(tester, 'GM-10234-001');
    expect(find.byKey(const Key('game-detail')), findsOneWidget);
    expect(textOfKey(tester, 'game-detail-name'), '环城快线');
    expect(textOfKey(tester, 'game-detail-players'), '2–4 人');
    expect(textOfKey(tester, 'game-detail-mode'), '高分获胜');
    expect(find.byKey(const Key('player-name-0')), findsOneWidget);
    expect(find.byKey(const Key('player-name-1')), findsOneWidget);

    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    await fillPlayerNames(tester, ['甲', '甲']);
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    await removePlayer(tester);
    await tester.enterText(find.byKey(const Key('player-name-0')), '甲');
    await tester.pump();
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);

    await addPlayer(tester);
    await addPlayer(tester);
    await addPlayer(tester);
    expect(find.byKey(const Key('player-name-3')), findsOneWidget);
    await addPlayer(tester);
    expect(find.byKey(const Key('player-name-4')), findsNothing);

    await tapKey(tester, 'session-setup-cancel');
    expect(find.byKey(const Key('game-detail')), findsNothing);
  });

  testWidgets('valid setup starts a session and switches to its tab',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());

    await startSession(
      tester,
      gameId: 'GM-10234-001',
      names: ['阿青', '小满'],
    );
    expect(find.byKey(const Key('game-detail')), findsNothing);
    expect(textOfKey(tester, 'session-game-name'), '环城快线');
    expect(find.byKey(const Key('score-input-0')), findsOneWidget);
    expect(find.byKey(const Key('session-empty')), findsNothing);
  });

  testWidgets('round entry rejects invalid values and accepts 0 and 999',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await startSession(
      tester,
      gameId: 'GM-10234-001',
      names: ['阿青', '小满'],
    );

    await addScoreRound(tester, ['abc', '5']);
    expect(find.byKey(const Key('round-error')), findsOneWidget);
    expect(find.byKey(const Key('round-row-1')), findsNothing);
    expect(textOfKey(tester, 'session-total-0'), '0');

    await addScoreRound(tester, ['-1', '5']);
    expect(find.byKey(const Key('round-error')), findsOneWidget);
    expect(find.byKey(const Key('round-row-1')), findsNothing);

    await addScoreRound(tester, ['0', '999']);
    expect(find.byKey(const Key('round-error')), findsNothing);
    expect(find.byKey(const Key('round-row-1')), findsOneWidget);
    expect(textOfKey(tester, 'session-total-0'), '0');
    expect(textOfKey(tester, 'session-total-1'), '999');
    expect(textOfKey(tester, 'session-winner'), '小满');
  });

  testWidgets('high-score rounds update totals, ranks and winner',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await startSession(
      tester,
      gameId: 'GM-10234-001',
      names: ['阿青', '小满'],
    );

    await addScoreRound(tester, ['12', '8']);
    expect(textOfKey(tester, 'session-total-0'), '12');
    expect(textOfKey(tester, 'session-total-1'), '8');
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '2');
    expect(textOfKey(tester, 'session-winner'), '阿青');

    await addScoreRound(tester, ['3', '10']);
    expect(textOfKey(tester, 'session-total-0'), '15');
    expect(textOfKey(tester, 'session-total-1'), '18');
    expect(textOfKey(tester, 'session-rank-0'), '2');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-winner'), '小满');
    expect(find.byKey(const Key('round-row-2')), findsOneWidget);
  });

  testWidgets('low-score game prefers the lower total', (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await startSession(
      tester,
      gameId: 'GM-10234-004',
      names: ['阿青', '小满'],
    );

    await addScoreRound(tester, ['8', '5']);
    expect(textOfKey(tester, 'session-rank-0'), '2');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-winner'), '小满');

    await addScoreRound(tester, ['3', '7']);
    expect(textOfKey(tester, 'session-total-0'), '11');
    expect(textOfKey(tester, 'session-total-1'), '12');
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '2');
    expect(textOfKey(tester, 'session-winner'), '阿青');
  });

  testWidgets('tied leaders share rank and skip the next rank',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await openGame(tester, 'GM-10234-001');
    await addPlayer(tester);
    await fillPlayerNames(tester, ['阿青', '小满', '阿岚']);
    await tapKey(tester, 'session-setup-confirm');

    await addScoreRound(tester, ['10', '10', '5']);
    expect(textOfKey(tester, 'session-rank-0'), '1');
    expect(textOfKey(tester, 'session-rank-1'), '1');
    expect(textOfKey(tester, 'session-rank-2'), '3');
    expect(textOfKey(tester, 'session-winner'), '阿青、小满');
  });

  testWidgets('undo removes the last round and restores totals',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await startSession(
      tester,
      gameId: 'GM-10234-001',
      names: ['阿青', '小满'],
    );
    await addScoreRound(tester, ['10', '2']);
    await addScoreRound(tester, ['3', '4']);
    expect(textOfKey(tester, 'session-total-0'), '13');
    expect(textOfKey(tester, 'session-total-1'), '6');
    expect(find.byKey(const Key('round-row-2')), findsOneWidget);

    await tapKey(tester, 'undo-round-button');
    expect(find.byKey(const Key('round-row-2')), findsNothing);
    expect(find.byKey(const Key('round-row-1')), findsOneWidget);
    expect(textOfKey(tester, 'session-total-0'), '10');
    expect(textOfKey(tester, 'session-total-1'), '2');
    expect(textOfKey(tester, 'session-winner'), '阿青');
  });

  testWidgets('finishing needs a round and history detail is read-only',
      (tester) async {
    await useScoreViewport(tester);
    final repository = LocalScoreRepository();
    await pumpScoreApp(tester, repository);
    await startSession(
      tester,
      gameId: 'GM-10234-003',
      names: ['阿青', '小满'],
    );

    await tapKey(tester, 'finish-session-button');
    expect(find.byKey(const Key('session-action-error')), findsOneWidget);
    expect(find.byKey(const Key('session-game-name')), findsOneWidget);

    await addScoreRound(tester, ['5', '2']);
    await tapKey(tester, 'finish-session-button');
    expect(find.byKey(const Key('history-entry-0')), findsOneWidget);
    expect(find.byKey(const Key('session-game-name')), findsNothing);

    await tapKey(tester, 'history-entry-0');
    expect(find.byKey(const Key('history-detail')), findsOneWidget);
    expect(textOfKey(tester, 'history-detail-game'), '灯下拾词');
    expect(textOfKey(tester, 'history-detail-winner'), '阿青');
    expect(find.byKey(const Key('score-input-0')), findsNothing);
    await tapKey(tester, 'history-detail-close');

    await tapKey(tester, 'nav-session');
    expect(find.byKey(const Key('session-empty')), findsOneWidget);
  });

  testWidgets('existing history is newest first and detail shows scoring',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await tapKey(tester, 'nav-history');

    expect(find.byKey(const Key('history-entry-0')), findsOneWidget);
    expect(find.byKey(const Key('history-entry-1')), findsOneWidget);
    await tapKey(tester, 'history-entry-0');
    expect(textOfKey(tester, 'history-detail-game'), '环城快线');
    expect(textOfKey(tester, 'history-detail-winner'), '玩家乙、玩家丙');
    expect(textOfKey(tester, 'history-total-0'), '21');
    expect(textOfKey(tester, 'history-rank-0'), '3');
    expect(find.byKey(const Key('score-input-0')), findsNothing);
    await tapKey(tester, 'history-detail-close');
  });

  testWidgets('rounds and finished history survive a fresh app with the same repository',
      (tester) async {
    await useScoreViewport(tester);
    final repository = LocalScoreRepository();
    await pumpScoreApp(tester, repository);
    await startSession(
      tester,
      gameId: 'GM-10234-003',
      names: ['阿青', '小满'],
    );
    await addScoreRound(tester, ['5', '2']);

    await pumpScoreApp(tester, repository);
    await tapKey(tester, 'nav-session');
    expect(textOfKey(tester, 'session-game-name'), '灯下拾词');
    expect(textOfKey(tester, 'session-total-0'), '5');
    expect(textOfKey(tester, 'session-winner'), '阿青');

    await tapKey(tester, 'finish-session-button');
    await pumpScoreApp(tester, repository);
    await tapKey(tester, 'nav-history');
    await tapKey(tester, 'history-entry-0');
    expect(textOfKey(tester, 'history-detail-game'), '灯下拾词');
    await tapKey(tester, 'history-detail-close');
  });

  testWidgets('a second session cannot start while one is active',
      (tester) async {
    await useScoreViewport(tester);
    await pumpScoreApp(tester, LocalScoreRepository());
    await startSession(
      tester,
      gameId: 'GM-10234-001',
      names: ['阿青', '小满'],
    );

    await tapKey(tester, 'nav-games');
    await openGame(tester, 'GM-10234-004');
    await fillPlayerNames(tester, ['阿岚', '小禾']);
    await tapKey(tester, 'session-setup-confirm');
    expect(find.byKey(const Key('session-setup-error')), findsOneWidget);
    await tapKey(tester, 'session-setup-cancel');

    await tapKey(tester, 'nav-session');
    expect(textOfKey(tester, 'session-game-name'), '环城快线');
  });

  testWidgets('loading indicator and load-error retry work',
      (tester) async {
    await useScoreViewport(tester);
    final gate = Completer<void>();
    final loadingRepository = VisibleScoreRepository()..loadGate = gate;
    await pumpScoreApp(tester, loadingRepository, settle: false);
    expect(find.byKey(const Key('app-loading')), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-search')), findsOneWidget);

    final errorRepository = VisibleScoreRepository()
      ..loadFailuresRemaining = 1;
    await pumpScoreApp(tester, errorRepository);
    expect(find.byKey(const Key('app-error')), findsOneWidget);
    await tapKey(tester, 'app-retry-button');
    expect(find.byKey(const Key('game-search')), findsOneWidget);
  });

  testWidgets('empty active, history and search states are explicit',
      (tester) async {
    await useScoreViewport(tester);
    final sample = sampleScoreSnapshot();
    final repository = VisibleScoreRepository(
      seed: ScoreSnapshot(games: sample.games, sessions: const []),
    );
    await pumpScoreApp(tester, repository);

    await tapKey(tester, 'nav-session');
    expect(find.byKey(const Key('session-empty')), findsOneWidget);
    await tapKey(tester, 'nav-history');
    expect(find.byKey(const Key('history-empty')), findsOneWidget);
    await tapKey(tester, 'nav-games');
    await tester.enterText(
      find.byKey(const Key('game-search')),
      '完全找不到的游戏',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('game-empty')), findsOneWidget);
  });
}
