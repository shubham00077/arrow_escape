import 'dart:math' as math;
import '../models/arrow.dart';
import '../models/board_shapes.dart';
import '../models/level_data.dart';
import '../models/particle.dart';
import '../models/point_2d.dart';
import '../solver/level_generator.dart';
import '../solver/puzzle_solver.dart';

class UndoSnapshot {
  final int arrowId;
  final List<Point2D> pts;
  final Point2D d;

  UndoSnapshot({
    required this.arrowId,
    required this.pts,
    required this.d,
  });
}

class GameController {
  int width = 18;
  int height = 20;
  List<bool> mask = [];
  List<int> own = [];
  List<Arrow> arrows = [];
  List<UndoSnapshot> undoStack = [];
  bool isOver = false;
  int? selectedArrowId;
  int? hintArrowId;
  List<Particle> particles = [];
  SolveResult? currentSolveResult;
  String difficultyTier = 'Easy';
  LevelData? currentLevelData;
  BoardShape currentShape = BoardShape.allShapes.first;

  int movesUsed = 0;
  int? maxAllowedMoves;
  int hintsUsed = 0;
  int curLevel = 1;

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

  bool isArrowClear(Arrow a) {
    final exitCells = rayCells(a.pts.last, a.d);
    return exitCells.every((cell) => own[cell.y * width + cell.x] < 0);
  }

  void generateBoard(int level, int seed) {
    curLevel = level;
    final generated = LevelGenerator.generate(level: level, seed: seed);

    width = generated.width;
    height = generated.height;
    mask = generated.mask;
    own = generated.own;
    arrows = generated.arrows;
    currentSolveResult = generated.solveResult;
    difficultyTier = generated.difficultyTier;
    currentLevelData = generated.levelData;
    currentShape = generated.shape;

    undoStack.clear();
    isOver = false;
    selectedArrowId = null;
    hintArrowId = null;
    particles.clear();
    movesUsed = 0;
    hintsUsed = 0;
    maxAllowedMoves = generated.levelData.maxMoves;
  }

  int get remainingArrows => arrows.where((a) => a.alive).length;

  int calculateEarnedStars() {
    final thresholds = currentLevelData?.starThresholds;
    if (thresholds == null) return 3;
    return thresholds.calculateStars(movesUsed);
  }

  int calculateScore() {
    final stars = calculateEarnedStars();
    final remainingBonus = (maxAllowedMoves != null)
        ? math.max(0, (maxAllowedMoves! - movesUsed) * 20)
        : math.max(0, (arrows.length * 2 - movesUsed) * 10);
    return stars * 50 + remainingBonus;
  }

  int pickAt(double wx, double wy) {
    int best = -1;
    double bd = 0.85;
    final int cx = wx.floor();
    final int cy = wy.floor();

    for (int dy = -1; dy <= 1; dy++) {
      for (int dx = -1; dx <= 1; dx++) {
        final x = cx + dx;
        final y = cy + dy;
        if (x < 0 || y < 0 || x >= width || y >= height) continue;
        final id = own[y * width + x];
        if (id < 0) continue;
        final dist = math.sqrt(math.pow(wx - (x + 0.5), 2) + math.pow(wy - (y + 0.5), 2));
        if (dist < bd) {
          bd = dist;
          best = id;
        }
      }
    }
    return best;
  }

  int? getSolverHintArrowId() {
    final solver = PuzzleSolver(width: width, height: height, mask: mask);
    final result = solver.solve(arrows, own);
    return result.optimalNextArrowId;
  }

  void spawnParticles(double x, double y, int count, bool isWinConfetti) {
    final rng = math.Random();
    for (int i = 0; i < count; i++) {
      final a = rng.nextDouble() * 6.283185307179586;
      final s = isWinConfetti
          ? 2.0 + rng.nextDouble() * 5.0
          : 1.0 + rng.nextDouble() * 2.5;
      particles.add(Particle(
        x: x,
        y: y,
        vx: math.cos(a) * s,
        vy: math.sin(a) * s - (isWinConfetti ? 4.0 : 0.0),
        life: 1.0,
        gravity: isWinConfetti ? 9.0 : 0.0,
        rate: isWinConfetti ? 0.14 + rng.nextDouble() * 0.12 : 1.8,
        size: isWinConfetti ? 0.5 : 1.4,
        colorIndex: rng.nextInt(4),
      ));
    }
  }

  void updateParticles(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += p.gravity * dt;
      p.life -= dt * p.rate;
      if (p.life <= 0) {
        particles.removeAt(i);
      }
    }
  }
}
