import 'package:flutter/services.dart';
import 'game_storage.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  void playClick() {
    if (!GameStorage().data.sound) return;
    SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playOk(int comboLevel) {
    if (!GameStorage().data.sound) return;
    SystemSound.play(SystemSoundType.click);
    vibrateLight();
  }

  void playBad() {
    if (!GameStorage().data.sound) return;
    vibrateHeavy();
  }

  void playWin() {
    if (!GameStorage().data.sound) return;
    vibrateHeavy();
  }

  void playLose() {
    if (!GameStorage().data.sound) return;
    vibrateHeavy();
  }

  void playHint() {
    if (!GameStorage().data.sound) return;
    SystemSound.play(SystemSoundType.click);
  }

  void playUndo() {
    if (!GameStorage().data.sound) return;
    SystemSound.play(SystemSoundType.click);
  }

  void vibrateLight() {
    if (GameStorage().data.haptic) {
      HapticFeedback.lightImpact();
    }
  }

  void vibrateHeavy() {
    if (GameStorage().data.haptic) {
      HapticFeedback.heavyImpact();
    }
  }
}
