class FinancialStatement {
  const FinancialStatement({
    required this.salary,
    required this.passiveIncome,
    required this.totalExpenses,
  });

  final int salary;
  final int passiveIncome;
  final int totalExpenses;

  int get totalIncome => salary + passiveIncome;

  int get monthlyCashFlow => totalIncome - totalExpenses;

  bool get canEscapeRatRace => passiveIncome > totalExpenses;

  int get fastTrackPassiveIncome => passiveIncome * 100;

  FinancialStatement copyWith({
    int? salary,
    int? passiveIncome,
    int? totalExpenses,
  }) {
    return FinancialStatement(
      salary: salary ?? this.salary,
      passiveIncome: passiveIncome ?? this.passiveIncome,
      totalExpenses: totalExpenses ?? this.totalExpenses,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FinancialStatement &&
        other.salary == salary &&
        other.passiveIncome == passiveIncome &&
        other.totalExpenses == totalExpenses;
  }

  @override
  int get hashCode => Object.hash(salary, passiveIncome, totalExpenses);
}
