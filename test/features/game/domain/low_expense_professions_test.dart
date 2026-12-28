import 'package:cashflow_india/features/game/data/game_catalog.dart';
import 'package:cashflow_india/features/game/domain/entities/profession.dart';
import 'package:flutter_test/flutter_test.dart';

Profession _findProfession(String id) {
  return GameCatalog.professions.firstWhere((p) => p.id == id);
}

void main() {
  group('Low-Expense Professions', () {
    test('Janitor has lowest expenses, no education loan, and accurate cash flow', () {
      final janitor = _findProfession('janitor');
      final stmt = janitor.toInitialStatement();
      final sheet = janitor.toInitialBalanceSheet();

      expect(stmt.salary, 28000);
      expect(stmt.totalExpenses, 16000);
      expect(stmt.monthlyCashFlow, 12000);
      expect(janitor.initialSavings, 25000);
      expect(janitor.educationLoanEmi, 0);
      expect(sheet.totalLiabilities, 605000);
      expect(stmt.canEscapeRatRace, isFalse);

      final escaped = stmt.copyWith(passiveIncome: 16001);
      expect(escaped.canEscapeRatRace, isTrue);
      expect(escaped.fastTrackPassiveIncome, 1600100);
    });

    test('Secretary has modest salary, low expenses, and accurate escape target', () {
      final secretary = _findProfession('secretary');
      final stmt = secretary.toInitialStatement();
      final sheet = secretary.toInitialBalanceSheet();

      expect(stmt.salary, 40000);
      expect(stmt.totalExpenses, 28000);
      expect(stmt.monthlyCashFlow, 12000);
      expect(secretary.initialSavings, 30000);
      expect(sheet.totalLiabilities, 1180000);
      expect(stmt.copyWith(passiveIncome: 28000).canEscapeRatRace, isFalse);
      expect(stmt.copyWith(passiveIncome: 28001).canEscapeRatRace, isTrue);
    });

    test('Truck Driver has modest salary, no education loan, and accurate totals', () {
      final driver = _findProfession('truck_driver');
      final stmt = driver.toInitialStatement();
      final sheet = driver.toInitialBalanceSheet();

      expect(stmt.salary, 48000);
      expect(stmt.totalExpenses, 33000);
      expect(stmt.monthlyCashFlow, 15000);
      expect(driver.initialSavings, 35000);
      expect(driver.educationLoanEmi, 0);
      expect(sheet.totalLiabilities, 1310000);
      expect(stmt.copyWith(passiveIncome: 33001).canEscapeRatRace, isTrue);
    });

    test('Low-expense professions all have lower expenses than Teacher', () {
      final teacherExpenses =
          _findProfession('teacher').toInitialStatement().totalExpenses;
      expect(
        _findProfession('janitor').toInitialStatement().totalExpenses,
        lessThan(teacherExpenses),
      );
      expect(
        _findProfession('secretary').toInitialStatement().totalExpenses,
        lessThan(teacherExpenses),
      );
      expect(
        _findProfession('truck_driver').toInitialStatement().totalExpenses,
        lessThan(teacherExpenses),
      );
    });
  });
}
