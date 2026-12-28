import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/features/gameplay/logic/mulberry32.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/board_config.dart';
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

  group('Difficulty Config Tests', () {
    test('LevelConfig returns correct difficulty tier names', () {
      expect(LevelConfig.getDifficultyTierName(1), equals('Tutorial'));
      expect(LevelConfig.getDifficultyTierName(5), equals('Tutorial'));
      expect(LevelConfig.getDifficultyTierName(15), equals('Easy'));
      expect(LevelConfig.getDifficultyTierName(60), equals('Normal'));
      expect(LevelConfig.getDifficultyTierName(150), equals('Medium'));
      expect(LevelConfig.getDifficultyTierName(300), equals('Hard'));
      expect(LevelConfig.getDifficultyTierName(600), equals('Expert'));
      expect(LevelConfig.getDifficultyTierName(2000), equals('Master'));
      expect(LevelConfig.getDifficultyTierName(6000), equals('Endless'));
    });
  });

  group('Procedural Level Generator & Solver Tests', () {
    test('100 generated levels are 100% solvable without deadlock', () {
      for (int level = 1; level <= 100; level++) {
        final seed = level * 7919 + 12345;
        final board = LevelGenerator.generate(level: level, seed: seed);

        expect(board.arrows.isNotEmpty, isTrue, reason: 'Level $level has no arrows');
        expect(board.solveResult.isSolvable, isTrue, reason: 'Level $level is unsolvable');

        // Forward Solver Verification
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
