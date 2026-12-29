import 'package:flutter/services.dart';
import 'game_storage.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  bool get _soundOn => GameStorage().data.sound;
  bool get _musicOn => GameStorage().data.music;
  bool get _hapticOn => GameStorage().data.haptic;

  void playClick() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playSelect() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    if (_hapticOn) HapticFeedback.selectionClick();
  }

  void playValidMove() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playInvalidMove() {
    if (_soundOn) SystemSound.play(SystemSoundType.alert);
    vibrateHeavy();
  }

  void playHint() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playUndo() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playWin() {
    if (_soundOn) SystemSound.play(SystemSoundType.click);
    vibrateHeavy();
  }

  void playGameOver() {
    if (_soundOn) SystemSound.play(SystemSoundType.alert);
    vibrateHeavy();
  }

  void updateMusicState() {
    // Hook for background music playback controlled via Settings.
    if (!_musicOn) return;
  }

  void vibrateLight() {
    if (_hapticOn) HapticFeedback.lightImpact();
  }

  void vibrateHeavy() {
    if (_hapticOn) HapticFeedback.heavyImpact();
  }
}
