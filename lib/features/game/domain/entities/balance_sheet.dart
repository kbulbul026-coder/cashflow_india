import 'package:flutter/foundation.dart';

import 'deal_card.dart';

enum LiabilityType {
  homeLoan,
  carLoan,
  educationLoan,
  creditCard,
  bankLoan,
  mortgage,
}

class OwnedAsset {
  const OwnedAsset({
    required this.id,
    required this.cardId,
    required this.titleKey,
    required this.category,
    required this.cost,
    required this.downPayment,
    required this.mortgage,
    required this.monthlyCashFlow,
    this.shares = 1,
  });

  final String id;
  final String cardId;
  final String titleKey;
  final AssetCategory category;
  final int cost;
  final int downPayment;
  final int mortgage;
  final int monthlyCashFlow;
  final int shares;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OwnedAsset &&
        other.id == id &&
        other.cardId == cardId &&
        other.titleKey == titleKey &&
        other.category == category &&
        other.cost == cost &&
        other.downPayment == downPayment &&
        other.mortgage == mortgage &&
        other.monthlyCashFlow == monthlyCashFlow &&
        other.shares == shares;
  }

  @override
  int get hashCode => Object.hash(
        id,
        cardId,
        titleKey,
        category,
        cost,
        downPayment,
        mortgage,
        monthlyCashFlow,
        shares,
      );
}

class LiabilityEntry {
  const LiabilityEntry({
    required this.id,
    required this.titleKey,
    required this.amount,
    required this.type,
    this.linkedAssetId,
  });

  final String id;
  final String titleKey;
  final int amount;
  final LiabilityType type;
  final String? linkedAssetId;

  LiabilityEntry copyWith({int? amount}) {
    return LiabilityEntry(
      id: id,
      titleKey: titleKey,
      amount: amount ?? this.amount,
      type: type,
      linkedAssetId: linkedAssetId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LiabilityEntry &&
        other.id == id &&
        other.titleKey == titleKey &&
        other.amount == amount &&
        other.type == type &&
        other.linkedAssetId == linkedAssetId;
  }

  @override
  int get hashCode => Object.hash(id, titleKey, amount, type, linkedAssetId);
}

class BalanceSheet {
  const BalanceSheet({
    required this.assets,
    required this.liabilities,
  });

  final List<OwnedAsset> assets;
  final List<LiabilityEntry> liabilities;

  int get totalAssets => assets.fold(0, (sum, asset) => sum + asset.cost);

  int get totalLiabilities =>
      liabilities.fold(0, (sum, entry) => sum + entry.amount);

  int get netWorth => totalAssets - totalLiabilities;

  BalanceSheet copyWith({
    List<OwnedAsset>? assets,
    List<LiabilityEntry>? liabilities,
  }) {
    return BalanceSheet(
      assets: assets ?? this.assets,
      liabilities: liabilities ?? this.liabilities,
    );
  }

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
