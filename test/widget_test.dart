import 'package:cashflow_india/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders INR statements and toggles between English and Hindi', (
    tester,
  ) async {
    await tester.pumpWidget(const CashflowIndiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Cashflow India'), findsOneWidget);
    expect(find.text('Income Statement'), findsOneWidget);
    expect(find.text('Balance Sheet'), findsOneWidget);
    expect(find.text('₹35,000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_button')));
    await tester.pumpAndSettle();

    expect(find.text('कैशफ्लो इंडिया'), findsOneWidget);
    expect(find.text('आय विवरण'), findsOneWidget);
    expect(find.text('बैलेंस शीट'), findsOneWidget);

    final nextTurnButton = find.byKey(const Key('next_turn_button'));
    await tester.ensureVisible(nextTurnButton);
    await tester.pumpAndSettle();
    await tester.tap(nextTurnButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Priya'), findsOneWidget);
  });
}
