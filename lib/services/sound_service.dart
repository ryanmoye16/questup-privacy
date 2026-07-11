import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Types of sound effects played throughout the app.
enum SoundType {
  complete,      // Habit completed
  achievement,   // Achievement unlocked
  levelUp,       // Level up celebration
  streakBreak,   // Streak lost
  coinEarn,      // Coins earned
  questComplete, // Quest chain finished
  click,         // UI click feedback
}

/// Plays sound effects for in-app events.
///
/// Sound assets live in `assets/sounds/` (one MP3 per [SoundType]).
/// The service is a singleton so the volume / enabled state persists
/// across screens without re-reading SharedPreferences each call.
///
/// On web, sound playback is skipped (audioplayers has limited browser
/// support and the app relies on haptics + visual cues there). Haptic
/// feedback and visual cues (snackbars, dialogs) always accompany sounds.
class SoundService {
  static SoundService? _instance;
  bool _soundEnabled = true;
  double _volume = 0.7;
  AudioPlayer? _player;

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
    _player = AudioPlayer();
    await _player!.setVolume(_volume);
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _player?.setVolume(_volume);
  }

  Future<void> play(SoundType type) async {
    if (!_soundEnabled) return;
    if (kIsWeb) return;
    if (_player == null) return;

    try {
      final assetPath = switch (type) {
        SoundType.complete     => 'sounds/complete.mp3',
        SoundType.achievement   => 'sounds/achievement.mp3',
        SoundType.levelUp       => 'sounds/levelup.mp3',
        SoundType.streakBreak   => 'sounds/streakbreak.mp3',
        SoundType.coinEarn      => 'sounds/coin.mp3',
        SoundType.questComplete => 'sounds/questcomplete.mp3',
        SoundType.click         => 'sounds/click.mp3',
      };

      final volumeForType = type == SoundType.click ? _volume * 0.5 : _volume;
      await _player!.play(
        AssetSource(assetPath),
        volume: volumeForType,
      );
    } catch (e) {
      // Sound file missing or playback error — haptics and visual feedback still play.
      debugPrint('SoundService: failed to play $type: $e');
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
    _player?.dispose();
    _player = null;
    _instance = null;
  }
}
