import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._();
  factory SoundService() => _instance;
  SoundService._();

  final AudioPlayer _player = AudioPlayer();
  bool _soundEnabled = true;

  bool get soundEnabled => _soundEnabled;

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  Future<void> playComplete() async {
    if (!_soundEnabled) return;
    await _playSystemSound();
  }

  Future<void> playAchievement() async {
    if (!_soundEnabled) return;
    await _playSystemSound();
  }

  Future<void> playLevelUp() async {
    if (!_soundEnabled) return;
    await _playSystemSound();
  }

  Future<void> _playSystemSound() async {
    // Using system sounds - no custom audio files needed
    // In production, you'd include actual sound files in assets/sounds/
    // For now this is a placeholder that won't error
    try {
      await _player.setVolume(0.3);
      // Could use AssetsAudioPlayer with bundled assets here
    } catch (_) {
      // Silently fail if audio not available
    }
  }

  void dispose() {
    _player.dispose();
  }
}
