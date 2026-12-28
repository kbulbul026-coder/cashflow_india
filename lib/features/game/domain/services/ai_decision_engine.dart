import '../entities/balance_sheet.dart';
import '../entities/deal_card.dart';
import '../entities/dream.dart';
import '../entities/player.dart';
import 'game_calculator.dart';

class AiDecisionEngine {
  const AiDecisionEngine._();

  static const int bigDealCashThreshold = 180000;

  static int chooseDiceCount(Player player) {
    if (player.track == TrackType.fastTrack) return 2;
    return player.charityTurnsRemaining > 0 ? 2 : 1;
  }

  static DealSize chooseDealSize(Player player) {
    return player.cashOnHand >= bigDealCashThreshold
        ? DealSize.big
        : DealSize.small;
  }

  static bool shouldBuyDeal({
    required Player player,
    required DealCard card,
    required int requiredLoan,
  }) {
    final monthlyLoanInterest = (requiredLoan * 0.10).round();
    final netCashFlowGain = card.monthlyCashFlow - monthlyLoanInterest;

    // Always pursue deals with strictly positive net monthly cash flow
    // as long as the required loan interest stays sustainable.
    if (netCashFlowGain > 0 &&
        player.statement.monthlyCashFlow + netCashFlowGain > 0) {
      return true;
    }

    // Buy affordable equity/gold assets without borrowing.
    if (requiredLoan == 0 &&
        (card.category == AssetCategory.stock ||
            card.category == AssetCategory.gold ||
            card.category == AssetCategory.mutualFund) &&
        card.downPayment <= (player.cashOnHand * 0.6).round()) {
      return true;
    }

    return false;
  }

  static OwnedAsset? chooseAssetToSell({
    required Player player,
    required MarketCard card,
    required List<OwnedAsset> matchingAssets,
  }) {
    OwnedAsset? bestAsset;
    var bestNetProfit = 0;

    for (final asset in matchingAssets) {
      final grossSale = GameCalculator.marketSalePrice(asset, card);
      final netProceeds = grossSale - asset.mortgage;
      if (netProceeds <= 0) continue;

      final isProfitableSale =
          grossSale > asset.cost ||
          (asset.monthlyCashFlow == 0 && netProceeds >= asset.downPayment);
      final needsLiquidity =
          player.cashOnHand < player.statement.totalExpenses &&
          netProceeds > asset.downPayment;

      if ((isProfitableSale || needsLiquidity) && netProceeds > bestNetProfit) {
        bestAsset = asset;
        bestNetProfit = netProceeds;
      }
    }

    return bestAsset;
  }

  static bool shouldDonateCharity({
    required Player player,
    required int donationAmount,
  }) {
    return player.statement.monthlyCashFlow > 0 &&
        player.cashOnHand >= donationAmount * 2;
  }

  static bool shouldBuyFastTrackBusiness({
    required Player player,
    required FastTrackBusinessCard card,
  }) {
    return player.cashOnHand >= card.cost && card.monthlyCashFlow > 0;
  }

  static bool shouldBuyFastTrackDream({
    required Player player,
    required Dream dream,
    required bool isOwnDream,
  }) {
    return isOwnDream && player.cashOnHand >= dream.cost;
  }
}
