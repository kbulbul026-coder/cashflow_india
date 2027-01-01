import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/local_transaction_repository.dart';
import '../../domain/entities/finance_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import 'tracker_event.dart';
import 'tracker_state.dart';

class TrackerBloc extends Bloc<TrackerEvent, TrackerState> {
  TrackerBloc({TransactionRepository? repository})
      : _repository = repository ?? InMemoryTransactionRepository(),
        super(const TrackerState()) {
    on<TrackerLoaded>(_onLoaded);
    on<TrackerTransactionAdded>(_onAdded);
    on<TrackerTransactionUpdated>(_onUpdated);
    on<TrackerTransactionDeleted>(_onDeleted);
    on<TrackerSearchChanged>(_onSearchChanged);
    on<TrackerCategoryFilterChanged>(_onCategoryFilterChanged);
    on<TrackerDateFilterChanged>(_onDateFilterChanged);
    on<TrackerMonthFilterChanged>(_onMonthFilterChanged);
    on<TrackerFiltersCleared>(_onFiltersCleared);
  }

  final TransactionRepository _repository;
  Future<void> _mutationQueue = Future<void>.value();
  int _idCounter = 0;

  String _nextId() {
    _idCounter++;
    return 'tx_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final next = _mutationQueue.then((_) => action());
    _mutationQueue = next.catchError((_) {});
    return next;
  }

  Future<void> _onLoaded(
    TrackerLoaded event,
    Emitter<TrackerState> emit,
  ) {
    return _enqueue(() async {
      emit(state.copyWith(isLoading: true));
      final loaded = await _repository.loadTransactions();
      final merged = state.transactions.isEmpty
          ? loaded
          : <FinanceTransaction>[
              ...state.transactions,
              ...loaded.where(
                (item) => state.transactions.every((e) => e.id != item.id),
              ),
            ];
      emit(state.copyWith(transactions: merged, isLoading: false));
    });
  }

  Future<void> _onAdded(
    TrackerTransactionAdded event,
    Emitter<TrackerState> emit,
  ) {
    return _enqueue(() async {
      final tx = FinanceTransaction(
        id: _nextId(),
        title: event.title.trim(),
        amount: event.amount,
        category: event.category,
        date: event.date,
        notes: event.notes.trim(),
      );
      final updated = <FinanceTransaction>[tx, ...state.transactions];
      await _repository.saveTransactions(updated);
      emit(state.copyWith(transactions: updated));
    });
  }

  Future<void> _onUpdated(
    TrackerTransactionUpdated event,
    Emitter<TrackerState> emit,
  ) {
    return _enqueue(() async {
      final updated = state.transactions
          .map((t) => t.id == event.transaction.id ? event.transaction : t)
          .toList(growable: false);
      await _repository.saveTransactions(updated);
      emit(state.copyWith(transactions: updated));
    });
  }

  Future<void> _onDeleted(
    TrackerTransactionDeleted event,
    Emitter<TrackerState> emit,
  ) {
    return _enqueue(() async {
      final updated = state.transactions
          .where((t) => t.id != event.id)
          .toList(growable: false);
      await _repository.saveTransactions(updated);
      emit(state.copyWith(transactions: updated));
    });
  }

  void _onSearchChanged(
    TrackerSearchChanged event,
    Emitter<TrackerState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onCategoryFilterChanged(
    TrackerCategoryFilterChanged event,
    Emitter<TrackerState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  void _onDateFilterChanged(
    TrackerDateFilterChanged event,
    Emitter<TrackerState> emit,
  ) {
    emit(
      state.copyWith(
        selectedDate: event.date,
        selectedMonth: event.date != null ? null : state.selectedMonth,
      ),
    );
  }

  void _onMonthFilterChanged(
    TrackerMonthFilterChanged event,
    Emitter<TrackerState> emit,
  ) {
    emit(
      state.copyWith(
        selectedMonth: event.month,
        selectedDate: event.month != null ? null : state.selectedDate,
      ),
    );
  }

  void _onFiltersCleared(
    TrackerFiltersCleared event,
    Emitter<TrackerState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        selectedCategory: null,
        selectedDate: null,
        selectedMonth: null,
      ),
    );
  }
}
