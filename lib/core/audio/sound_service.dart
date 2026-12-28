import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SoundEffect {
  diceRoll('sounds/dice_roll.wav'),
  payday('sounds/payday.wav'),
  buyAsset('sounds/buy_asset.wav'),
  doodad('sounds/doodad.wav'),
  victory('sounds/victory.wav');

  const SoundEffect(this.assetPath);

  final String assetPath;
}

abstract interface class SoundService {
  bool get isMuted;

  void setMuted(bool muted);

  Future<void> play(SoundEffect effect);

  Future<void> dispose();
}

class NoopSoundService implements SoundService {
  NoopSoundService({this.isMuted = false});

  @override
  bool isMuted;

  @override
  void setMuted(bool muted) => isMuted = muted;

  @override
  Future<void> play(SoundEffect effect) async {}

  @override
  Future<void> dispose() async {}
}

class AudioPlayerSoundService implements SoundService {
  AudioPlayerSoundService() : _player = _tryCreatePlayer();

  final AudioPlayer? _player;
  bool _isMuted = false;

  static AudioPlayer? _tryCreatePlayer() {
    try {
      return AudioPlayer();
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isMuted => _isMuted;

  @override
  void setMuted(bool muted) {
    _isMuted = muted;
  }

  @override
  Future<void> play(SoundEffect effect) async {
    if (_isMuted) return;
    final player = _player;
    if (player == null) return;
    try {
      await player.stop();
      await player.play(AssetSource(effect.assetPath));
    } catch (_) {
      // Gracefully ignore audio playback errors in headless or test environments.
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {
      // Ignore disposal errors when platform plugin is unavailable.
    }
  }
}

class SoundCubit extends Cubit<bool> {
  SoundCubit(this._soundService) : super(_soundService.isMuted);

  final SoundService _soundService;

  void toggleMute() {
    final nextMuted = !state;
    _soundService.setMuted(nextMuted);
    emit(nextMuted);
  }

  void setMuted(bool muted) {
    _soundService.setMuted(muted);
    emit(muted);
  }
}
