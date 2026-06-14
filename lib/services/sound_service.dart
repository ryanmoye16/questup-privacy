import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

enum SoundType {
  complete,      // Habit completed
  achievement,   // Achievement unlocked
  levelUp,       // Level up celebration
  streakBreak,   // Streak lost
  coinEarn,      // Coins earned
  questComplete, // Quest chain finished
  click,         // UI click feedback
}

class SoundService {
  static SoundService? _instance;
  final AudioPlayer _player = AudioPlayer();
  bool _soundEnabled = true;
  double _volume = 0.7;

  bool get soundEnabled => _soundEnabled;
  double get volume => _volume;

  /// Get singleton instance, creating if needed.
  factory SoundService() {
    _instance ??= SoundService._();
    return _instance!;
  }

  SoundService._();

  /// Initialize the sound service. Call once before use.
  Future<void> initialize() async {
    await _player.setVolume(_volume);
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _player.setVolume(_volume);
  }

  Future<void> play(SoundType type) async {
    if (!_soundEnabled) return;

    // Audio assets are not bundled yet. The audioplayers package
    // logs a 404 to the JS console on web (and an exception on
    // native) every time play() is called with a missing asset.
    // We swallow the error silently and let the rest of the UI
    // feedback (haptics, snackbars, dialogs) carry the user cue.
    // To enable sounds, drop mp3 files into assets/sounds/ and
    // add the directory to pubspec.yaml's flutter.assets list.
    if (kIsWeb) return;
    try {
      switch (type) {
        case SoundType.complete:
          await _player.play(AssetSource('sounds/complete.mp3'), volume: _volume);
        case SoundType.achievement:
          await _player.play(AssetSource('sounds/achievement.mp3'), volume: _volume);
        case SoundType.levelUp:
          await _player.play(AssetSource('sounds/levelup.mp3'), volume: _volume);
        case SoundType.streakBreak:
          await _player.play(AssetSource('sounds/streakbreak.mp3'), volume: _volume);
        case SoundType.coinEarn:
          await _player.play(AssetSource('sounds/coin.mp3'), volume: _volume);
        case SoundType.questComplete:
          await _player.play(AssetSource('sounds/questcomplete.mp3'), volume: _volume);
        case SoundType.click:
          await _player.play(AssetSource('sounds/click.mp3'), volume: _volume * 0.5);
      }
    } catch (_) {
      // Sound file not bundled — haptics and visual feedback still play.
    }
  }

  Future<void> playComplete() => play(SoundType.complete);
  Future<void> playAchievement() => play(SoundType.achievement);
  Future<void> playLevelUp() => play(SoundType.levelUp);
  Future<void> playStreakBreak() => play(SoundType.streakBreak);
  Future<void> playCoinEarn() => play(SoundType.coinEarn);
  Future<void> playQuestComplete() => play(SoundType.questComplete);
  Future<void> playClick() => play(SoundType.click);

  /// Release audio resources. Call when sound service is no longer needed.
  void dispose() {
    _player.dispose();
    _instance = null;
  }
}