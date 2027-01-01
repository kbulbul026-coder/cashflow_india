import '../../domain/entities/balance_sheet.dart';
import '../../domain/entities/deal_card.dart';

sealed class GameEvent {
  const GameEvent();
}

final class LobbyPlayerAdded extends GameEvent {
  const LobbyPlayerAdded();
}

final class LobbyPlayerRemoved extends GameEvent {
  const LobbyPlayerRemoved(this.index);

  final int index;
}

enum LobbyMode { solo, vsAi, passAndPlay }

final class LobbyPlayerUpdated extends GameEvent {
  const LobbyPlayerUpdated({
    required this.index,
    this.name,
    this.colorValue,
    this.professionId,
    this.dreamId,
    this.isBot,
  });

  final int index;
  final String? name;
  final int? colorValue;
  final String? professionId;
  final String? dreamId;
  final bool? isBot;
}

final class LobbyModeSelected extends GameEvent {
  const LobbyModeSelected(this.mode);

  final LobbyMode mode;
}

final class GameAiStepRequested extends GameEvent {
  const GameAiStepRequested();
}

final class LobbySettingsUpdated extends GameEvent {
  const LobbySettingsUpdated({
    this.isHardMode202,
    this.practiceStatementMode,
  });

  final bool? isHardMode202;
  final bool? practiceStatementMode;
}

final class GameSavedCheckRequested extends GameEvent {
  const GameSavedCheckRequested();
}

final class GameResumed extends GameEvent {
  const GameResumed();
}

final class GameStarted extends GameEvent {
  const GameStarted();
}

final class GameReturnedToLobby extends GameEvent {
  const GameReturnedToLobby();
}

final class GameDiceRolled extends GameEvent {
  const GameDiceRolled({this.diceCount = 1});

  final int diceCount;
}

final class GameDealTypeSelected extends GameEvent {
  const GameDealTypeSelected(this.size);

  final DealSize size;
}

final class GameDealReviewStarted extends GameEvent {
  const GameDealReviewStarted({this.takeRequiredLoan = false});

  final bool takeRequiredLoan;
}

final class GameMarketAssetSelected extends GameEvent {
  const GameMarketAssetSelected(this.asset);

  final OwnedAsset asset;
}

final class GameBookkeepingVerified extends GameEvent {
  const GameBookkeepingVerified(this.enteredMonthlyCashFlow);

  final int enteredMonthlyCashFlow;
}

final class GameBookkeepingHintRequested extends GameEvent {
  const GameBookkeepingHintRequested();
}

final class GamePendingConfirmed extends GameEvent {
  const GamePendingConfirmed();
}

final class GamePendingDeclined extends GameEvent {
  const GamePendingDeclined();
}

final class GameLoanRepaid extends GameEvent {
  const GameLoanRepaid({this.amount = 10000});

  final int amount;
}

final class GameTurnEnded extends GameEvent {
  const GameTurnEnded();
}

final class GamePlayerStatementUpdated extends GameEvent {
  const GamePlayerStatementUpdated({
    required this.playerId,
    required this.passiveIncome,
    required this.totalExpensesOverride,
  });

  final String playerId;
  final int passiveIncome;
  final int totalExpensesOverride;
}
