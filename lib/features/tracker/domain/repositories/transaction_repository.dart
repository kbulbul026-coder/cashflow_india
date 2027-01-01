import '../entities/finance_transaction.dart';

abstract interface class TransactionRepository {
  Future<List<FinanceTransaction>> loadTransactions();

  Future<void> saveTransactions(List<FinanceTransaction> transactions);
}
