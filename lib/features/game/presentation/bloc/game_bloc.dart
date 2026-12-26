import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/balance_sheet.dart';
import '../../domain/entities/financial_statement.dart';
import '../../domain/entities/player.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc({GameState? initialState})
      : super(initialState ?? _defaultInitialState()) {
    on<GameTurnEnded>(_onTurnEnded);
    on<GamePlayerStatementUpdated>(_onPlayerStatementUpdated);
  }

  static GameState _defaultInitialState() {
    return const GameState(
      activePlayerIndex: 0,
      turnNumber: 1,
      players: <Player>[
        Player(
          id: 'p1',
          name: 'Aarav',
          track: TrackType.ratRace,
          boardPosition: 0,
          cashOnHand: 45000,
          statement: FinancialStatement(
            salary: 85000,
            passiveIncome: 12000,
            totalExpenses: 62000,
          ),
          balanceSheet: BalanceSheet(
            assets: <BalanceSheetEntry>[
              BalanceSheetEntry(name: 'Mutual Funds (SIP)', amount: 250000),
            ],
            liabilities: <BalanceSheetEntry>[
              BalanceSheetEntry(name: 'Home Loan', amount: 1800000),
            ],
          ),
        ),
        Player(
          id: 'p2',
          name: 'Priya',
          track: TrackType.ratRace,
          boardPosition: 4,
          cashOnHand: 60000,
          statement: FinancialStatement(
            salary: 110000,
            passiveIncome: 20000,
            totalExpenses: 75000,
          ),
          balanceSheet: BalanceSheet(
            assets: <BalanceSheetEntry>[
              BalanceSheetEntry(name: 'Fixed Deposit', amount: 300000),
            ],
            liabilities: <BalanceSheetEntry>[
              BalanceSheetEntry(name: 'Car Loan', amount: 450000),
            ],
          ),
        ),
      ],
    );
  }

  void _onTurnEnded(GameTurnEnded event, Emitter<GameState> emit) {
    if (state.players.isEmpty) return;
    final nextIndex = (state.activePlayerIndex + 1) % state.players.length;
    final nextTurn = nextIndex == 0 ? state.turnNumber + 1 : state.turnNumber;
    emit(
      state.copyWith(
        activePlayerIndex: nextIndex,
        turnNumber: nextTurn,
      ),
    );
  }

  void _onPlayerStatementUpdated(
    GamePlayerStatementUpdated event,
    Emitter<GameState> emit,
  ) {
    final updatedPlayers = state.players.map((player) {
      if (player.id != event.playerId) return player;
      final updatedStatement = player.statement.copyWith(
        passiveIncome: event.passiveIncome,
        totalExpenses: event.totalExpenses,
      );
      final updatedTrack = updatedStatement.canEscapeRatRace
          ? TrackType.fastTrack
          : TrackType.ratRace;
      return player.copyWith(
        statement: updatedStatement,
        track: updatedTrack,
      );
    }).toList(growable: false);

    emit(state.copyWith(players: updatedPlayers));
  }
}
