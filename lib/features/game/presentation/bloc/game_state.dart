import 'package:flutter/foundation.dart';

import '../../domain/entities/balance_sheet.dart';
import '../../domain/entities/board_space.dart';
import '../../domain/entities/deal_card.dart';
import '../../domain/entities/dream.dart';
import '../../domain/entities/player.dart';

enum GamePhase { lobby, playing, gameOver }

enum WinReason { dreamPurchased, cashFlowTarget, hardModeComplete }

class LobbyPlayerDraft {
  const LobbyPlayerDraft({
    required this.name,
    required this.colorValue,
    required this.professionId,
    required this.dreamId,
    this.isBot = false,
  });

  static const String randomProfessionId = 'random';

  final String name;
  final int colorValue;
  final String professionId;
  final String dreamId;
  final bool isBot;

  LobbyPlayerDraft copyWith({
    String? name,
    int? colorValue,
    String? professionId,
    String? dreamId,
    bool? isBot,
  }) {
    return LobbyPlayerDraft(
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      professionId: professionId ?? this.professionId,
      dreamId: dreamId ?? this.dreamId,
      isBot: isBot ?? this.isBot,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LobbyPlayerDraft &&
        other.name == name &&
        other.colorValue == colorValue &&
        other.professionId == professionId &&
        other.dreamId == dreamId &&
        other.isBot == isBot;
  }

  @override
  int get hashCode =>
      Object.hash(name, colorValue, professionId, dreamId, isBot);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'colorValue': colorValue,
        'professionId': professionId,
        'dreamId': dreamId,
        'isBot': isBot,
      };

  factory LobbyPlayerDraft.fromJson(Map<String, dynamic> json) {
    return LobbyPlayerDraft(
      name: json['name'] as String,
      colorValue: (json['colorValue'] as num).toInt(),
      professionId: json['professionId'] as String,
      dreamId: json['dreamId'] as String,
      isBot: json['isBot'] as bool? ?? false,
    );
  }
}

sealed class PendingAction {
  const PendingAction();
}

final class OpportunityChoicePending extends PendingAction {
  const OpportunityChoicePending();
}

final class DealCardPending extends PendingAction {
  const DealCardPending({
    required this.card,
    required this.requiredLoan,
  });

  final DealCard card;
  final int requiredLoan;
}

final class MarketOfferPending extends PendingAction {
  const MarketOfferPending({
    required this.card,
    required this.matchingAssets,
  });

  final MarketCard card;
  final List<OwnedAsset> matchingAssets;
}

final class BookkeepingPending extends PendingAction {
  const BookkeepingPending({
    required this.beforePlayer,
    required this.projectedPlayer,
    this.dealCard,
    this.marketCard,
    this.soldAsset,
    this.doodadCard,
    this.loanAmount = 0,
    this.isVerified = false,
    this.showError = false,
    this.showHint = false,
  });

  final Player beforePlayer;
  final Player projectedPlayer;
  final DealCard? dealCard;
  final MarketCard? marketCard;
  final OwnedAsset? soldAsset;
  final DoodadCard? doodadCard;
  final int loanAmount;
  final bool isVerified;
  final bool showError;
  final bool showHint;

  BookkeepingPending copyWith({
    bool? isVerified,
    bool? showError,
    bool? showHint,
  }) {
    return BookkeepingPending(
      beforePlayer: beforePlayer,
      projectedPlayer: projectedPlayer,
      dealCard: dealCard,
      marketCard: marketCard,
      soldAsset: soldAsset,
      doodadCard: doodadCard,
      loanAmount: loanAmount,
      isVerified: isVerified ?? this.isVerified,
      showError: showError ?? this.showError,
      showHint: showHint ?? this.showHint,
    );
  }
}

final class DoodadPending extends PendingAction {
  const DoodadPending(this.card, {required this.requiredLoan});

  final DoodadCard card;
  final int requiredLoan;
}

final class CharityPending extends PendingAction {
  const CharityPending(this.donationAmount);

  final int donationAmount;
}

final class BabyPending extends PendingAction {
  const BabyPending({required this.reachedMax});

