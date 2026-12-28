import 'package:cashflow_india/core/audio/sound_service.dart';
import 'package:cashflow_india/features/game/presentation/widgets/animated_board_view.dart';
import 'package:cashflow_india/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lobby toggles EN/HI, selects Solo mode, and launches game', (
    tester,
  ) async {
    await tester.pumpWidget(
      CashflowIndiaApp(soundService: NoopSoundService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cashflow India'), findsOneWidget);
    expect(find.text('Pass & Play Lobby'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    expect(find.text('कैशफ्लो इंडिया'), findsOneWidget);
    expect(find.text('पास एंड प्ले लॉबी'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 Player (Solo)'));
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

  testWidgets(
    'vs AI shows AI badge, mute toggle works, and AppBar Statement is always clickable',
    (tester) async {
      final sound = NoopSoundService();
      await tester.pumpWidget(CashflowIndiaApp(soundService: sound));
      await tester.pumpAndSettle();

      await tester.tap(find.text('vs AI'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('start_game_button')));
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pumpAndSettle();

      // AI badge visible on player chip
      expect(find.textContaining('(AI)'), findsOneWidget);

      // Mute toggle flips SoundService mute state
      expect(sound.isMuted, isFalse);
      await tester.tap(find.byKey(const Key('sound_toggle_button')));
      await tester.pumpAndSettle();
      expect(sound.isMuted, isTrue);

      // AppBar Statement button opens FinancialStatementSheet cleanly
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
      await tester.pumpWidget(
        CashflowIndiaApp(soundService: NoopSoundService()),
      );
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
