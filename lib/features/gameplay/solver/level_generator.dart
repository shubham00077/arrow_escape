import 'dart:math' as math;
import '../logic/mulberry32.dart';
import '../models/arrow.dart';
import '../models/board_config.dart';
import '../models/board_shapes.dart';
import '../models/level_data.dart';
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
  final LevelData levelData;
  final BoardShape shape;

  const GeneratedBoard({
    required this.width,
    required this.height,
    required this.mask,
    required this.own,
    required this.arrows,
    required this.solveResult,
    required this.difficultyTier,
    required this.levelData,
    required this.shape,
  });
}

class LevelGenerator {
  // PRD Colors: 0=Blue, 1=Green, 2=Yellow, 3=Pink
  static const List<Point2D> d4 = [
    Point2D(0, -1), // Up
    Point2D(1, 0),  // Right
    Point2D(0, 1),  // Down
    Point2D(-1, 0), // Left
  ];

  static GeneratedBoard generate({
    required int level,
    required int seed,
    int maxRetries = 6,
  }) {
    GeneratedBoard? bestBoard;
    for (int retry = 0; retry < maxRetries; retry++) {
      final currentSeed = (seed + retry * 997) & 0xFFFFFFFF;
      final board = _tryGenerateSingle(level, currentSeed);
      if (board.solveResult.isSolvable && board.arrows.isNotEmpty) {
        if (bestBoard == null || board.arrows.length > bestBoard.arrows.length) {
          bestBoard = board;
        }
        // Good density achieved
        final maskCells = board.mask.where((m) => m).length;
        final covered = board.arrows.fold<int>(0, (s, a) => s + a.pts.length);
        if (covered >= maskCells * 0.80) {
          return board;
        }
      }
    }
    return bestBoard ?? _tryGenerateSingle(level, seed);
  }

