import 'package:bloc_test/bloc_test.dart';
import 'package:cashflow_india/features/game/domain/entities/player.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_bloc.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_event.dart';
import 'package:cashflow_india/features/game/presentation/bloc/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameBloc', () {
    blocTest<GameBloc, GameState>(
      'rotates active player and increments turn number after full round',
      build: GameBloc.new,
      act: (bloc) => bloc
        ..add(const GameTurnEnded())
        ..add(const GameTurnEnded()),
      expect: () => [
        isA<GameState>()
            .having((s) => s.activePlayerIndex, 'activePlayerIndex', 1)
            .having((s) => s.turnNumber, 'turnNumber', 1),
        isA<GameState>()
            .having((s) => s.activePlayerIndex, 'activePlayerIndex', 0)
            .having((s) => s.turnNumber, 'turnNumber', 2),
      ],
    );

    blocTest<GameBloc, GameState>(
      'moves player to Fast Track when passive income exceeds expenses',
      build: GameBloc.new,
      act: (bloc) => bloc.add(
        const GamePlayerStatementUpdated(
          playerId: 'p1',
          passiveIncome: 70000,
          totalExpenses: 62000,
        ),
      ),
      expect: () => [
        isA<GameState>().having(
          (s) => s.players.first.track,
          'first player track',
          TrackType.fastTrack,
        ),
      ],
    );
  });
}
