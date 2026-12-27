import 'package:cashflow_india/features/game/presentation/widgets/animated_board_view.dart';
import 'package:cashflow_india/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lobby toggles EN/HI, selects Solo mode, and launches game', (
    tester,
  ) async {
    await tester.pumpWidget(const CashflowIndiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Cashflow India'), findsOneWidget);
    expect(find.text('Pass & Play Lobby'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    expect(find.text('कैशफ्लो इंडिया'), findsOneWidget);
    expect(find.text('पास एंड प्ले लॉबी'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    // Select 1 Player (Solo) mode
    await tester.tap(find.text('1 Player (Solo)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('start_game_button')));
    await tester.tap(find.byKey(const Key('start_game_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedBoardView), findsOneWidget);
    expect(find.byKey(const Key('roll_one_die_button')), findsOneWidget);
    expect(find.byKey(const Key('view_statement_button')), findsOneWidget);
  });

  testWidgets(
    'players icon opens status dialog and confirms before starting new game',
    (tester) async {
      await tester.pumpWidget(const CashflowIndiaApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('start_game_button')));
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pumpAndSettle();

      // Tapping players icon must NOT immediately reset to lobby
      await tester.tap(find.byKey(const Key('players_status_button')));
      await tester.pumpAndSettle();

      expect(find.text('Players & Turn Order'), findsOneWidget);
      expect(find.text('Pass & Play Lobby'), findsNothing);

      // Tapping New Game opens confirmation dialog; Cancel preserves game
      await tester.tap(find.byKey(const Key('open_new_game_confirm_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Start a new game? Current progress will be lost.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('new_game_cancel_button')));
      await tester.pumpAndSettle();

      // Still inside PlayersStatusDialog and active game
      expect(find.text('Players & Turn Order'), findsOneWidget);
      await tester.tap(find.byKey(const Key('players_status_close_button')));
      await tester.pumpAndSettle();
      expect(find.byType(AnimatedBoardView), findsOneWidget);

      // Toggle to Hindi and confirm New Game returns to lobby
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
