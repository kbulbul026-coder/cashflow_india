import 'balance_sheet.dart';
import 'financial_statement.dart';

enum TrackType { ratRace, fastTrack }

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.track,
    required this.boardPosition,
    required this.cashOnHand,
    required this.statement,
    required this.balanceSheet,
  });

  final String id;
  final String name;
  final TrackType track;
  final int boardPosition;
  final int cashOnHand;
  final FinancialStatement statement;
  final BalanceSheet balanceSheet;

  Player copyWith({
    String? id,
    String? name,
    TrackType? track,
    int? boardPosition,
    int? cashOnHand,
    FinancialStatement? statement,
    BalanceSheet? balanceSheet,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      track: track ?? this.track,
      boardPosition: boardPosition ?? this.boardPosition,
      cashOnHand: cashOnHand ?? this.cashOnHand,
      statement: statement ?? this.statement,
      balanceSheet: balanceSheet ?? this.balanceSheet,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player &&
        other.id == id &&
        other.name == name &&
        other.track == track &&
        other.boardPosition == boardPosition &&
        other.cashOnHand == cashOnHand &&
        other.statement == statement &&
        other.balanceSheet == balanceSheet;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        track,
        boardPosition,
        cashOnHand,
        statement,
        balanceSheet,
      );
}