  static GeneratedBoard _tryGenerateSingle(int level, int seed) {
    final rng = Mulberry32(seed);
    final cfg = LevelConfig.forLevel(level);
    final shape = BoardShape.getForLevel(level);
    final width = (shape.width * cfg.shapeScale).round().clamp(shape.width, 32);
    final height = (shape.height * cfg.shapeScale).round().clamp(shape.height, 34);
    final mask = shape.getMask(scale: cfg.shapeScale);
    final own = List<int>.filled(width * height, -1);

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

    int freeNeighborsCount(int x, int y, Set<int> localSeen) {
      int c = 0;
      for (final d in d4) {
        final nx = x + d.x;
        final ny = y + d.y;
        if (isFree(nx, ny) && !localSeen.contains(ny * width + nx)) c++;
      }
      return c;
    }

    final List<int> maskIndices = [];
    for (int i = 0; i < width * height; i++) {
      if (mask[i]) maskIndices.add(i);
    }

    void shuffleInts(List<int> list) {
      for (int i = list.length - 1; i > 0; i--) {
        final j = rng.nextInt(i + 1);
        final tmp = list[i];
        list[i] = list[j];
        list[j] = tmp;
      }
    }

    final List<Arrow> arrows = [];

    // Two passes: Pass 1 places long, twisting, deeply blocking arrows;
    // Pass 2 packs remaining tight corners with shorter interlocking arrows.
    for (int pass = 0; pass < 2; pass++) {
      final minAllowedLen = pass == 0 ? cfg.minLen : 2;
      final candidates = maskIndices.where((i) => own[i] < 0).toList();
      shuffleInts(candidates);

      for (final headIdx in candidates) {
        if (own[headIdx] >= 0) continue;
        final hx = headIdx % width;
        final hy = headIdx ~/ width;
        final headPt = Point2D(hx, hy);

        // Find all directions whose exit ray contains NO already-placed arrows.
        // Score directions higher if their ray passes over MORE unoccupied mask cells
        // so future arrows will cross & block it, creating extreme difficulty!
        final List<({Point2D dir, int score, List<Point2D> rays})> validDirs = [];
        for (final d in d4) {
          final rays = rayCells(headPt, d);
          final blockedByPlaced = rays.any((rc) => own[rc.y * width + rc.x] >= 0);
          if (blockedByPlaced) continue;

          // Back cell must be free to start polyline body
          final bx = hx - d.x;
          final by = hy - d.y;
          if (!isFree(bx, by)) continue;

          final emptyMaskInRay = rays.where((rc) => mask[rc.y * width + rc.x]).length;
          validDirs.add((dir: d, score: emptyMaskInRay, rays: rays));
        }

        if (validDirs.isEmpty) continue;

        // Sort descending by emptyMaskInRay so inward-pointing, deeply interlocked arrows are strongly preferred
        validDirs.sort((a, b) => b.score.compareTo(a.score));
        final pickIdx = (validDirs.length > 1 && rng.nextDouble() < 0.25) ? 1 : 0;
        final chosen = validDirs[pickIdx];
        final raySet = chosen.rays.map((r) => r.y * width + r.x).toSet();

        // Grow tail backwards from head -> neck -> ...
        final neck = Point2D(hx - chosen.dir.x, hy - chosen.dir.y);
        final revBody = <Point2D>[headPt, neck];
        final seen = <int>{headIdx, neck.y * width + neck.x};
        Point2D lastGrowDir = Point2D(-chosen.dir.x, -chosen.dir.y);

        final targetLen = pass == 0
            ? (cfg.minLen + rng.nextInt(math.max(1, cfg.maxLen - cfg.minLen + 1)))
            : (2 + rng.nextInt(4));

        while (revBody.length < targetLen) {
          final curr = revBody.last;
          final nextOpts = <Point2D>[];
          for (final d in d4) {
            final nx = curr.x + d.x;
            final ny = curr.y + d.y;
            final nIdx = ny * width + nx;
            if (isFree(nx, ny) && !seen.contains(nIdx) && !raySet.contains(nIdx)) {
              nextOpts.add(d);
            }
          }
          if (nextOpts.isEmpty) break;

          // Warnsdorff + high-turn labyrinth bias for dense twisting snakes
          nextOpts.sort((a, b) {
            final aIdx = (curr.y + a.y) * width + (curr.x + a.x);
            final bIdx = (curr.y + b.y) * width + (curr.x + b.x);
            final aDeg = freeNeighborsCount(curr.x + a.x, curr.y + a.y, seen);
            final bDeg = freeNeighborsCount(curr.x + b.x, curr.y + b.y, seen);
            final aTurn = (a.x != lastGrowDir.x || a.y != lastGrowDir.y) ? 0 : 1;
            final bTurn = (b.x != lastGrowDir.x || b.y != lastGrowDir.y) ? 0 : 1;
            final aScore = aDeg * 2 + aTurn + (raySet.contains(aIdx) ? 10 : 0);
            final bScore = bDeg * 2 + bTurn + (raySet.contains(bIdx) ? 10 : 0);
            return aScore.compareTo(bScore);
          });

          final pick = (nextOpts.length > 1 && rng.nextDouble() < 0.25)
              ? nextOpts[1]
              : nextOpts.first;
          lastGrowDir = pick;
          final nextPt = Point2D(curr.x + pick.x, curr.y + pick.y);
          revBody.add(nextPt);
          seen.add(nextPt.y * width + nextPt.x);
        }

        if (revBody.length < minAllowedLen) continue;

        final pts = revBody.reversed.toList(); // tail -> ... -> head
        final id = arrows.length;
        for (final pt in pts) {
          own[pt.y * width + pt.x] = id;
        }
        // Color by region/index for vibrant multi-color look
        final ci = (id + (hx ~/ 6) + (hy ~/ 6)) % 4;
        arrows.add(
          Arrow(
            id: id,
            pts: pts,
            d: chosen.dir,
            l: pts.length.toDouble(),
            ci: ci,
            rayLength: chosen.rays.length,
          ),
        );
      }
    }

    final solver = PuzzleSolver(width: width, height: height, mask: mask);
    final solveResult = solver.solve(arrows, own);

    final int arrowCount = arrows.length;
    final int threeStarsMax = arrowCount;
    final int twoStarsMax = arrowCount + math.max<int>(3, (arrowCount * 0.15).round());
    final int? challengeMaxMoves = cfg.maxMoves != null
        ? arrowCount + (cfg.difficulty == LevelDifficulty.hard ? 3 : 5)
        : null;

    final levelData = LevelData(
      id: level,
      difficulty: cfg.difficulty,
      width: width,
      height: height,
      arrows: arrows,
      solutionOrder: solveResult.solutionOrder,
      starThresholds: StarThresholds(
        threeStarsMaxMoves: threeStarsMax,
        twoStarsMaxMoves: twoStarsMax,
      ),
      maxMoves: challengeMaxMoves,
    );

    return GeneratedBoard(
      width: width,
      height: height,
      mask: mask,
      own: own,
      arrows: arrows,
      solveResult: solveResult,
      difficultyTier: LevelConfig.getDifficultyTierName(level),
      levelData: levelData,
      shape: shape,
    );
  }
}
