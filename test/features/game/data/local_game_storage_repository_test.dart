import 'package:cashflow_india/features/game/data/game_catalog.dart';
import 'package:cashflow_india/features/game/data/repositories/local_game_storage_repository.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/domain/services/game_calculator.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('LocalGameStorageRepository saves, loads, and clears GameState', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repo = LocalGameStorageRepository();

    expect(await repo.loadGame(), isNull);

    final prof = GameCatalog.professions.first;
    final dream = GameCatalog.dreams.first;
    final deal = GameCatalog.smallDeals.first;
    final player = GameCalculator.purchaseDeal(
      player: Player(
        id: 'p1',
        name: 'Aarav',
        colorValue: GameCatalog.tokenColorValues.first,
        professionId: prof.id,
        professionTitleKey: prof.titleKey,
        dreamId: dream.id,
        dreamTitleKey: dream.titleKey,
        dreamCost: dream.cost,
        track: TrackType.ratRace,
        boardPosition: 4,
        cashOnHand: prof.initialSavings,
        statement: prof.toInitialStatement(),
        balanceSheet: prof.toInitialBalanceSheet(),
        boughtDreamIds: const <String>['himalayan_resort'],
      ),
      card: deal,
      assetInstanceId: 'asset_1',
    );

    final state = GameState(
      phase: GamePhase.playing,
      lobbyDrafts: <LobbyPlayerDraft>[
        LobbyPlayerDraft(
          name: 'Aarav',
          colorValue: GameCatalog.tokenColorValues.first,
          professionId: prof.id,
          dreamId: dream.id,
        ),
      ],
      players: <Player>[player],
      activePlayerIndex: 0,
      turnNumber: 3,
      isHardMode202: true,
      practiceStatementMode: false,
    );

    await repo.saveGame(state);
    final loaded = await repo.loadGame();

    expect(loaded, isNotNull);
    expect(loaded!.phase, GamePhase.playing);
    expect(loaded.turnNumber, 3);
    expect(loaded.isHardMode202, isTrue);
    expect(loaded.practiceStatementMode, isFalse);
    expect(loaded.players.first, player);

    await repo.clearGame();
    expect(await repo.loadGame(), isNull);
  });
}
