import '../models/arrow.dart';
import '../models/board_config.dart';

class StarThresholds {
  final int threeStarsMaxMoves;
  final int twoStarsMaxMoves;

  const StarThresholds({
    required this.threeStarsMaxMoves,
    required this.twoStarsMaxMoves,
  });

  int calculateStars(int movesUsed) {
    if (movesUsed <= threeStarsMaxMoves) return 3;
    if (movesUsed <= twoStarsMaxMoves) return 2;
    return 1;
  }
}

class LevelData {
  final int id;
  final LevelDifficulty difficulty;
  final int width;
  final int height;
  final List<Arrow> arrows;
  final List<int> solutionOrder;
  final StarThresholds starThresholds;
  final int? maxMoves;
  final int hintAllocation;

  const LevelData({
    required this.id,
    required this.difficulty,
    required this.width,
    required this.height,
    required this.arrows,
    required this.solutionOrder,
    required this.starThresholds,
    this.maxMoves,
    this.hintAllocation = 3,
  });

  bool get hasMoveLimit => maxMoves != null;
}
