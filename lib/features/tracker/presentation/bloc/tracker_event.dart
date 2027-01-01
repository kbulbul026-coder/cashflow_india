import '../../domain/entities/finance_transaction.dart';

sealed class TrackerEvent {
  const TrackerEvent();
}

final class TrackerLoaded extends TrackerEvent {
  const TrackerLoaded();
}

final class TrackerTransactionAdded extends TrackerEvent {
  const TrackerTransactionAdded({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
  });

  final String title;
  final int amount;
  final TransactionCategory category;
  final DateTime date;
  final String notes;
}

final class TrackerTransactionUpdated extends TrackerEvent {
  const TrackerTransactionUpdated(this.transaction);

  final FinanceTransaction transaction;
}

final class TrackerTransactionDeleted extends TrackerEvent {
  const TrackerTransactionDeleted(this.id);

  final String id;
}

final class TrackerSearchChanged extends TrackerEvent {
  const TrackerSearchChanged(this.query);

  final String query;
}

final class TrackerCategoryFilterChanged extends TrackerEvent {
  const TrackerCategoryFilterChanged(this.category);

  final TransactionCategory? category;
}

final class TrackerDateFilterChanged extends TrackerEvent {
  const TrackerDateFilterChanged(this.date);

  final DateTime? date;
}

final class TrackerMonthFilterChanged extends TrackerEvent {
  const TrackerMonthFilterChanged(this.month);

  final DateTime? month;
}

final class TrackerFiltersCleared extends TrackerEvent {
  const TrackerFiltersCleared();
}
