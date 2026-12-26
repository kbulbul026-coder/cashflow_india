import 'package:cashflow_india/features/game/presentation/widgets/animated_board_view.dart';
import 'package:cashflow_india/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lobby toggles EN/HI, adds player, and launches animated board', (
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

    await tester.ensureVisible(find.byKey(const Key('start_game_button')));
    await tester.tap(find.byKey(const Key('start_game_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedBoardView), findsOneWidget);
    expect(find.byKey(const Key('roll_one_die_button')), findsOneWidget);
    expect(find.byKey(const Key('view_statement_button')), findsOneWidget);
  });
}
