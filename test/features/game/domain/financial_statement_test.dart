import 'package:cashflow_india/core/utils/inr_formatter.dart';
import 'package:cashflow_india/features/game/domain/entities/balance_sheet.dart';
import 'package:cashflow_india/features/game/domain/entities/deal_card.dart';
import 'package:cashflow_india/features/game/domain/entities/financial_statement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FinancialStatement', () {
    test(
      'calculates monthly cash flow and keeps player in Rat Race when passive <= expenses',
      () {
        const statement = FinancialStatement(
          salary: 85000,
          passiveIncome: 12000,
          taxes: 12000,
          homeLoanEmi: 22000,
          carLoanEmi: 8000,
          educationLoanEmi: 5000,
          creditCardEmi: 3000,
          otherExpenses: 12000,
        );

        expect(statement.totalIncome, 97000);
        expect(statement.totalExpenses, 62000);
        expect(statement.monthlyCashFlow, 35000);
        expect(statement.canEscapeRatRace, isFalse);
        expect(statement.fastTrackPassiveIncome, 1200000);
      },
    );

    test(
      'triggers escape condition when passive income exceeds total expenses',
      () {
        const statement = FinancialStatement(
          salary: 85000,
          passiveIncome: 65000,
          totalExpensesOverride: 62000,
        );

        expect(statement.monthlyCashFlow, 88000);
        expect(statement.canEscapeRatRace, isTrue);
        expect(statement.fastTrackPassiveIncome, 6500000);
      },
    );

    test('includes child expenses and 10% monthly bank loan interest', () {
      const statement = FinancialStatement(
        salary: 100000,
        passiveIncome: 0,
        otherExpenses: 40000,
        perChildExpense: 8000,
        childCount: 2,
        bankLoanPrincipal: 30000,
      );

      expect(statement.childExpenses, 16000);
      expect(statement.bankLoanPayment, 3000);
      expect(statement.totalExpenses, 59000);
      expect(statement.monthlyCashFlow, 41000);
    });
  });

  group('BalanceSheet', () {
    test('computes asset, liability, and net worth totals', () {
      const sheet = BalanceSheet(
        assets: <OwnedAsset>[
          OwnedAsset(
            id: 'a1',
            cardId: 'c1',
            titleKey: 'sdNiftySipTitle',
            category: AssetCategory.mutualFund,
            cost: 250000,
            downPayment: 250000,
            mortgage: 0,
            monthlyCashFlow: 2500,
          ),
          OwnedAsset(
            id: 'a2',
            cardId: 'c2',
            titleKey: 'sd1BhkPuneTitle',
            category: AssetCategory.realEstate,
            cost: 2000000,
            downPayment: 500000,
            mortgage: 1500000,
            monthlyCashFlow: 15000,
          ),
        ],
        liabilities: <LiabilityEntry>[
          LiabilityEntry(
            id: 'l1',
            titleKey: 'liabilityHomeLoan',
            amount: 1500000,
            type: LiabilityType.homeLoan,
          ),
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
