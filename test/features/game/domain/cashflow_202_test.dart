import 'package:cashflow_india/features/game/data/game_catalog.dart';
import 'package:cashflow_india/features/game/domain/entities/board_space.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/domain/services/game_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Player _fastTrackPlayer({
  int cashOnHand = 50000000,
  int addedCashFlow = 0,
}) {
  final prof = GameCatalog.professions.first;
  final dream = GameCatalog.dreams.first; // goa_villa
  final base = Player(
    id: 'p1',
    name: 'Aarav',
    colorValue: GameCatalog.tokenColorValues.first,
    professionId: prof.id,
    professionTitleKey: prof.titleKey,
    dreamId: dream.id,
    dreamTitleKey: dream.titleKey,
    dreamCost: dream.cost,
    track: TrackType.ratRace,
    boardPosition: 0,
    cashOnHand: cashOnHand,
    statement: prof.toInitialStatement().copyWith(passiveIncome: 100000),
    balanceSheet: prof.toInitialBalanceSheet(),
  );
  return GameCalculator.transitionToFastTrack(base).copyWith(
    cashOnHand: cashOnHand,
    fastTrackAddedCashFlow: addedCashFlow,
  );
}

void main() {
  group('CASHFLOW 202 Hard Mode', () {
    test('requires BOTH ₹50,00,000 cash flow AND Dream (or 2 other dreams)', () {
      final ft = _fastTrackPlayer();

      // Cash flow alone does NOT win in 202 mode (but DOES win in 101 mode).
      final cashOnly = ft.copyWith(fastTrackAddedCashFlow: 5000000);
      expect(GameCalculator.hasPlayerWon(cashOnly), isTrue);
      expect(
        GameCalculator.hasPlayerWon(cashOnly, isHardMode202: true),
        isFalse,
      );

      // Own dream alone does NOT win in 202 mode.
      final dreamOnly = GameCalculator.buyFastTrackDream(
        player: ft,
        dreamId: ft.dreamId,
        dreamCost: ft.dreamCost,
      );
      expect(dreamOnly.boughtDream, isTrue);
      expect(GameCalculator.hasPlayerWon(dreamOnly), isTrue);
      expect(
        GameCalculator.hasPlayerWon(dreamOnly, isHardMode202: true),
        isFalse,
      );

      // Cash flow + own dream wins 202 mode.
      final cashAndOwnDream = dreamOnly.copyWith(
        fastTrackAddedCashFlow: 5000000,
      );
      expect(
        GameCalculator.hasPlayerWon(cashAndOwnDream, isHardMode202: true),
        isTrue,
      );

      // Cash flow + 1 other dream is NOT enough; 2 other dreams wins 202 mode.
      final oneOther = GameCalculator.buyFastTrackDream(
        player: cashOnly,
        dreamId: 'himalayan_resort',
        dreamCost: 18000000,
      );
      expect(
        GameCalculator.hasPlayerWon(oneOther, isHardMode202: true),
        isFalse,
      );

      final twoOthers = GameCalculator.buyFastTrackDream(
        player: oneOther,
        dreamId: 'startup_incubator',
        dreamCost: 15000000,
      );
      expect(twoOthers.otherDreamsBoughtCount, 2);
      expect(
        GameCalculator.hasPlayerWon(twoOthers, isHardMode202: true),
        isTrue,
      );
    });
  });

  group('Fast Track Setbacks', () {
    test('Tax Audit and Lawsuit halve cash; Divorce zeroes cash but keeps businesses intact', () {
      final biz = GameCatalog.fastTrackBusinesses.first;
      final withBiz = GameCalculator.buyFastTrackBusiness(
        _fastTrackPlayer(cashOnHand: 20000000),
        biz,
      );
      expect(withBiz.cashOnHand, 16500000);
      expect(withBiz.fastTrackAddedCashFlow, biz.monthlyCashFlow);

      final afterAudit = GameCalculator.applyFastTrackSetback(
        withBiz,
        FastTrackSpaceType.taxAudit,
      );
      expect(afterAudit.cashOnHand, 8250000);
      expect(afterAudit.fastTrackAddedCashFlow, biz.monthlyCashFlow);

      final afterLawsuit = GameCalculator.applyFastTrackSetback(
        afterAudit,
        FastTrackSpaceType.lawsuit,
      );
      expect(afterLawsuit.cashOnHand, 4125000);
      expect(afterLawsuit.fastTrackAddedCashFlow, biz.monthlyCashFlow);

      final afterDivorce = GameCalculator.applyFastTrackSetback(
        afterLawsuit,
        FastTrackSpaceType.divorce,
      );
      expect(afterDivorce.cashOnHand, 0);
      // Businesses and monthly Fast Track cash flow stay intact!
      expect(afterDivorce.fastTrackAddedCashFlow, biz.monthlyCashFlow);
    });
  });
}
