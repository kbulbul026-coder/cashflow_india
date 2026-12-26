import 'package:flutter/foundation.dart';

class BalanceSheetEntry {
  const BalanceSheetEntry({
    required this.name,
    required this.amount,
  });

  final String name;
  final int amount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BalanceSheetEntry &&
        other.name == name &&
        other.amount == amount;
  }

  @override
  int get hashCode => Object.hash(name, amount);
}

class BalanceSheet {
  const BalanceSheet({
    required this.assets,
    required this.liabilities,
  });

  final List<BalanceSheetEntry> assets;
  final List<BalanceSheetEntry> liabilities;

  int get totalAssets => assets.fold(0, (sum, entry) => sum + entry.amount);

  int get totalLiabilities =>
      liabilities.fold(0, (sum, entry) => sum + entry.amount);

  int get netWorth => totalAssets - totalLiabilities;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BalanceSheet &&
        listEquals(other.assets, assets) &&
        listEquals(other.liabilities, liabilities);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(assets),
        Object.hashAll(liabilities),
      );
}
