import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SoundService (logic)', () {
    setUp(() {
      // Reset singleton between tests
      SoundService().dispose();
      SharedPreferences.setMockInitialValues({});
    });

    test('factory returns singleton instance', () {
      final a = SoundService();
      final b = SoundService();
      expect(identical(a, b), isTrue);
    });

    test('soundEnabled defaults to true', () {
      expect(SoundService().soundEnabled, isTrue);
    });

    test('setSoundEnabled toggles the flag', () {
      final svc = SoundService();
      svc.setSoundEnabled(false);
      expect(svc.soundEnabled, isFalse);
      svc.setSoundEnabled(true);
      expect(svc.soundEnabled, isTrue);
    });

    test('volume defaults to 0.7', () {
      expect(SoundService().volume, 0.7);
    });

    test('setVolume clamps to [0.0, 1.0]', () {
      final svc = SoundService();
      svc.setVolume(1.5);
      expect(svc.volume, 1.0);
      svc.setVolume(-0.5);
      expect(svc.volume, 0.0);
      svc.setVolume(0.5);
      expect(svc.volume, 0.5);
    });

    test('play does not throw when player is not initialized', () async {
      // Without calling initialize(), _player is null.
      // play() should return gracefully, not throw.
      final svc = SoundService();
      await svc.play(SoundType.complete);
      await svc.play(SoundType.click);
      await svc.playAchievement();
      await svc.playLevelUp();
    });

    test('play does not throw when sound is disabled', () async {
      final svc = SoundService();
      svc.setSoundEnabled(false);
      // Should be a no-op, not throw
      await svc.play(SoundType.complete);
    });

    test('all convenience methods call play without throwing', () async {
      final svc = SoundService();
      // None of these should throw even without a real AudioPlayer
      await svc.playComplete();
      await svc.playAchievement();
      await svc.playLevelUp();
      await svc.playStreakBreak();
      await svc.playCoinEarn();
      await svc.playQuestComplete();
      await svc.playClick();
    });

    test('SoundType enum has exactly 7 values', () {
      expect(SoundType.values.length, 7);
    });

    test('dispose clears singleton', () {
      final svc = SoundService();
      svc.dispose();
      // After dispose, factory should create a new instance
      final newSvc = SoundService();
      expect(identical(svc, newSvc), isFalse);
    });
  });

  test('web guard symbol is available', () {
    expect(kIsWeb, isA<bool>());
  });
}