  final bool reachedMax;
}

final class DownsizedPending extends PendingAction {
  const DownsizedPending(this.expensesDue);

  final int expensesDue;
}

final class FastTrackEscapePending extends PendingAction {
  const FastTrackEscapePending({
    required this.playerId,
    required this.startingIncome,
  });

  final String playerId;
  final int startingIncome;
}

final class FastTrackBusinessPending extends PendingAction {
  const FastTrackBusinessPending(this.card);

  final FastTrackBusinessCard card;
}

final class FastTrackDreamPending extends PendingAction {
  const FastTrackDreamPending({
    required this.dream,
    required this.isOwnDream,
  });

  final Dream dream;
  final bool isOwnDream;
}

final class FastTrackSetbackPending extends PendingAction {
  const FastTrackSetbackPending({
    required this.type,
    required this.amountLost,
  });

  final FastTrackSpaceType type;
  final int amountLost;
}

class LastNotice {
  const LastNotice({
    required this.id,
    required this.messageKey,
    this.amount,
  });

  final int id;
  final String messageKey;
  final int? amount;
}

class GameState {
  const GameState({
    required this.phase,
    required this.lobbyDrafts,
    required this.players,
    required this.activePlayerIndex,
    required this.turnNumber,
    this.hasRolledThisTurn = false,
    this.lastDiceValues = const <int>[],
    this.pendingAction,
    this.lastNotice,
    this.moveSequence = 0,
    this.lastMovedPlayerId,
    this.lastMoveFromPosition = 0,
    this.lastMoveSteps = 0,
    this.winnerId,
    this.winReason,
    this.isHardMode202 = false,
    this.practiceStatementMode = true,
    this.hasSavedGame = false,
  });

  final GamePhase phase;
  final List<LobbyPlayerDraft> lobbyDrafts;
  final List<Player> players;
  final int activePlayerIndex;
  final int turnNumber;
  final bool hasRolledThisTurn;
  final List<int> lastDiceValues;
  final PendingAction? pendingAction;
  final LastNotice? lastNotice;
  final int moveSequence;
  final String? lastMovedPlayerId;
  final int lastMoveFromPosition;
  final int lastMoveSteps;
  final String? winnerId;
  final WinReason? winReason;
  final bool isHardMode202;
  final bool practiceStatementMode;
  final bool hasSavedGame;

  Player get activePlayer => players[activePlayerIndex];

  Player? get winner {
    if (winnerId == null) return null;
    for (final player in players) {
      if (player.id == winnerId) return player;
    }
    return null;
  }

  static const Object _unset = Object();

