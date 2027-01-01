import '../entities/finance_transaction.dart';

class TrackerSummary {
  const TrackerSummary({
    required this.earnedIncome,
    required this.passiveIncome,
    required this.expenses,
    required this.assetPurchases,
  });

  final int earnedIncome;
  final int passiveIncome;
  final int expenses;
  final int assetPurchases;

  int get totalIncome => earnedIncome + passiveIncome;

  int get totalOutflow => expenses + assetPurchases;

  int get currentBalance => totalIncome - totalOutflow;
}

class TrackerCalculator {
  const TrackerCalculator._();

  static TrackerSummary summarize(List<FinanceTransaction> transactions) {
    var earned = 0;
    var passive = 0;
    var expenses = 0;
    var assets = 0;
    for (final tx in transactions) {
      switch (tx.category) {
        case TransactionCategory.earnedIncome:
          earned += tx.amount;
        case TransactionCategory.passiveIncome:
          passive += tx.amount;
        case TransactionCategory.expense:
          expenses += tx.amount;
        case TransactionCategory.assetPurchase:
          assets += tx.amount;
      }
    }
    return TrackerSummary(
      earnedIncome: earned,
      passiveIncome: passive,
      expenses: expenses,
      assetPurchases: assets,
    );
  }

  static List<FinanceTransaction> filter({
    required List<FinanceTransaction> transactions,
    TransactionCategory? category,
    DateTime? selectedDate,
    DateTime? selectedMonth,
    String searchQuery = '',
  }) {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filtered = transactions.where((tx) {
      if (category != null && tx.category != category) return false;
      if (selectedDate != null && !_isSameDay(tx.date, selectedDate)) {
        return false;
      }
      if (selectedMonth != null &&
          (tx.date.year != selectedMonth.year ||
              tx.date.month != selectedMonth.month)) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final inTitle = tx.title.toLowerCase().contains(normalizedQuery);
        final inNotes = tx.notes.toLowerCase().contains(normalizedQuery);
        if (!inTitle && !inNotes) return false;
      }
      return true;
    }).toList(growable: false);

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
