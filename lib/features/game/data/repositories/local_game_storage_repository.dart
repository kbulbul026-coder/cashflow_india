import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/game_storage_repository.dart';
import '../../presentation/bloc/game_state.dart';

class LocalGameStorageRepository implements GameStorageRepository {
  LocalGameStorageRepository({this.prefs});

  static const String storageKey = 'cashflow_india_saved_game_v1';

  SharedPreferences? prefs;

  Future<SharedPreferences> _getPrefs() async {
    return prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<void> saveGame(GameState state) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(state.toJson());
    await prefs.setString(storageKey, encoded);
  }

  @override
  Future<GameState?> loadGame() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return GameState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearGame() async {
    final prefs = await _getPrefs();
    await prefs.remove(storageKey);
  }
}

class InMemoryGameStorageRepository implements GameStorageRepository {
  GameState? _saved;

  @override
  Future<void> saveGame(GameState state) async {
    _saved = state;
  }

  @override
  Future<GameState?> loadGame() async => _saved;

  @override
  Future<void> clearGame() async {
    _saved = null;
  }
}
