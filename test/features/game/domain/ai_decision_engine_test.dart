import 'package:cashflow_india/features/game/data/game_catalog.dart';
import 'package:cashflow_india/features/game/domain/entities/deal_card.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/domain/services/ai_decision_engine.dart';
import 'package:cashflow_india/features/game/domain/services/game_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Player _makeBotPlayer({
  int cashOnHand = 80000,
  int charityTurnsRemaining = 0,
  TrackType track = TrackType.ratRace,
}) {
  final prof = GameCatalog.professions.first;
  final dream = GameCatalog.dreams.first;
  return Player(
    id: 'p2',
    name: 'Bot 1',
    colorValue: GameCatalog.tokenColorValues[1],
    professionId: prof.id,
    professionTitleKey: prof.titleKey,
    dreamId: dream.id,
    dreamTitleKey: dream.titleKey,
    dreamCost: dream.cost,
    track: track,
    boardPosition: 0,
    cashOnHand: cashOnHand,
    statement: prof.toInitialStatement(),
    balanceSheet: prof.toInitialBalanceSheet(),
    charityTurnsRemaining: charityTurnsRemaining,
    isBot: true,
  );
}

void main() {
  group('AiDecisionEngine', () {
    test('chooses 2 dice on Fast Track or with Charity turns', () {
      expect(AiDecisionEngine.chooseDiceCount(_makeBotPlayer()), 1);
      expect(
        AiDecisionEngine.chooseDiceCount(
          _makeBotPlayer(charityTurnsRemaining: 2),
        ),
        2,
      );
      expect(
        AiDecisionEngine.chooseDiceCount(
          _makeBotPlayer(track: TrackType.fastTrack),
        ),
        2,
      );
    });

    test('buys positive net-cashflow Jharkhand deals and rejects unsustainable loans', () {
      final bot = _makeBotPlayer(cashOnHand: 80000);
      final ranchiFlat = GameCatalog.smallDeals.firstWhere(
        (d) => d.id == 'sd_ranchi_2bhk',
      );
      final tataSteel = GameCatalog.smallDeals.firstWhere(
        (d) => d.id == 'sd_tata_steel',
      );
      final expensiveLoanDeal = DealCard(
        id: 'bad_deal',
        titleKey: 'bad',
        descriptionKey: 'bad',
        size: DealSize.big,
        category: AssetCategory.realEstate,
        cost: 3000000,
        downPayment: 300000,
        mortgage: 2700000,
        monthlyCashFlow: 5000,
      );

      expect(
        AiDecisionEngine.shouldBuyDeal(
          player: bot,
          card: ranchiFlat,
          requiredLoan: 0,
        ),
        isTrue,
      );
      expect(
        AiDecisionEngine.shouldBuyDeal(
          player: bot,
          card: tataSteel,
          requiredLoan: 0,
        ),
        isTrue,
      );
      expect(
        AiDecisionEngine.shouldBuyDeal(
          player: bot,
          card: expensiveLoanDeal,
          requiredLoan: 220000, // 22,000/mo interest > 5,000 cash flow
        ),
        isFalse,
      );
    });

    test('sells matching assets profitably on Jharkhand Property Boom', () {
      final bot = _makeBotPlayer(cashOnHand: 80000);
      final ranchiFlat = GameCatalog.smallDeals.firstWhere(
        (d) => d.id == 'sd_ranchi_2bhk',
      );
      final owned = GameCalculator.purchaseDeal(
        player: bot,
        card: ranchiFlat,
        assetInstanceId: 'ranchi_1',
      );
      final boom = GameCatalog.marketCards.firstWhere(
        (m) => m.id == 'mk_jharkhand_boom',
      );

      final toSell = AiDecisionEngine.chooseAssetToSell(
        player: owned,
        card: boom,
        matchingAssets: owned.balanceSheet.assets,
      );
      expect(toSell, isNotNull);
      expect(toSell!.cardId, 'sd_ranchi_2bhk');
    });

    test('Jharkhand card catalog contains expected deals, doodads, and market cards', () {
      expect(
        GameCatalog.smallDeals.map((d) => d.id),
        containsAll(<String>[
          'sd_ranchi_2bhk',
          'sd_tata_steel',
          'sd_coal_india',
          'sd_hazaribagh_coaching',
        ]),
      );
      expect(
        GameCatalog.bigDeals.map((d) => d.id),
        containsAll(<String>[
          'bd_jamshedpur_auto',
          'bd_dhanbad_godown',
          'bd_bokaro_dairy_solar',
          'bd_deoghar_guesthouse',
        ]),
      );
      expect(
        GameCatalog.doodads.map((d) => d.id),
        containsAll(<String>[
          'dd_ranchi_trip',
          'dd_durga_puja',
          'dd_jamshedpur_party',
        ]),
      );
      expect(
        GameCatalog.marketCards.map((m) => m.id),
        containsAll(<String>[
          'mk_jharkhand_boom',
          'mk_metal_rally',
          'mk_industrial_buyout',
        ]),
      );
    });
  });
}
