import 'package:cashflow_india/core/utils/inr_formatter.dart';
import 'package:cashflow_india/features/game/domain/entities/balance_sheet.dart';
import 'package:cashflow_india/features/game/domain/entities/financial_statement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FinancialStatement', () {
    test('calculates monthly cash flow and keeps player in Rat Race when passive <= expenses', () {
      const statement = FinancialStatement(
        salary: 85000,
        passiveIncome: 12000,
        totalExpenses: 62000,
      );

      expect(statement.totalIncome, 97000);
      expect(statement.monthlyCashFlow, 35000);
      expect(statement.canEscapeRatRace, isFalse);
      expect(statement.fastTrackPassiveIncome, 1200000);
    });

    test('triggers escape condition when passive income exceeds total expenses', () {
      const statement = FinancialStatement(
        salary: 85000,
        passiveIncome: 65000,
        totalExpenses: 62000,
      );

      expect(statement.monthlyCashFlow, 88000);
      expect(statement.canEscapeRatRace, isTrue);
      expect(statement.fastTrackPassiveIncome, 6500000);
    });
  });

  group('BalanceSheet', () {
    test('computes asset, liability, and net worth totals', () {
      const sheet = BalanceSheet(
        assets: <BalanceSheetEntry>[
          BalanceSheetEntry(name: 'Mutual Funds', amount: 250000),
          BalanceSheetEntry(name: 'Rental Flat', amount: 2000000),
        ],
        liabilities: <BalanceSheetEntry>[
          BalanceSheetEntry(name: 'Home Loan', amount: 1500000),
        ],
      );

      expect(sheet.totalAssets, 2250000);
      expect(sheet.totalLiabilities, 1500000);
      expect(sheet.netWorth, 750000);
    });
  });

  group('formatInr', () {
    test('formats values using Indian rupee grouping', () {
      expect(formatInr(125000), '₹1,25,000');
      expect(formatInr(85000), '₹85,000');
    });
  });
}
