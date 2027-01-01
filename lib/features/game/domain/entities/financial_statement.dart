class FinancialStatement {
  const FinancialStatement({
    required this.salary,
    required this.passiveIncome,
    this.taxes = 0,
    this.homeLoanEmi = 0,
    this.carLoanEmi = 0,
    this.educationLoanEmi = 0,
    this.creditCardEmi = 0,
    this.otherExpenses = 0,
    this.perChildExpense = 0,
    this.childCount = 0,
    this.bankLoanPrincipal = 0,
    this.totalExpensesOverride,
  });

  final int salary;
  final int passiveIncome;
  final int taxes;
  final int homeLoanEmi;
  final int carLoanEmi;
  final int educationLoanEmi;
  final int creditCardEmi;
  final int otherExpenses;
  final int perChildExpense;
  final int childCount;
  final int bankLoanPrincipal;
  final int? totalExpensesOverride;

  int get childExpenses => perChildExpense * childCount;

  /// Bank loans carry 10% monthly interest per Cashflow rules.
  int get bankLoanPayment => (bankLoanPrincipal * 0.10).round();

  int get totalExpenses =>
      totalExpensesOverride ??
      (taxes +
          homeLoanEmi +
          carLoanEmi +
          educationLoanEmi +
          creditCardEmi +
          otherExpenses +
          childExpenses +
          bankLoanPayment);

  int get totalIncome => salary + passiveIncome;

  int get monthlyCashFlow => totalIncome - totalExpenses;

  bool get canEscapeRatRace => passiveIncome > totalExpenses;

  int get fastTrackPassiveIncome => passiveIncome * 100;

  int get charityCost => (totalIncome * 0.10).round();

  FinancialStatement copyWith({
    int? salary,
    int? passiveIncome,
    int? taxes,
    int? homeLoanEmi,
    int? carLoanEmi,
    int? educationLoanEmi,
    int? creditCardEmi,
    int? otherExpenses,
    int? perChildExpense,
    int? childCount,
    int? bankLoanPrincipal,
    int? totalExpensesOverride,
  }) {
    return FinancialStatement(
      salary: salary ?? this.salary,
      passiveIncome: passiveIncome ?? this.passiveIncome,
      taxes: taxes ?? this.taxes,
      homeLoanEmi: homeLoanEmi ?? this.homeLoanEmi,
      carLoanEmi: carLoanEmi ?? this.carLoanEmi,
      educationLoanEmi: educationLoanEmi ?? this.educationLoanEmi,
      creditCardEmi: creditCardEmi ?? this.creditCardEmi,
      otherExpenses: otherExpenses ?? this.otherExpenses,
      perChildExpense: perChildExpense ?? this.perChildExpense,
      childCount: childCount ?? this.childCount,
      bankLoanPrincipal: bankLoanPrincipal ?? this.bankLoanPrincipal,
      totalExpensesOverride:
          totalExpensesOverride ?? this.totalExpensesOverride,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FinancialStatement &&
        other.salary == salary &&
        other.passiveIncome == passiveIncome &&
        other.taxes == taxes &&
        other.homeLoanEmi == homeLoanEmi &&
        other.carLoanEmi == carLoanEmi &&
        other.educationLoanEmi == educationLoanEmi &&
        other.creditCardEmi == creditCardEmi &&
        other.otherExpenses == otherExpenses &&
        other.perChildExpense == perChildExpense &&
        other.childCount == childCount &&
        other.bankLoanPrincipal == bankLoanPrincipal &&
        other.totalExpensesOverride == totalExpensesOverride;
  }

  @override
  int get hashCode => Object.hash(
        salary,
        passiveIncome,
        taxes,
        homeLoanEmi,
        carLoanEmi,
        educationLoanEmi,
        creditCardEmi,
        otherExpenses,
        perChildExpense,
        childCount,
        bankLoanPrincipal,
        totalExpensesOverride,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'salary': salary,
        'passiveIncome': passiveIncome,
        'taxes': taxes,
        'homeLoanEmi': homeLoanEmi,
        'carLoanEmi': carLoanEmi,
        'educationLoanEmi': educationLoanEmi,
        'creditCardEmi': creditCardEmi,
        'otherExpenses': otherExpenses,
        'perChildExpense': perChildExpense,
        'childCount': childCount,
        'bankLoanPrincipal': bankLoanPrincipal,
        'totalExpensesOverride': totalExpensesOverride,
      };

  factory FinancialStatement.fromJson(Map<String, dynamic> json) {
    return FinancialStatement(
      salary: (json['salary'] as num).toInt(),
      passiveIncome: (json['passiveIncome'] as num).toInt(),
      taxes: (json['taxes'] as num?)?.toInt() ?? 0,
      homeLoanEmi: (json['homeLoanEmi'] as num?)?.toInt() ?? 0,
      carLoanEmi: (json['carLoanEmi'] as num?)?.toInt() ?? 0,
      educationLoanEmi: (json['educationLoanEmi'] as num?)?.toInt() ?? 0,
      creditCardEmi: (json['creditCardEmi'] as num?)?.toInt() ?? 0,
      otherExpenses: (json['otherExpenses'] as num?)?.toInt() ?? 0,
      perChildExpense: (json['perChildExpense'] as num?)?.toInt() ?? 0,
      childCount: (json['childCount'] as num?)?.toInt() ?? 0,
      bankLoanPrincipal: (json['bankLoanPrincipal'] as num?)?.toInt() ?? 0,
      totalExpensesOverride: (json['totalExpensesOverride'] as num?)?.toInt(),
    );
  }
}
