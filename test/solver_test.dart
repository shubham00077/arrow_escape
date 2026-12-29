import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/features/gameplay/logic/mulberry32.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/board_config.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/board_shapes.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/level_generator.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/puzzle_solver.dart';

void main() {
  group('Mulberry32 PRNG Tests', () {
    test('Mulberry32 produces identical sequence for identical seed', () {
      final rng1 = Mulberry32(12345);
      final rng2 = Mulberry32(12345);

      for (int i = 0; i < 20; i++) {
        expect(rng1.nextDouble(), equals(rng2.nextDouble()));
      }
    });
  });

  group('Difficulty & Unlimited Shapes Config Tests', () {
    test('LevelConfig returns Easy (1-50), Medium (51-100), Hard (101+) infinitely', () {
      expect(LevelConfig.getDifficultyTierName(1), equals('Easy'));
      expect(LevelConfig.getDifficultyTierName(50), equals('Easy'));
      expect(LevelConfig.getDifficultyTierName(51), equals('Medium'));
      expect(LevelConfig.getDifficultyTierName(100), equals('Medium'));
      expect(LevelConfig.getDifficultyTierName(101), equals('Hard'));
      expect(LevelConfig.getDifficultyTierName(500), equals('Hard'));
      expect(LevelConfig.getDifficultyTierName(1000), equals('Hard'));
    });

    test('Shape library includes Animals, Birds, Emojis, and Special Shapes', () {
      final categories = BoardShape.allShapes.map((s) => s.category).toSet();
      expect(categories.contains(ShapeCategory.animals), isTrue);
      expect(categories.contains(ShapeCategory.birds), isTrue);
      expect(categories.contains(ShapeCategory.emojis), isTrue);
      expect(categories.contains(ShapeCategory.shapes), isTrue);
      expect(BoardShape.allShapes.length, greaterThanOrEqualTo(24));
    });
  });

  group('Procedural Shape Labyrinth Generator & Solver Tests', () {
    test('All 150 initial levels + unlimited high levels (200, 500, 1000) are 100% solvable', () {
      final levelsToTest = [
        ...List.generate(150, (i) => i + 1),
        200,
        500,
        1000,
      ];

      for (final level in levelsToTest) {
        final seed = level * 7919 + 12345;
        final board = LevelGenerator.generate(level: level, seed: seed);

        expect(board.arrows.isNotEmpty, isTrue, reason: 'Level $level has no arrows');
        expect(board.solveResult.isSolvable, isTrue, reason: 'Level $level is unsolvable');
        expect(
          board.arrows.any((a) => a.pts.length >= 3),
          isTrue,
          reason: 'Level $level should contain long winding polyline arrows',
        );

        final solver = PuzzleSolver(
          width: board.width,
          height: board.height,
          mask: board.mask,
        );
        final solveRes = solver.solve(board.arrows, board.own);
        expect(solveRes.isSolvable, isTrue, reason: 'PuzzleSolver failed on level $level');
        expect(solveRes.solutionOrder.length, equals(board.arrows.length));
      }
    });
  });
}
