enum LevelDifficulty {
  easy,
  medium,
  hard,
}

class LevelConfig {
  final int maxLen;
  final int minLen;
  final double shapeScale;
  final LevelDifficulty difficulty;
  final int? maxMoves;

  const LevelConfig({
    required this.minLen,
    required this.maxLen,
    required this.shapeScale,
    required this.difficulty,
    this.maxMoves,
  });

  static LevelDifficulty difficultyForLevel(int level) {
    if (level <= 50) return LevelDifficulty.easy;
    if (level <= 100) return LevelDifficulty.medium;
    return LevelDifficulty.hard;
  }

  static String getDifficultyTierName(int level) {
    switch (difficultyForLevel(level)) {
      case LevelDifficulty.easy:
        return 'Easy';
      case LevelDifficulty.medium:
        return 'Medium';
      case LevelDifficulty.hard:
        return 'Hard';
    }
  }

  static LevelConfig forLevel(int level) {
    final diff = difficultyForLevel(level);
    // Every level is dense and challenging, scaling up infinitely!
    if (level <= 20) {
      return LevelConfig(
        minLen: 3,
        maxLen: 10,
        shapeScale: 1.0,
        difficulty: diff,
      );
    }
    if (level <= 50) {
      return LevelConfig(
        minLen: 4,
        maxLen: 14,
        shapeScale: 1.05,
        difficulty: diff,
      );
    }
    if (level <= 100) {
      final isChallenge = level % 5 == 0;
      return LevelConfig(
        minLen: 4,
        maxLen: 18,
        shapeScale: 1.18,
        difficulty: diff,
        maxMoves: isChallenge ? 0 : null,
      );
    }
    // Unlimited Hard levels (101 -> infinity)
    final isChallenge = level % 5 == 0;
    final extraScale = ((level - 100) / 100.0).clamp(0.0, 0.35);
    return LevelConfig(
      minLen: 5,
      maxLen: 22,
      shapeScale: 1.25 + extraScale,
      difficulty: diff,
      maxMoves: isChallenge ? 0 : null,
    );
  }
}
