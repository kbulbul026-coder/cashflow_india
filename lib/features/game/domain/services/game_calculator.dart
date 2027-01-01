import '../entities/balance_sheet.dart';
import '../entities/board_space.dart';
import '../entities/deal_card.dart';
import '../entities/player.dart';

class GameCalculator {
  const GameCalculator._();

  static const int loanUnit = 10000;
  static const int maxChildren = 3;
  static const int fastTrackWinCashFlowTarget = 5000000;

  /// Rounds shortfall up to the nearest ₹10,000 bank loan unit.
  static int requiredLoanForShortfall(int cashOnHand, int requiredAmount) {
    final shortfall = requiredAmount - cashOnHand;
    if (shortfall <= 0) return 0;
    return ((shortfall + loanUnit - 1) ~/ loanUnit) * loanUnit;
  }

  /// Counts how many designated indices were passed or landed on during a move.
  static int countSpacesCrossed({
    required int oldPosition,
    required int steps,
    required int trackLength,
    required List<int> targetIndices,
  }) {
    var count = 0;
    for (var s = 1; s <= steps; s++) {
      final pos = (oldPosition + s) % trackLength;
      if (targetIndices.contains(pos)) {
        count++;
      }
    }
    return count;
  }

  static Player applyBankLoan(Player player, int loanAmount) {
    if (loanAmount <= 0) return player;
    final newPrincipal = player.statement.bankLoanPrincipal + loanAmount;
    final updatedLiabilities = List<LiabilityEntry>.from(
      player.balanceSheet.liabilities,
    );
    final bankLoanIndex = updatedLiabilities.indexWhere(
      (entry) => entry.type == LiabilityType.bankLoan,
    );
    if (bankLoanIndex >= 0) {
      updatedLiabilities[bankLoanIndex] = updatedLiabilities[bankLoanIndex]
          .copyWith(amount: newPrincipal);
    } else {
      updatedLiabilities.add(
        LiabilityEntry(
          id: 'bank_loan',
          titleKey: 'liabilityBankLoan',
          amount: newPrincipal,
          type: LiabilityType.bankLoan,
        ),
      );
    }
    return player.copyWith(
      cashOnHand: player.cashOnHand + loanAmount,
      statement: player.statement.copyWith(bankLoanPrincipal: newPrincipal),
      balanceSheet: player.balanceSheet.copyWith(
        liabilities: updatedLiabilities,
      ),
    );
  }

  static Player repayBankLoan(Player player, int repayAmount) {
    final currentPrincipal = player.statement.bankLoanPrincipal;
    if (repayAmount <= 0 || currentPrincipal <= 0) return player;
    final actualRepay = repayAmount
        .clamp(0, currentPrincipal)
        .clamp(0, player.cashOnHand);
    if (actualRepay <= 0) return player;
    final newPrincipal = currentPrincipal - actualRepay;
    final updatedLiabilities = player.balanceSheet.liabilities
        .where((entry) => entry.type != LiabilityType.bankLoan)
        .toList(growable: true);
    if (newPrincipal > 0) {
      updatedLiabilities.add(
        LiabilityEntry(
          id: 'bank_loan',
          titleKey: 'liabilityBankLoan',
          amount: newPrincipal,
          type: LiabilityType.bankLoan,
        ),
      );
    }
    return player.copyWith(
      cashOnHand: player.cashOnHand - actualRepay,
      statement: player.statement.copyWith(bankLoanPrincipal: newPrincipal),
      balanceSheet: player.balanceSheet.copyWith(
        liabilities: updatedLiabilities,
      ),
    );
  }

  /// Projects player state after taking an optional loan and purchasing a deal.
  static Player purchaseDeal({
    required Player player,
    required DealCard card,
    required String assetInstanceId,
    int loanAmount = 0,
  }) {
    var updated = applyBankLoan(player, loanAmount);
    final newAsset = OwnedAsset(
      id: assetInstanceId,
      cardId: card.id,
      titleKey: card.titleKey,
      category: card.category,
      cost: card.cost,
      downPayment: card.downPayment,
      mortgage: card.mortgage,
      monthlyCashFlow: card.monthlyCashFlow,
      shares: card.shares,
    );

    final updatedAssets = <OwnedAsset>[
      ...updated.balanceSheet.assets,
      newAsset,
    ];
    final updatedLiabilities = <LiabilityEntry>[
      ...updated.balanceSheet.liabilities,
      if (card.mortgage > 0)
        LiabilityEntry(
          id: 'mortgage_$assetInstanceId',
          titleKey: card.titleKey,
          amount: card.mortgage,
          type: LiabilityType.mortgage,
          linkedAssetId: assetInstanceId,
        ),
    ];

    updated = updated.copyWith(
      cashOnHand: updated.cashOnHand - card.downPayment,
      statement: updated.statement.copyWith(
        passiveIncome: updated.statement.passiveIncome + card.monthlyCashFlow,
      ),
      balanceSheet: updated.balanceSheet.copyWith(
        assets: updatedAssets,
        liabilities: updatedLiabilities,
      ),
    );
    return updated;
  }

