import 'package:cashflow_india/features/tracker/data/repositories/local_transaction_repository.dart';
import 'package:cashflow_india/features/tracker/domain/entities/finance_transaction.dart';
import 'package:cashflow_india/features/tracker/domain/services/tracker_calculator.dart';
import 'package:cashflow_india/features/tracker/presentation/bloc/tracker_bloc.dart';
import 'package:cashflow_india/features/tracker/presentation/bloc/tracker_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Daily Finance Tracker', () {
    test('TrackerCalculator summarizes earned, passive, expenses, and assets', () {
      final txs = <FinanceTransaction>[
        FinanceTransaction(
          id: '1',
          title: 'Salary',
          amount: 80000,
          category: TransactionCategory.earnedIncome,
          date: DateTime(2027, 1, 1),
        ),
        FinanceTransaction(
          id: '2',
          title: 'Ranchi Flat Rent',
          amount: 15000,
          category: TransactionCategory.passiveIncome,
          date: DateTime(2027, 1, 2),
        ),
        FinanceTransaction(
          id: '3',
          title: 'Groceries',
          amount: 12000,
          category: TransactionCategory.expense,
          date: DateTime(2027, 1, 3),
        ),
        FinanceTransaction(
          id: '4',
          title: 'Nifty SIP',
          amount: 20000,
          category: TransactionCategory.assetPurchase,
          date: DateTime(2027, 1, 4),
        ),
      ];

      final summary = TrackerCalculator.summarize(txs);
      expect(summary.totalIncome, 95000);
      expect(summary.passiveIncome, 15000);
      expect(summary.expenses, 12000);
      expect(summary.assetPurchases, 20000);
      expect(summary.currentBalance, 63000);
    });

    test('TrackerBloc supports full CRUD, filtering, search, and persistence', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final repo = LocalTransactionRepository();
      final bloc = TrackerBloc(repository: repo);

      bloc.add(const TrackerLoaded());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        TrackerTransactionAdded(
          title: 'Monthly Salary',
          amount: 60000,
          category: TransactionCategory.earnedIncome,
          date: DateTime(2027, 1, 5),
        ),
      );
      bloc.add(
        TrackerTransactionAdded(
          title: 'Tata Steel Dividend',
          amount: 4500,
          category: TransactionCategory.passiveIncome,
          date: DateTime(2027, 2, 10),
          notes: 'PSU payout',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.transactions.length, 2);

      // Search & month filters
      bloc.add(const TrackerSearchChanged('dividend'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.filteredTransactions.length, 1);

      bloc.add(const TrackerFiltersCleared());
      bloc.add(TrackerMonthFilterChanged(DateTime(2027, 1)));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.filteredTransactions.single.title, 'Monthly Salary');

      // Update transaction
      final target = bloc.state.transactions.firstWhere(
        (t) => t.title == 'Monthly Salary',
      );
      bloc.add(TrackerTransactionUpdated(target.copyWith(amount: 70000)));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.summary.earnedIncome, 70000);

      // Reload from SharedPreferences to verify persistence
      final reloaded = await repo.loadTransactions();
      expect(reloaded.length, 2);
      expect(
        reloaded.firstWhere((t) => t.title == 'Monthly Salary').amount,
        70000,
      );

      // Delete transaction
      bloc.add(TrackerTransactionDeleted(target.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.transactions.length, 1);

      await bloc.close();
    });
  });
}
