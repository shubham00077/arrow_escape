import 'dart:math' as math;

class Point2D {
  final int x;
  final int y;
  const Point2D(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point2D &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;
}

class Mulberry32 {
  int _state;
  Mulberry32(int seed) : _state = seed & 0xFFFFFFFF;

  int _imul(int a, int b) {
    final aLow = a & 0xFFFF;
    final aHigh = (a >> 16) & 0xFFFF;
    return (aLow * b + ((aHigh * b) << 16)) & 0xFFFFFFFF;
  }

  double nextDouble() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _imul(_state ^ (_state >> 15), 1 | _state);
    t = ((t + _imul(t ^ (t >> 7), 61 | t)) ^ t) & 0xFFFFFFFF;
    int val = (t ^ (t >> 14)) & 0xFFFFFFFF;
    return val / 4294967296.0;
  }

  int nextInt(int max) {
    if (max <= 0) return 0;
    return (nextDouble() * max).floor();
  }
}

class Arrow {
  final int id;
  final List<Point2D> pts;
  final Point2D d;
  final double l;
  final int ci;
  bool alive;
  double? animStartTime;
  bool done;
  double flashUntilTime;
  int rayLength;
  List<Point2D> extPts;

  Arrow({
    required this.id,
    required this.pts,
    required this.d,
    required this.l,
    required this.ci,
    this.alive = true,
    this.animStartTime,
    this.done = false,
    this.flashUntilTime = 0.0,
    this.rayLength = 0,
    List<Point2D>? extPts,
  }) : extPts = extPts ?? [];
}

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double life;
  double gravity;
  double rate;
  double size;
  int colorIndex;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.gravity,
    required this.rate,
    required this.size,
    required this.colorIndex,
  });
}

class LevelConfig {
  final int width;
  final int height;
  final int maxLen;

  const LevelConfig(this.width, this.height, this.maxLen);

  static LevelConfig forLevel(int level) {
    if (level <= 1) return const LevelConfig(5, 6, 2);
    if (level == 2) return const LevelConfig(6, 8, 3);
    if (level == 3) return const LevelConfig(7, 9, 3);
    final w = math.min(7 + ((level * 0.9).floor()), 38);
    final h = math.min(9 + ((level * 1.3).floor()), 56);
    final maxLen = math.min(3 + ((level / 1.4).floor()), 30);
    return LevelConfig(w, h, maxLen);
  }
}

class ArrowGame {
  int width = 5;
  int height = 6;
  List<bool> mask = [];
  List<int> own = [];
  List<Arrow> arrows = [];
  int hearts = 3;
  int hints = 3;
  int undos = 3;
  List<int> stack = [];
  bool isOver = false;
  int? hintArrowId;
  double? hintUntilTime;
  List<Particle> particles = [];

  int combo = 0;
  double lastOkTime = 0;
  int taps = 0;

  String mode = 'level'; // 'level' or 'daily'
  int curLevel = 1;

  static const List<Point2D> d4 = [
    Point2D(1, 0),
    Point2D(-1, 0),
    Point2D(0, 1),
    Point2D(0, -1),
  ];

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

  List<Point2D> _rayCells(Point2D p, Point2D d) {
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
    final exitCells = _rayCells(a.pts.last, a.d);
    return exitCells.every((cell) => own[cell.y * width + cell.x] < 0);
  }

  void generateBoard(int level, int seed) {
    final rng = Mulberry32(seed);
    curLevel = level;
    final cfg = LevelConfig.forLevel(level);
    width = cfg.width;
    height = cfg.height;

    mask = List<bool>.filled(width * height, false);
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

    own = List<int>.filled(width * height, -1);
    arrows.clear();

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

            final rays = _rayCells(h, dir);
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

    hearts = 3;
    hints = 3;
    undos = 3;
    stack.clear();
    isOver = false;
    hintArrowId = null;
    hintUntilTime = null;
    particles.clear();
    combo = 0;
    taps = 0;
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
