enum DealSize { small, big }

enum AssetCategory {
  stock,
  mutualFund,
  gold,
  realEstate,
  business,
  land,
}

class DealCard {
  const DealCard({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.size,
    required this.category,
    required this.cost,
    required this.downPayment,
    required this.mortgage,
    required this.monthlyCashFlow,
    this.shares = 1,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final DealSize size;
  final AssetCategory category;
  final int cost;
  final int downPayment;
  final int mortgage;
  final int monthlyCashFlow;
  final int shares;
}

class DoodadCard {
  const DoodadCard({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.cost,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final int cost;
}

class MarketCard {
  const MarketCard({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.targetCategory,
    required this.offerPrice,
    this.isPerShare = false,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final AssetCategory targetCategory;
  final int offerPrice;
  final bool isPerShare;
}

class FastTrackBusinessCard {
  const FastTrackBusinessCard({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.cost,
    required this.monthlyCashFlow,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final int cost;
  final int monthlyCashFlow;
}
