import 'balance_sheet.dart';
import 'financial_statement.dart';

class Profession {
  const Profession({
    required this.id,
    required this.titleKey,
    required this.salary,
    required this.taxes,
    required this.homeLoanEmi,
    required this.carLoanEmi,
    required this.educationLoanEmi,
    required this.creditCardEmi,
    required this.otherExpenses,
    required this.perChildExpense,
    required this.initialSavings,
    required this.homeLoanPrincipal,
    required this.carLoanPrincipal,
    required this.educationLoanPrincipal,
    required this.creditCardPrincipal,
  });

  final String id;
  final String titleKey;
  final int salary;
  final int taxes;
  final int homeLoanEmi;
  final int carLoanEmi;
  final int educationLoanEmi;
  final int creditCardEmi;
  final int otherExpenses;
  final int perChildExpense;
  final int initialSavings;
  final int homeLoanPrincipal;
  final int carLoanPrincipal;
  final int educationLoanPrincipal;
  final int creditCardPrincipal;

  FinancialStatement toInitialStatement() {
    return FinancialStatement(
      salary: salary,
      taxes: taxes,
      homeLoanEmi: homeLoanEmi,
      carLoanEmi: carLoanEmi,
      educationLoanEmi: educationLoanEmi,
      creditCardEmi: creditCardEmi,
      otherExpenses: otherExpenses,
      perChildExpense: perChildExpense,
      passiveIncome: 0,
      childCount: 0,
      bankLoanPrincipal: 0,
    );
  }

  BalanceSheet toInitialBalanceSheet() {
    final liabilities = <LiabilityEntry>[];
    if (homeLoanPrincipal > 0) {
      liabilities.add(
        LiabilityEntry(
          id: 'home_loan',
          titleKey: 'liabilityHomeLoan',
          amount: homeLoanPrincipal,
          type: LiabilityType.homeLoan,
        ),
      );
    }
    if (carLoanPrincipal > 0) {
      liabilities.add(
        LiabilityEntry(
          id: 'car_loan',
          titleKey: 'liabilityCarLoan',
          amount: carLoanPrincipal,
          type: LiabilityType.carLoan,
        ),
      );
    }
    if (educationLoanPrincipal > 0) {
      liabilities.add(
        LiabilityEntry(
          id: 'education_loan',
          titleKey: 'liabilityEducationLoan',
          amount: educationLoanPrincipal,
          type: LiabilityType.educationLoan,
        ),
      );
    }
    if (creditCardPrincipal > 0) {
      liabilities.add(
        LiabilityEntry(
          id: 'credit_card',
          titleKey: 'liabilityCreditCard',
          amount: creditCardPrincipal,
          type: LiabilityType.creditCard,
        ),
      );
    }
    return BalanceSheet(
      assets: const <OwnedAsset>[],
      liabilities: liabilities,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Profession && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
