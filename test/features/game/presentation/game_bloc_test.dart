import 'package:bloc_test/bloc_test.dart';
import 'package:cashflow_india/core/audio/sound_service.dart';
import 'package:cashflow_india/features/game/domain/entities/deal_card.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/domain/services/dice_roller.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_bloc.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_event.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedDiceRoller implements DiceRoller {
  _FixedDiceRoller(this.values);

  final List<int> values;
  int _index = 0;

  @override
  int rollDie() {
    final value = values[_index % values.length];
    _index++;
    return value;
  }
}

class _RecordingSoundService implements SoundService {
  final List<SoundEffect> played = <SoundEffect>[];
  bool _muted = false;

  @override
  bool get isMuted => _muted;

  @override
  void setMuted(bool muted) => _muted = muted;

  @override
  Future<void> play(SoundEffect effect) async {
    if (!_muted) played.add(effect);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('GameBloc Lobby', () {
    blocTest<GameBloc, GameState>(
      'allows 2 to 6 players and starts game cleanly',
      build: GameBloc.new,
      act: (bloc) {
        for (var i = 0; i < 6; i++) {
          bloc.add(const LobbyPlayerAdded());
        }
        bloc.add(const LobbyPlayerRemoved(5));
        bloc.add(const GameStarted());
      },
      verify: (bloc) {
        expect(bloc.state.phase, GamePhase.playing);
        expect(bloc.state.players.length, 5);
      },
    );

    blocTest<GameBloc, GameState>(
      'supports switching to 1 Player (Solo) mode and cannot remove last player',
      build: GameBloc.new,
      act: (bloc) => bloc
        ..add(const LobbyModeSelected(LobbyMode.solo))
        ..add(const LobbyPlayerRemoved(0))
        ..add(const GameStarted()),
      verify: (bloc) {
        expect(bloc.state.phase, GamePhase.playing);
        expect(bloc.state.players.length, 1);
        expect(bloc.state.players.first.name, 'Aarav');
      },
    );

    blocTest<GameBloc, GameState>(
      'switches between Solo, vs AI, and Pass & Play modes',
      build: GameBloc.new,
      act: (bloc) => bloc
        ..add(const LobbyModeSelected(LobbyMode.solo))
        ..add(const LobbyModeSelected(LobbyMode.vsAi))
        ..add(const LobbyModeSelected(LobbyMode.passAndPlay)),
      verify: (bloc) {
        expect(bloc.state.lobbyDrafts.length, 2);
        expect(bloc.state.lobbyDrafts.every((d) => !d.isBot), isTrue);
      },
    );

    blocTest<GameBloc, GameState>(
      'assigns selected low-expense profession and resolves randomProfessionId',
      build: () => GameBloc(
        randomIndexPicker: (_) => 6, // janitor index
      ),
      act: (bloc) => bloc
        ..add(
          const LobbyPlayerUpdated(
            index: 0,
            professionId: LobbyPlayerDraft.randomProfessionId,
          ),
        )
        ..add(
          const LobbyPlayerUpdated(
            index: 1,
            professionId: 'truck_driver',
          ),
        )
        ..add(const GameStarted()),
      verify: (bloc) {
        expect(bloc.state.players[0].professionId, 'janitor');
        expect(bloc.state.players[0].statement.totalExpenses, 16000);
        expect(bloc.state.players[1].professionId, 'truck_driver');
        expect(bloc.state.players[1].statement.totalExpenses, 33000);
      },
    );
  });

  group('GameBloc Gameplay', () {
    blocTest<GameBloc, GameState>(
      'rolls onto Opportunity, verifies bookkeeping, and confirms Small Deal',
      build: () => GameBloc(diceRoller: _FixedDiceRoller(<int>[2])),
      act: (bloc) async {
        bloc
          ..add(const GameStarted())
          ..add(const GameDiceRolled())
          ..add(const GameDealTypeSelected(DealSize.small))
          ..add(const GameDealReviewStarted());
        await Future<void>.delayed(Duration.zero);
        final pending = bloc.state.pendingAction! as BookkeepingPending;
        final expectedCashFlow = pending.projectedPlayer.statement.monthlyCashFlow;
        bloc
          ..add(GameBookkeepingVerified(expectedCashFlow + 100))
          ..add(GameBookkeepingVerified(expectedCashFlow))
          ..add(const GamePendingConfirmed());
      },
      verify: (bloc) {
        final p1 = bloc.state.players.first;
        expect(p1.boardPosition, 2);
        expect(p1.balanceSheet.assets.length, 1);
        expect(p1.statement.passiveIncome, 2500);
        expect(bloc.state.pendingAction, isNull);
      },
    );

    blocTest<GameBloc, GameState>(
      'collects Paycheck when landing on or passing index 5',
      build: () => GameBloc(diceRoller: _FixedDiceRoller(<int>[5])),
      act: (bloc) => bloc
        ..add(const GameStarted())
        ..add(const GameDiceRolled()),
      verify: (bloc) {
        final p1 = bloc.state.players.first;
        expect(p1.boardPosition, 5);
        expect(p1.cashOnHand, 80000 + p1.statement.monthlyCashFlow);
        expect(bloc.state.lastNotice?.messageKey, 'paycheckCollected');
      },
    );

    blocTest<GameBloc, GameState>(
      'grants 2 dice after Charity donation and decrements charity turns',
      build: () => GameBloc(diceRoller: _FixedDiceRoller(<int>[3, 4, 2])),
      act: (bloc) {
        bloc
          ..add(const GameStarted())
          ..add(const GameDiceRolled()) // lands on 3 (Charity)
          ..add(const GamePendingConfirmed()) // donate 10%
          ..add(const GameTurnEnded())
          ..add(const GameDiceRolled()) // p2 turn
          ..add(const GamePendingDeclined())
          ..add(const GameTurnEnded())
          ..add(const GameDiceRolled(diceCount: 2)); // p1 rolls 2 dice
      },
      verify: (bloc) {
        final p1 = bloc.state.players.first;
        expect(p1.charityTurnsRemaining, 2);
        expect(bloc.state.lastDiceValues.length, 2);
      },
    );

    blocTest<GameBloc, GameState>(
      'rotates turns and transitions player to Fast Track when passive > expenses',
      build: GameBloc.new,
      act: (bloc) => bloc
        ..add(const GameStarted())
        ..add(
          const GamePlayerStatementUpdated(
            playerId: 'p1',
            passiveIncome: 120000,
            totalExpensesOverride: 90000,
          ),
        )
        ..add(const GameTurnEnded())
        ..add(const GameTurnEnded()),
      verify: (bloc) {
        expect(bloc.state.players.first.track, TrackType.fastTrack);
        expect(bloc.state.players.first.fastTrackCashFlowDay, 12000000);
        expect(bloc.state.activePlayerIndex, 0);
        expect(bloc.state.turnNumber, 2);
      },
    );

    blocTest<GameBloc, GameState>(
      'solo mode progresses turns, Paycheck, Fast Track escape, and win cleanly',
      build: () => GameBloc(diceRoller: _FixedDiceRoller(<int>[5, 1, 1])),
      act: (bloc) => bloc
        ..add(const LobbyModeSelected(LobbyMode.solo))
        ..add(const GameStarted())
        ..add(const GameDiceRolled()) // lands on Paycheck (5)
        ..add(const GameTurnEnded()) // turn 2, stays activePlayerIndex 0
        ..add(
          const GamePlayerStatementUpdated(
            playerId: 'p1',
            passiveIncome: 120000,
            totalExpensesOverride: 90000,
          ),
        )
        ..add(const GameDiceRolled(diceCount: 2)) // Fast Track pos 2 (goa_villa)
        ..add(const GamePendingConfirmed()), // buys own dream -> wins
      verify: (bloc) {
        expect(bloc.state.players.length, 1);
        expect(bloc.state.activePlayerIndex, 0);
        expect(bloc.state.turnNumber, 2);
        expect(bloc.state.phase, GamePhase.gameOver);
        expect(bloc.state.winReason, WinReason.dreamPurchased);
        expect(bloc.state.winner?.name, 'Aarav');
      },
    );

    test('AI bot automatically plays its turn and returns control to human', () async {
      final sound = _RecordingSoundService();
      final bloc = GameBloc(
        diceRoller: _FixedDiceRoller(<int>[5, 2]),
        soundService: sound,
        aiTurnDelay: Duration.zero,
      );

      bloc
        ..add(const LobbyModeSelected(LobbyMode.vsAi))
        ..add(const GameStarted())
        ..add(const GameDiceRolled()) // human lands on Paycheck (5)
        ..add(const GameTurnEnded()); // hands turn to AI bot

      // Let async zero-delay AI steps finish (roll -> opportunity -> buy -> verify -> confirm -> end turn)
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(bloc.state.players.length, 2);
      expect(bloc.state.players[1].isBot, isTrue);
      expect(bloc.state.players[1].boardPosition, 2);
      expect(bloc.state.players[1].balanceSheet.assets, isNotEmpty);
      expect(bloc.state.activePlayerIndex, 0);
      expect(bloc.state.turnNumber, 2);
      expect(sound.played, contains(SoundEffect.payday));
      expect(sound.played, contains(SoundEffect.diceRoll));
      expect(sound.played, contains(SoundEffect.buyAsset));

      await bloc.close();
    });
  });

  group('SoundCubit', () {
    blocTest<SoundCubit, bool>(
      'toggles mute state and updates SoundService',
      build: () => SoundCubit(_RecordingSoundService()),
      act: (cubit) => cubit
        ..toggleMute()
        ..toggleMute(),
      expect: () => const <bool>[true, false],
    );
  });
}
