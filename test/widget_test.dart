import 'package:cashflow_india/core/audio/sound_service.dart';
import 'package:cashflow_india/features/game/data/repositories/local_game_storage_repository.dart';
import 'package:cashflow_india/features/game/presentation/widgets/animated_board_view.dart';
import 'package:cashflow_india/features/tracker/data/repositories/local_transaction_repository.dart';
import 'package:cashflow_india/features/tracker/presentation/widgets/tracker_charts.dart';
import 'package:cashflow_india/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

CashflowIndiaApp _testApp({SoundService? soundService}) {
  return CashflowIndiaApp(
    soundService: soundService ?? NoopSoundService(),
    gameStorageRepository: InMemoryGameStorageRepository(),
    transactionRepository: InMemoryTransactionRepository(),
  );
}

void main() {
  testWidgets('lobby toggles EN/HI, 202/Practice toggles, Solo mode, and launches game', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('Cashflow India'), findsOneWidget);
    expect(find.text('Pass & Play Lobby'), findsOneWidget);
    expect(find.byKey(const Key('hard_mode_202_toggle')), findsOneWidget);
    expect(find.byKey(const Key('practice_mode_toggle')), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    expect(find.text('कैशफ्लो इंडिया'), findsOneWidget);
    expect(find.text('पास एंड प्ले लॉबी'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 Player (Solo)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profession_dropdown_0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Total Expenses:'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profession_dropdown_0')));
    await tester.pumpAndSettle();
    expect(find.text('Random Profession'), findsWidgets);
    expect(find.textContaining('Janitor'), findsOneWidget);
    expect(find.textContaining('Secretary'), findsOneWidget);
    expect(find.textContaining('Truck Driver'), findsOneWidget);
    await tester.tap(find.textContaining('Janitor').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('start_game_button')));
    await tester.tap(find.byKey(const Key('start_game_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedBoardView), findsOneWidget);
    expect(find.byKey(const Key('roll_one_die_button')), findsOneWidget);
    expect(find.byKey(const Key('view_statement_button')), findsOneWidget);
    expect(find.byKey(const Key('app_bar_statement_button')), findsOneWidget);
    expect(find.byKey(const Key('sound_toggle_button')), findsOneWidget);
  });

  testWidgets('Daily Tracker tab adds transaction and updates charts', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_tracker_tab')));
    await tester.pumpAndSettle();

    expect(find.text('Daily Finance Tracker'), findsOneWidget);
    expect(find.byType(TrackerChartsCard), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_transaction_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('tx_title_input')),
      'Dividend Payout',
    );
    await tester.enterText(find.byKey(const Key('tx_amount_input')), '5000');
    await tester.tap(find.byKey(const Key('tx_save_button')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Dividend Payout'),
      250,
      scrollable: find.descendant(
        of: find.byKey(const Key('daily_tracker_list')),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Dividend Payout'), findsOneWidget);
    expect(find.text('₹5,000'), findsWidgets);
  });

  testWidgets(
    'vs AI shows AI badge, mute toggle works, and AppBar Statement is always clickable',
    (tester) async {
      final sound = NoopSoundService();
      await tester.pumpWidget(_testApp(soundService: sound));
      await tester.pumpAndSettle();

      await tester.tap(find.text('vs AI'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('start_game_button')));
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('(AI)'), findsOneWidget);

      expect(sound.isMuted, isFalse);
      await tester.tap(find.byKey(const Key('sound_toggle_button')));
      await tester.pumpAndSettle();
      expect(sound.isMuted, isTrue);

      await tester.tap(find.byKey(const Key('app_bar_statement_button')));
      await tester.pumpAndSettle();
      expect(find.text('Income Statement'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Balance Sheet'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Balance Sheet'), findsOneWidget);
    },
  );

  testWidgets(
    'players icon opens status dialog and confirms before starting new game',
    (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('start_game_button')));
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('players_status_button')));
      await tester.pumpAndSettle();

      expect(find.text('Players & Turn Order'), findsOneWidget);
      expect(find.text('Pass & Play Lobby'), findsNothing);

      await tester.tap(find.byKey(const Key('open_new_game_confirm_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Start a new game? Current progress will be lost.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('new_game_cancel_button')));
      await tester.pumpAndSettle();

      expect(find.text('Players & Turn Order'), findsOneWidget);
      await tester.tap(find.byKey(const Key('players_status_close_button')));
      await tester.pumpAndSettle();
      expect(find.byType(AnimatedBoardView), findsOneWidget);

      await tester.tap(find.byKey(const Key('language_toggle_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('players_status_button')));
      await tester.pumpAndSettle();
      expect(find.text('खिलाड़ी और बारी क्रम'), findsOneWidget);

      await tester.tap(find.byKey(const Key('open_new_game_confirm_button')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'क्या आप नया खेल शुरू करना चाहते हैं? वर्तमान प्रगति खो जाएगी।',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('new_game_confirm_button')));
      await tester.pumpAndSettle();
      expect(find.text('पास एंड प्ले लॉबी'), findsOneWidget);
    },
  );
}