  GameState copyWith({
    GamePhase? phase,
    List<LobbyPlayerDraft>? lobbyDrafts,
    List<Player>? players,
    int? activePlayerIndex,
    int? turnNumber,
    bool? hasRolledThisTurn,
    List<int>? lastDiceValues,
    Object? pendingAction = _unset,
    Object? lastNotice = _unset,
    int? moveSequence,
    String? lastMovedPlayerId,
    int? lastMoveFromPosition,
    int? lastMoveSteps,
    String? winnerId,
    WinReason? winReason,
    bool? isHardMode202,
    bool? practiceStatementMode,
    bool? hasSavedGame,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      lobbyDrafts: lobbyDrafts ?? this.lobbyDrafts,
      players: players ?? this.players,
      activePlayerIndex: activePlayerIndex ?? this.activePlayerIndex,
      turnNumber: turnNumber ?? this.turnNumber,
      hasRolledThisTurn: hasRolledThisTurn ?? this.hasRolledThisTurn,
      lastDiceValues: lastDiceValues ?? this.lastDiceValues,
      pendingAction: identical(pendingAction, _unset)
          ? this.pendingAction
          : pendingAction as PendingAction?,
      lastNotice: identical(lastNotice, _unset)
          ? this.lastNotice
          : lastNotice as LastNotice?,
      moveSequence: moveSequence ?? this.moveSequence,
      lastMovedPlayerId: lastMovedPlayerId ?? this.lastMovedPlayerId,
      lastMoveFromPosition: lastMoveFromPosition ?? this.lastMoveFromPosition,
      lastMoveSteps: lastMoveSteps ?? this.lastMoveSteps,
      winnerId: winnerId ?? this.winnerId,
      winReason: winReason ?? this.winReason,
      isHardMode202: isHardMode202 ?? this.isHardMode202,
      practiceStatementMode:
          practiceStatementMode ?? this.practiceStatementMode,
      hasSavedGame: hasSavedGame ?? this.hasSavedGame,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameState &&
        other.phase == phase &&
        listEquals(other.lobbyDrafts, lobbyDrafts) &&
        listEquals(other.players, players) &&
        other.activePlayerIndex == activePlayerIndex &&
        other.turnNumber == turnNumber &&
        other.hasRolledThisTurn == hasRolledThisTurn &&
        listEquals(other.lastDiceValues, lastDiceValues) &&
        other.pendingAction == pendingAction &&
        other.lastNotice == lastNotice &&
        other.moveSequence == moveSequence &&
        other.lastMovedPlayerId == lastMovedPlayerId &&
        other.lastMoveFromPosition == lastMoveFromPosition &&
        other.lastMoveSteps == lastMoveSteps &&
        other.winnerId == winnerId &&
        other.winReason == winReason &&
        other.isHardMode202 == isHardMode202 &&
        other.practiceStatementMode == practiceStatementMode &&
        other.hasSavedGame == hasSavedGame;
  }

  @override
  int get hashCode => Object.hash(
        phase,
        Object.hashAll(lobbyDrafts),
        Object.hashAll(players),
        activePlayerIndex,
        turnNumber,
        hasRolledThisTurn,
        Object.hashAll(lastDiceValues),
        pendingAction,
        lastNotice,
        moveSequence,
        lastMovedPlayerId,
        lastMoveFromPosition,
        lastMoveSteps,
        winnerId,
        winReason,
        isHardMode202,
        practiceStatementMode,
        hasSavedGame,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'phase': phase.name,
        'lobbyDrafts': lobbyDrafts.map((d) => d.toJson()).toList(growable: false),
        'players': players.map((p) => p.toJson()).toList(growable: false),
        'activePlayerIndex': activePlayerIndex,
        'turnNumber': turnNumber,
        'hasRolledThisTurn': hasRolledThisTurn,
        'lastDiceValues': lastDiceValues,
        'winnerId': winnerId,
        'winReason': winReason?.name,
        'isHardMode202': isHardMode202,
        'practiceStatementMode': practiceStatementMode,
      };

  factory GameState.fromJson(Map<String, dynamic> json) {
    final draftsJson =
        (json['lobbyDrafts'] as List<dynamic>? ?? const <dynamic>[]);
    final playersJson = (json['players'] as List<dynamic>? ?? const <dynamic>[]);
    final diceJson =
        (json['lastDiceValues'] as List<dynamic>? ?? const <dynamic>[]);
    final winReasonName = json['winReason'] as String?;
    return GameState(
      phase: GamePhase.values.firstWhere(
        (p) => p.name == json['phase'],
        orElse: () => GamePhase.lobby,
      ),
      lobbyDrafts: draftsJson
          .map((e) => LobbyPlayerDraft.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      players: playersJson
          .map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      activePlayerIndex: (json['activePlayerIndex'] as num?)?.toInt() ?? 0,
      turnNumber: (json['turnNumber'] as num?)?.toInt() ?? 1,
      hasRolledThisTurn: json['hasRolledThisTurn'] as bool? ?? false,
      lastDiceValues: diceJson.map((e) => (e as num).toInt()).toList(),
      winnerId: json['winnerId'] as String?,
      winReason: winReasonName == null
          ? null
          : WinReason.values.firstWhere(
              (r) => r.name == winReasonName,
              orElse: () => WinReason.cashFlowTarget,
            ),
      isHardMode202: json['isHardMode202'] as bool? ?? false,
      practiceStatementMode: json['practiceStatementMode'] as bool? ?? true,
    );
  }
}
