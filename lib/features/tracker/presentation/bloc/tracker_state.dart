import 'package:flutter/foundation.dart';

import '../../domain/entities/finance_transaction.dart';
import '../../domain/services/tracker_calculator.dart';

class TrackerState {
  const TrackerState({
    this.transactions = const <FinanceTransaction>[],
    this.isLoading = false,
    this.searchQuery = '',
    this.selectedCategory,
    this.selectedDate,
    this.selectedMonth,
  });

  final List<FinanceTransaction> transactions;
  final bool isLoading;
  final String searchQuery;
  final TransactionCategory? selectedCategory;
  final DateTime? selectedDate;
  final DateTime? selectedMonth;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != null ||
      selectedDate != null ||
      selectedMonth != null;

  List<FinanceTransaction> get filteredTransactions => TrackerCalculator.filter(
        transactions: transactions,
        category: selectedCategory,
        selectedDate: selectedDate,
        selectedMonth: selectedMonth,
        searchQuery: searchQuery,
      );

  TrackerSummary get summary => TrackerCalculator.summarize(filteredTransactions);

  static const Object _unset = Object();

  TrackerState copyWith({
    List<FinanceTransaction>? transactions,
    bool? isLoading,
    String? searchQuery,
    Object? selectedCategory = _unset,
    Object? selectedDate = _unset,
    Object? selectedMonth = _unset,
  }) {
    return TrackerState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: identical(selectedCategory, _unset)
          ? this.selectedCategory
          : selectedCategory as TransactionCategory?,
      selectedDate: identical(selectedDate, _unset)
          ? this.selectedDate
          : selectedDate as DateTime?,
      selectedMonth: identical(selectedMonth, _unset)
          ? this.selectedMonth
          : selectedMonth as DateTime?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrackerState &&
        listEquals(other.transactions, transactions) &&
        other.isLoading == isLoading &&
        other.searchQuery == searchQuery &&
        other.selectedCategory == selectedCategory &&
        other.selectedDate == selectedDate &&
        other.selectedMonth == selectedMonth;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(transactions),
        isLoading,
        searchQuery,
        selectedCategory,
        selectedDate,
        selectedMonth,
      );
}
