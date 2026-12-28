import 'dart:math' as math;

class LevelConfig {
  final int width;
  final int height;
  final int maxLen;

  const LevelConfig(this.width, this.height, this.maxLen);

  static LevelConfig forLevel(int level) {
    if (level <= 1) return const LevelConfig(5, 6, 2);
    if (level <= 10) return const LevelConfig(6, 7, 2);
    if (level <= 50) return const LevelConfig(6, 8, 3);
    if (level <= 100) return const LevelConfig(7, 9, 3);
    if (level <= 250) return const LevelConfig(8, 10, 4);
    if (level <= 500) return const LevelConfig(10, 12, 5);
    if (level <= 1000) return const LevelConfig(12, 14, 6);
    final w = math.min(14 + ((level / 500).floor()), 38);
    final h = math.min(16 + ((level / 400).floor()), 56);
    final maxLen = math.min(6 + ((level / 300).floor()), 30);
    return LevelConfig(w, h, maxLen);
  }

  static String getDifficultyTierName(int level) {
    if (level <= 10) return 'Tutorial';
    if (level <= 50) return 'Easy';
    if (level <= 100) return 'Normal';
    if (level <= 250) return 'Medium';
    if (level <= 500) return 'Hard';
    if (level <= 1000) return 'Expert';
    if (level <= 5000) return 'Master';
    return 'Endless';
  }
}
