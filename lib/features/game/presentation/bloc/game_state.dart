import 'package:flutter/foundation.dart';

import '../../domain/entities/player.dart';

class GameState {
  const GameState({
    required this.players,
    required this.activePlayerIndex,
    required this.turnNumber,
  });

  final List<Player> players;
  final int activePlayerIndex;
  final int turnNumber;

  Player get activePlayer => players[activePlayerIndex];

  GameState copyWith({
    List<Player>? players,
    int? activePlayerIndex,
    int? turnNumber,
  }) {
    return GameState(
      players: players ?? this.players,
      activePlayerIndex: activePlayerIndex ?? this.activePlayerIndex,
      turnNumber: turnNumber ?? this.turnNumber,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameState &&
        listEquals(other.players, players) &&
        other.activePlayerIndex == activePlayerIndex &&
        other.turnNumber == turnNumber;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(players),
        activePlayerIndex,
        turnNumber,
      );
}
