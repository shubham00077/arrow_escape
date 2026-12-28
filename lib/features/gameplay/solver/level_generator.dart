import 'dart:math' as math;
import '../logic/mulberry32.dart';
import '../models/arrow.dart';
import '../models/board_config.dart';
import '../models/point_2d.dart';
import 'puzzle_solver.dart';

class GeneratedBoard {
  final int width;
  final int height;
  final List<bool> mask;
  final List<int> own;
  final List<Arrow> arrows;
  final SolveResult solveResult;
  final String difficultyTier;

  const GeneratedBoard({
    required this.width,
    required this.height,
    required this.mask,
    required this.own,
    required this.arrows,
    required this.solveResult,
    required this.difficultyTier,
  });
}

class LevelGenerator {
  static const List<Point2D> d4 = [
    Point2D(1, 0),
    Point2D(-1, 0),
    Point2D(0, 1),
    Point2D(0, -1),
  ];

  static GeneratedBoard generate({
    required int level,
    required int seed,
    int maxRetries = 10,
  }) {
    for (int retry = 0; retry < maxRetries; retry++) {
      final currentSeed = (seed + retry * 997) & 0xFFFFFFFF;
      final board = _tryGenerateSingle(level, currentSeed);
      if (board.solveResult.isSolvable && board.arrows.isNotEmpty) {
        return board;
      }
    }
    // Fallback guaranteed simple level if all retries failed
    return _tryGenerateSingle(1, 12345);
  }

  static GeneratedBoard _tryGenerateSingle(int level, int seed) {
    final rng = Mulberry32(seed);
    final cfg = LevelConfig.forLevel(level);
    final width = cfg.width;
    final height = cfg.height;

    final mask = List<bool>.filled(width * height, false);
    final List<List<double>> blobs = [
      [width / 2.0, height / 2.0, 0.38, 0.38]
    ];
    final extraBlobs = 2 + rng.nextInt(3);
    for (int i = 0; i < extraBlobs; i++) {
      blobs.add([
        rng.nextDouble() * width,
        rng.nextDouble() * height,
        0.15 + rng.nextDouble() * 0.25,
        0.12 + rng.nextDouble() * 0.22,
      ]);
    }

    for (final b in blobs) {
      final cx = b[0], cy = b[1], rx = b[2], ry = b[3];
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final termX = (x - cx) / (rx * width);
          final termY = (y - cy) / (ry * height);
          if (termX * termX + termY * termY < 1.0) {
            mask[y * width + x] = true;
          }
        }
      }
    }

    final own = List<int>.filled(width * height, -1);
    final List<Arrow> arrows = [];

    final List<int> cells = [];
    for (int i = 0; i < width * height; i++) {
      if (mask[i]) cells.add(i);
    }
    for (int i = cells.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = cells[i];
      cells[i] = cells[j];
      cells[j] = tmp;
    }

    bool isFree(int x, int y) {
      return x >= 0 &&
          y >= 0 &&
          x < width &&
          y < height &&
          mask[y * width + x] &&
          own[y * width + x] < 0;
    }

    List<Point2D> rayCells(Point2D p, Point2D d) {
      final List<Point2D> r = [];
      int x = p.x + d.x;
      int y = p.y + d.y;
      while (x >= 0 && y >= 0 && x < width && y < height) {
        r.add(Point2D(x, y));
        x += d.x;
        y += d.y;
      }
      return r;
    }

    for (final cc in cells) {
      if (own[cc] >= 0) continue;

      for (int at = 0; at < 8; at++) {
        final path = [Point2D(cc % width, cc ~/ width)];
        final seen = <int>{cc};
        Point2D? lastDir;
        final targetLen = 2 + rng.nextInt(cfg.maxLen - 1);

        while (path.length < targetLen) {
          final curr = path.last;
          final opts = d4.where((d) {
            final nx = curr.x + d.x;
            final ny = curr.y + d.y;
            return isFree(nx, ny) && !seen.contains(ny * width + nx);
          }).toList();

          if (opts.isEmpty) break;

          Point2D chosenDir;
          if (lastDir != null &&
              rng.nextDouble() < 0.55 &&
              opts.any((o) => o.x == lastDir!.x && o.y == lastDir!.y)) {
            chosenDir = lastDir;
          } else {
            chosenDir = opts[rng.nextInt(opts.length)];
          }

          lastDir = chosenDir;
          final nextP = Point2D(curr.x + chosenDir.x, curr.y + chosenDir.y);
          path.add(nextP);
          seen.add(nextP.y * width + nextP.x);
        }

        Map<String, dynamic>? validArrow;
        for (int len = path.length; len >= 2 && validArrow == null; len--) {
          for (final rev in [false, true]) {
            List<Point2D> p = path.sublist(0, len);
            if (rev) p = p.reversed.toList();

            final h = p.last;
            final q = p[p.length - 2];
            final dir = Point2D(h.x - q.x, h.y - q.y);
            final body = p.map((t) => t.y * width + t.x).toSet();

            final rays = rayCells(h, dir);
            final isRayClear = rays.every((rc) {
              final idx = rc.y * width + rc.x;
              return own[idx] < 0 && !body.contains(idx);
            });

            if (isRayClear) {
              validArrow = {'pts': p, 'd': dir};
              break;
            }
          }
        }

        if (validArrow != null) {
          final id = arrows.length;
          final arrow = Arrow(
            id: id,
            pts: List<Point2D>.from(validArrow['pts']),
            d: validArrow['d'] as Point2D,
            l: rng.nextDouble(),
            ci: rng.nextInt(1000),
          );
          arrows.add(arrow);
          for (final t in arrow.pts) {
            own[t.y * width + t.x] = id;
          }
          break;
        }
      }
    }

    final solver = PuzzleSolver(width: width, height: height, mask: mask);
    final solveResult = solver.solve(arrows, own);

    return GeneratedBoard(
      width: width,
      height: height,
      mask: mask,
      own: own,
      arrows: arrows,
      solveResult: solveResult,
      difficultyTier: LevelConfig.getDifficultyTierName(level),
    );
  }
}
