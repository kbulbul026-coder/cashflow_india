import 'balance_sheet.dart';
import 'financial_statement.dart';

enum TrackType { ratRace, fastTrack }

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.professionId,
    required this.professionTitleKey,
    required this.dreamId,
    required this.dreamTitleKey,
    required this.dreamCost,
    required this.track,
    required this.boardPosition,
    required this.cashOnHand,
    required this.statement,
    required this.balanceSheet,
    this.charityTurnsRemaining = 0,
    this.downsizedTurnsRemaining = 0,
    this.fastTrackCashFlowDay = 0,
    this.fastTrackAddedCashFlow = 0,
    this.boughtDream = false,
    this.isBot = false,
  });

  final String id;
  final String name;
  final int colorValue;
  final String professionId;
  final String professionTitleKey;
  final String dreamId;
  final String dreamTitleKey;
  final int dreamCost;
  final TrackType track;
  final int boardPosition;
  final int cashOnHand;
  final FinancialStatement statement;
  final BalanceSheet balanceSheet;
  final int charityTurnsRemaining;
  final int downsizedTurnsRemaining;
  final int fastTrackCashFlowDay;
  final int fastTrackAddedCashFlow;
  final bool boughtDream;
  final bool isBot;

  int get fastTrackTotalMonthlyIncome =>
      fastTrackCashFlowDay + fastTrackAddedCashFlow;

  bool get hasWon => boughtDream || fastTrackAddedCashFlow >= 5000000;

  Player copyWith({
    String? id,
    String? name,
    int? colorValue,
    String? professionId,
    String? professionTitleKey,
    String? dreamId,
    String? dreamTitleKey,
    int? dreamCost,
    TrackType? track,
    int? boardPosition,
    int? cashOnHand,
    FinancialStatement? statement,
    BalanceSheet? balanceSheet,
    int? charityTurnsRemaining,
    int? downsizedTurnsRemaining,
    int? fastTrackCashFlowDay,
    int? fastTrackAddedCashFlow,
    bool? boughtDream,
    bool? isBot,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      professionId: professionId ?? this.professionId,
      professionTitleKey: professionTitleKey ?? this.professionTitleKey,
      dreamId: dreamId ?? this.dreamId,
      dreamTitleKey: dreamTitleKey ?? this.dreamTitleKey,
      dreamCost: dreamCost ?? this.dreamCost,
      track: track ?? this.track,
      boardPosition: boardPosition ?? this.boardPosition,
      cashOnHand: cashOnHand ?? this.cashOnHand,
      statement: statement ?? this.statement,
      balanceSheet: balanceSheet ?? this.balanceSheet,
      charityTurnsRemaining:
          charityTurnsRemaining ?? this.charityTurnsRemaining,
      downsizedTurnsRemaining:
          downsizedTurnsRemaining ?? this.downsizedTurnsRemaining,
      fastTrackCashFlowDay: fastTrackCashFlowDay ?? this.fastTrackCashFlowDay,
      fastTrackAddedCashFlow:
          fastTrackAddedCashFlow ?? this.fastTrackAddedCashFlow,
      boughtDream: boughtDream ?? this.boughtDream,
      isBot: isBot ?? this.isBot,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player &&
        other.id == id &&
        other.name == name &&
        other.colorValue == colorValue &&
        other.professionId == professionId &&
        other.professionTitleKey == professionTitleKey &&
        other.dreamId == dreamId &&
        other.dreamTitleKey == dreamTitleKey &&
        other.dreamCost == dreamCost &&
        other.track == track &&
        other.boardPosition == boardPosition &&
        other.cashOnHand == cashOnHand &&
        other.statement == statement &&
        other.balanceSheet == balanceSheet &&
        other.charityTurnsRemaining == charityTurnsRemaining &&
        other.downsizedTurnsRemaining == downsizedTurnsRemaining &&
        other.fastTrackCashFlowDay == fastTrackCashFlowDay &&
        other.fastTrackAddedCashFlow == fastTrackAddedCashFlow &&
        other.boughtDream == boughtDream &&
        other.isBot == isBot;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        colorValue,
        professionId,
        professionTitleKey,
        dreamId,
        dreamTitleKey,
        dreamCost,
        track,
        boardPosition,
        cashOnHand,
        statement,
        balanceSheet,
        charityTurnsRemaining,
        downsizedTurnsRemaining,
        fastTrackCashFlowDay,
        fastTrackAddedCashFlow,
        boughtDream,
        isBot,
      );
}
