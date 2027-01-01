import '../../presentation/bloc/game_state.dart';

abstract interface class GameStorageRepository {
  Future<void> saveGame(GameState state);

  Future<GameState?> loadGame();

  Future<void> clearGame();
}
