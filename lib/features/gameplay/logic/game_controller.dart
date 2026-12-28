import 'dart:math' as math;
import '../models/arrow.dart';
import '../models/game_mode.dart';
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
  int width = 5;
  int height = 6;
  List<bool> mask = [];
  List<int> own = [];
  List<Arrow> arrows = [];
  int hearts = 3;
  int hints = 3;
  int undos = 3;
  List<UndoSnapshot> undoStack = [];
  bool isOver = false;
  int? hintArrowId;
  double? hintUntilTime;
  List<Particle> particles = [];
  SolveResult? currentSolveResult;
  String difficultyTier = 'Easy';

  int combo = 0;
  double lastOkTime = 0;
  int taps = 0;
  int movesUsed = 0;
  int maxAllowedMoves = 0;
  int countdownTimeSeconds = 60;

  String mode = 'classic';
  int curLevel = 1;
  GameModeConfig modeConfig = GameModeConfig.modes[GameModeType.classic]!;

  static int getTodayKey() {
    final now = DateTime.now();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  static int getYesterdayKey() {
    final prev = DateTime.now().subtract(const Duration(days: 1));
    return prev.year * 10000 + prev.month * 100 + prev.day;
  }

  static int getDailyLevel() {
    return 8 + (getTodayKey() % 10);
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

  bool isArrowClear(Arrow a) {
    final exitCells = rayCells(a.pts.last, a.d);
    return exitCells.every((cell) => own[cell.y * width + cell.x] < 0);
  }

  void generateBoard(int level, int seed, {String modeId = 'classic'}) {
    curLevel = level;
    mode = modeId;
    modeConfig = GameModeConfig.getByModeId(modeId);

    final generated = LevelGenerator.generate(level: level, seed: seed);

    width = generated.width;
    height = generated.height;
    mask = generated.mask;
    own = generated.own;
    arrows = generated.arrows;
    currentSolveResult = generated.solveResult;
    difficultyTier = generated.difficultyTier;

    hearts = modeConfig.initialHearts;
    hints = 3;
    undos = 3;
    undoStack.clear();
    isOver = false;
    hintArrowId = null;
    hintUntilTime = null;
    particles.clear();
    combo = 0;
    taps = 0;
    movesUsed = 0;
    maxAllowedMoves = arrows.length + modeConfig.extraMoveAllowance;
    countdownTimeSeconds = modeConfig.timeLimitSeconds > 0 ? modeConfig.timeLimitSeconds : 60;
  }

  int get remainingArrows => arrows.where((a) => a.alive).length;

  int pickAt(double wx, double wy) {
    int best = -1;
    double bd = 0.8;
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
          ? 2.0 + rng.nextDouble() * 6.0
          : 1.0 + rng.nextDouble() * 3.0;
      particles.add(Particle(
        x: x,
        y: y,
        vx: math.cos(a) * s,
        vy: math.sin(a) * s - (isWinConfetti ? 5.0 : 0.0),
        life: 1.0,
        gravity: isWinConfetti ? 10.0 : 0.0,
        rate: isWinConfetti
            ? 0.12 + rng.nextDouble() * 0.12
            : 1.6,
        size: isWinConfetti ? 0.5 : 1.6,
        colorIndex: rng.nextInt(6),
      ));
    }
  }

  void updateParticles(double dt) {
    for (final p in particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += p.gravity * dt;
      p.life -= dt * p.rate;
    }
    particles.removeWhere((p) => p.life <= 0);
  }
}
