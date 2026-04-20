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
  static final SoundService _instance = SoundService._();
  factory SoundService() => _instance;
  SoundService._();

  final AudioPlayer _player = AudioPlayer();
  bool _soundEnabled = true;
  double _volume = 0.7;

  bool get soundEnabled => _soundEnabled;
  double get volume => _volume;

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

    // Use system sounds via URL since we don't have audio files
    // In production, you'd bundle actual sound files
    try {
      switch (type) {
        case SoundType.complete:
          // Short ascending tone
          await _player.play(
            AssetSource('sounds/complete.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.achievement:
          // Fanfare
          await _player.play(
            AssetSource('sounds/achievement.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.levelUp:
          // Victory fanfare
          await _player.play(
            AssetSource('sounds/levelup.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.streakBreak:
          // Descending tone
          await _player.play(
            AssetSource('sounds/streakbreak.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.coinEarn:
          // Coin sound
          await _player.play(
            AssetSource('sounds/coin.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.questComplete:
          // Grand completion
          await _player.play(
            AssetSource('sounds/questcomplete.mp3'),
            volume: _volume,
          );
          break;
        case SoundType.click:
          // Subtle click
          await _player.play(
            AssetSource('sounds/click.mp3'),
            volume: _volume * 0.5,
          );
          break;
      }
    } catch (e) {
      // Sound file not found - this is expected since we don't have files yet
      // Silently fail - sounds are enhancement, not critical
    }
  }

  Future<void> playComplete() => play(SoundType.complete);
  Future<void> playAchievement() => play(SoundType.achievement);
  Future<void> playLevelUp() => play(SoundType.levelUp);
  Future<void> playStreakBreak() => play(SoundType.streakBreak);
  Future<void> playCoinEarn() => play(SoundType.coinEarn);
  Future<void> playQuestComplete() => play(SoundType.questComplete);
  Future<void> playClick() => play(SoundType.click);

  void dispose() {
    _player.dispose();
  }
}

// Placeholder sound files generator for assets directory
// In a real app, you'd add actual MP3 files to assets/sounds/
class SoundAssetsChecker {
  static const List<String> requiredSounds = [
    'complete.mp3',
    'achievement.mp3',
    'levelup.mp3',
    'streakbreak.mp3',
    'coin.mp3',
    'questcomplete.mp3',
    'click.mp3',
  ];

  static Future<bool> checkSounds() async {
    // This would check if sound files exist
    // For now, return false since we don't have files
    return false;
  }
}
