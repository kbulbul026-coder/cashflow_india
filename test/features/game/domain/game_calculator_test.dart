import 'package:cashflow_india/features/game/data/game_catalog.dart';
import 'package:cashflow_india/features/game/domain/entities/board_space.dart';
import 'package:cashflow_india/features/game/domain/entities/deal_card.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/domain/services/game_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Player _makePlayer({
  int cashOnHand = 50000,
  int passiveIncome = 0,
  int boardPosition = 0,
  TrackType track = TrackType.ratRace,
}) {
  final prof = GameCatalog.professions.first;
  final dream = GameCatalog.dreams.first;
  return Player(
    id: 'p1',
    name: 'Aarav',
    colorValue: GameCatalog.tokenColorValues.first,
    professionId: prof.id,
    professionTitleKey: prof.titleKey,
    dreamId: dream.id,
    dreamTitleKey: dream.titleKey,
    dreamCost: dream.cost,
    track: track,
    boardPosition: boardPosition,
    cashOnHand: cashOnHand,
    statement: prof.toInitialStatement().copyWith(passiveIncome: passiveIncome),
    balanceSheet: prof.toInitialBalanceSheet(),
  );
}

void main() {
  group('GameCalculator', () {
    test('rounds bank loan shortfall up to nearest ₹10,000', () {
      expect(GameCalculator.requiredLoanForShortfall(50000, 40000), 0);
      expect(GameCalculator.requiredLoanForShortfall(50000, 50001), 10000);
      expect(GameCalculator.requiredLoanForShortfall(50000, 75000), 30000);
    });

    test('counts Paycheck spaces passed and landed on accurately', () {
      expect(
        GameCalculator.countSpacesCrossed(
          oldPosition: 3,
          steps: 4,
          trackLength: BoardLayouts.ratRaceLength,
          targetIndices: BoardLayouts.ratRacePaycheckIndices,
        ),
        1,
      );
      expect(
        GameCalculator.countSpacesCrossed(
          oldPosition: 20,
          steps: 10,
          trackLength: BoardLayouts.ratRaceLength,
          targetIndices: BoardLayouts.ratRacePaycheckIndices,
        ),
        2, // crosses 21 and 5
      );
    });

    test('applies and repays bank loans with 10% monthly interest', () {
      final p = _makePlayer(cashOnHand: 20000);
      final borrowed = GameCalculator.applyBankLoan(p, 30000);
      expect(borrowed.cashOnHand, 50000);
      expect(borrowed.statement.bankLoanPrincipal, 30000);
      expect(borrowed.statement.bankLoanPayment, 3000);

      final repaid = GameCalculator.repayBankLoan(borrowed, 10000);
      expect(repaid.cashOnHand, 40000);
      expect(repaid.statement.bankLoanPrincipal, 20000);
      expect(repaid.statement.bankLoanPayment, 2000);
    });

    test('handles deal purchase with optional loan and bookkeeping verification', () {
      final p = _makePlayer(cashOnHand: 30000);
      final deal = GameCatalog.smallDeals.firstWhere(
        (d) => d.id == 'sd_1bhk_pune',
      );
      final neededLoan =
          GameCalculator.requiredLoanForShortfall(p.cashOnHand, deal.downPayment);
      expect(neededLoan, 20000);

      final updated = GameCalculator.purchaseDeal(
        player: p,
        card: deal,
        assetInstanceId: 'asset_1',
        loanAmount: neededLoan,
      );
      expect(updated.cashOnHand, 0);
      expect(updated.statement.passiveIncome, 14000);
      expect(updated.statement.bankLoanPayment, 2000);
      expect(updated.balanceSheet.assets.length, 1);

      expect(
        GameCalculator.verifyBookkeepingCashFlow(
          projectedPlayer: updated,
          enteredMonthlyCashFlow: updated.statement.monthlyCashFlow,
        ),
        isTrue,
      );
      expect(
        GameCalculator.verifyBookkeepingCashFlow(
          projectedPlayer: updated,
          enteredMonthlyCashFlow: updated.statement.monthlyCashFlow + 500,
        ),
        isFalse,
      );
    });

    test('sells owned asset on The Market and removes its mortgage', () {
      final p = _makePlayer(cashOnHand: 60000);
      final deal = GameCatalog.smallDeals.firstWhere(
        (d) => d.id == 'sd_1bhk_pune',
      );
      final bought = GameCalculator.purchaseDeal(
        player: p,
        card: deal,
        assetInstanceId: 'flat_1',
      );
      final market = GameCatalog.marketCards.firstWhere(
        (m) => m.targetCategory == AssetCategory.realEstate,
      );

      final sold = GameCalculator.sellAssetOnMarket(
        player: bought,
        asset: bought.balanceSheet.assets.first,
        card: market,
      );

      expect(sold.balanceSheet.assets, isEmpty);
      expect(
        sold.balanceSheet.liabilities.where((l) => l.linkedAssetId == 'flat_1'),
        isEmpty,
      );
      expect(sold.statement.passiveIncome, 0);
      expect(sold.cashOnHand, 10000 + (2800000 - 1750000));
    });

    test('enforces charity 10% donation, baby max 3 cap, and downsized 2 turns', () {
      final p = _makePlayer(cashOnHand: 100000);
      final charitable = GameCalculator.donateCharity(p);
      expect(charitable.charityTurnsRemaining, 3);
      expect(charitable.cashOnHand, 100000 - p.statement.charityCost);

      var family = p;
      for (var i = 0; i < 5; i++) {
        family = GameCalculator.addBaby(family);
      }
      expect(family.statement.childCount, 3);

      final downsized = GameCalculator.applyDownsized(p);
      expect(downsized.downsizedTurnsRemaining, 2);
      expect(downsized.cashOnHand, 100000 - p.statement.totalExpenses);
    });

    test('transitions to Fast Track with 100x passive income and applies setbacks', () {
      final escaped = GameCalculator.transitionToFastTrack(
        _makePlayer(passiveIncome: 100000),
      );
      expect(escaped.track, TrackType.fastTrack);
      expect(escaped.fastTrackCashFlowDay, 10000000);
      expect(escaped.cashOnHand, 10000000);

      final afterAudit = GameCalculator.applyFastTrackSetback(
        escaped,
        FastTrackSpaceType.taxAudit,
      );
      expect(afterAudit.cashOnHand, 5000000);

      final afterLawsuit = GameCalculator.applyFastTrackSetback(
        afterAudit,
        FastTrackSpaceType.lawsuit,
      );
      expect(afterLawsuit.cashOnHand, 2500000);

      final afterDivorce = GameCalculator.applyFastTrackSetback(
        afterLawsuit,
        FastTrackSpaceType.divorce,
      );
      expect(afterDivorce.cashOnHand, 0);
    });

    test('detects Fast Track win conditions for dream and ₹50,00,000 cash flow', () {
      final ft = GameCalculator.transitionToFastTrack(
        _makePlayer(passiveIncome: 100000),
      );
      expect(GameCalculator.hasPlayerWon(ft), isFalse);
      expect(
        GameCalculator.hasPlayerWon(ft.copyWith(boughtDream: true)),
        isTrue,
      );
      expect(
        GameCalculator.hasPlayerWon(
          ft.copyWith(fastTrackAddedCashFlow: 5000000),
        ),
        isTrue,
      );
    });
  });
}
