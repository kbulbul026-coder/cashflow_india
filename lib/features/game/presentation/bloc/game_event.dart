sealed class GameEvent {
  const GameEvent();
}

final class GameTurnEnded extends GameEvent {
  const GameTurnEnded();
}

final class GamePlayerStatementUpdated extends GameEvent {
  const GamePlayerStatementUpdated({
    required this.playerId,
    required this.passiveIncome,
    required this.totalExpenses,
  });

  final String playerId;
  final int passiveIncome;
  final int totalExpenses;
}
