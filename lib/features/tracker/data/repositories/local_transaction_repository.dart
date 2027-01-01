import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/finance_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository({this.prefs});

  static const String storageKey = 'cashflow_india_daily_tracker_v1';

  SharedPreferences? prefs;

  Future<SharedPreferences> _getPrefs() async {
    return prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<List<FinanceTransaction>> loadTransactions() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const <FinanceTransaction>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => FinanceTransaction.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const <FinanceTransaction>[];
    }
  }

  @override
  Future<void> saveTransactions(List<FinanceTransaction> transactions) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(
      transactions.map((t) => t.toJson()).toList(growable: false),
    );
    await prefs.setString(storageKey, encoded);
  }
}

class InMemoryTransactionRepository implements TransactionRepository {
  InMemoryTransactionRepository([List<FinanceTransaction>? initial])
      : _items = List<FinanceTransaction>.from(
          initial ?? const <FinanceTransaction>[],
        );

  List<FinanceTransaction> _items;

  @override
  Future<List<FinanceTransaction>> loadTransactions() async =>
      List<FinanceTransaction>.unmodifiable(_items);

  @override
  Future<void> saveTransactions(List<FinanceTransaction> transactions) async {
    _items = List<FinanceTransaction>.from(transactions);
  }
}