  static int marketSalePrice(OwnedAsset asset, MarketCard card) {
    return card.isPerShare ? card.offerPrice * asset.shares : card.offerPrice;
  }

  static Player sellAssetOnMarket({
    required Player player,
    required OwnedAsset asset,
    required MarketCard card,
  }) {
    final grossSale = marketSalePrice(asset, card);
    final netProceeds = grossSale - asset.mortgage;
    final updatedAssets = player.balanceSheet.assets
        .where((item) => item.id != asset.id)
        .toList(growable: false);
    final updatedLiabilities = player.balanceSheet.liabilities
        .where((entry) => entry.linkedAssetId != asset.id)
        .toList(growable: false);

    return player.copyWith(
      cashOnHand: player.cashOnHand + netProceeds,
      statement: player.statement.copyWith(
        passiveIncome: player.statement.passiveIncome - asset.monthlyCashFlow,
      ),
      balanceSheet: player.balanceSheet.copyWith(
        assets: updatedAssets,
        liabilities: updatedLiabilities,
      ),
    );
  }

  static Player payMandatoryExpense(Player player, int amount) {
    final neededLoan = requiredLoanForShortfall(player.cashOnHand, amount);
    final withLoan = applyBankLoan(player, neededLoan);
    return withLoan.copyWith(cashOnHand: withLoan.cashOnHand - amount);
  }

  static Player donateCharity(Player player) {
    final cost = player.statement.charityCost;
    final paid = payMandatoryExpense(player, cost);
    return paid.copyWith(charityTurnsRemaining: 3);
  }

  static Player addBaby(Player player) {
    if (player.statement.childCount >= maxChildren) return player;
    return player.copyWith(
      statement: player.statement.copyWith(
        childCount: player.statement.childCount + 1,
      ),
    );
  }

  static Player applyDownsized(Player player) {
    final paid = payMandatoryExpense(player, player.statement.totalExpenses);
    return paid.copyWith(downsizedTurnsRemaining: 2);
  }

  static Player transitionToFastTrack(Player player) {
    if (player.track == TrackType.fastTrack) return player;
    final startIncome = player.statement.fastTrackPassiveIncome;
    return player.copyWith(
      track: TrackType.fastTrack,
      boardPosition: 0,
      cashOnHand: startIncome,
      fastTrackCashFlowDay: startIncome,
      fastTrackAddedCashFlow: 0,
      charityTurnsRemaining: 0,
      downsizedTurnsRemaining: 0,
    );
  }

  static Player buyFastTrackBusiness(
    Player player,
    FastTrackBusinessCard card,
  ) {
    return player.copyWith(
      cashOnHand: player.cashOnHand - card.cost,
      fastTrackAddedCashFlow:
          player.fastTrackAddedCashFlow + card.monthlyCashFlow,
    );
  }

  static Player applyFastTrackSetback(
    Player player,
    FastTrackSpaceType type,
  ) {
    return switch (type) {
      FastTrackSpaceType.taxAudit || FastTrackSpaceType.lawsuit =>
        player.copyWith(cashOnHand: player.cashOnHand - (player.cashOnHand ~/ 2)),
      FastTrackSpaceType.divorce => player.copyWith(cashOnHand: 0),
      _ => player,
    };
  }

  static Player buyFastTrackDream({
    required Player player,
    required String dreamId,
    required int dreamCost,
  }) {
    if (player.cashOnHand < dreamCost ||
        player.boughtDreamIds.contains(dreamId)) {
      return player;
    }
    final updatedDreamIds = <String>[...player.boughtDreamIds, dreamId];
    return player.copyWith(
      cashOnHand: player.cashOnHand - dreamCost,
      boughtDream: player.boughtDream || dreamId == player.dreamId,
      boughtDreamIds: updatedDreamIds,
    );
  }

  static bool verifyBookkeepingCashFlow({
    required Player projectedPlayer,
    required int enteredMonthlyCashFlow,
  }) {
    return projectedPlayer.statement.monthlyCashFlow == enteredMonthlyCashFlow;
  }

  static bool hasPlayerWon(Player player, {bool isHardMode202 = false}) {
    final hasCashFlowTarget =
        player.fastTrackAddedCashFlow >= fastTrackWinCashFlowTarget;
    if (!isHardMode202) {
      return player.boughtDream || hasCashFlowTarget;
    }
    final hasDreamRequirement =
        player.boughtDream || player.otherDreamsBoughtCount >= 2;
    return hasCashFlowTarget && hasDreamRequirement;
  }
}
