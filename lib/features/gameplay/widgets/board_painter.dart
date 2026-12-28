import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../logic/game_controller.dart';
import '../models/arrow.dart';
import '../models/point_2d.dart';

class BoardPainter extends CustomPainter {
  final GameController game;
  final GameTheme theme;
  final bool showGrid;
  final double scale;
  final Offset viewOffset;
  final double cellSize;
  final double now;

  BoardPainter({
    required this.game,
    required this.theme,
    required this.showGrid,
    required this.scale,
    required this.viewOffset,
    required this.cellSize,
    required this.now,
  });

  Color _getArrowColor(Arrow a) {
    if (theme.isMono) {
      return theme.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);
    }
    // High contrast single-color or themed colors
    if (theme.id == 'paper') {
      return const Color(0xFF1C2430);
    }
    if (theme.id == 'neon') {
      return theme.cols[a.ci % theme.cols.length];
    }
    return theme.fg;
  }

  List<Point2D> _sliceExt(Arrow a, double s) {
    final e = a.extPts;
    final n = a.pts.length;
    final i = s.floor();
    final f = s - i;
    if (i + n >= e.length) return e.sublist(math.min(i, e.length - 1));

    Point2D lerpP(Point2D p1, Point2D p2, double frac) {
      return Point2D(
        (p1.x + (p2.x - p1.x) * frac).round(),
        (p1.y + (p2.y - p1.y) * frac).round(),
      );
    }

    final List<Point2D> out = [lerpP(e[i], e[i + 1], f)];
    for (int j = i + 1; j <= i + n - 1; j++) {
      if (j < e.length) out.add(e[j]);
    }
    if (i + n < e.length) {
      out.add(lerpP(e[i + n - 1], e[i + n], f));
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(viewOffset.dx, viewOffset.dy);
    canvas.scale(scale, scale);

    final k = cellSize;

    // 1. Grid Background Dots
    final dotPaint = Paint()
      ..color = theme.dot
      ..style = PaintingStyle.fill;

    for (int y = 0; y < game.height; y++) {
      for (int x = 0; x < game.width; x++) {
        final idx = y * game.width + x;
        if (game.mask[idx] && game.own[idx] < 0) {
          canvas.drawCircle(
            Offset((x + 0.5) * k, (y + 0.5) * k),
            k * 0.04,
            dotPaint,
          );
        }
      }
    }

    // 2. Grid Lines (Optional)
    if (showGrid) {
      final linePaint = Paint()
        ..color = theme.dot.withOpacity(0.4)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;

      for (int x = 0; x <= game.width; x++) {
        canvas.drawLine(Offset(x * k, 0), Offset(x * k, game.height * k), linePaint);
      }
      for (int y = 0; y <= game.height; y++) {
        canvas.drawLine(Offset(0, y * k), Offset(game.width * k, y * k), linePaint);
      }
    }

    // 3. Draw Thin Long Arrows
    for (final a in game.arrows) {
      if (a.done) continue;

      if (a.animStartTime != null) {
        final t = math.max(0.0, now - a.animStartTime!);
        final s = t * 12.0 + t * t * 80.0;
        final exitRayLen = game.width + game.height;
        if (s >= exitRayLen + a.pts.length) {
          a.done = true;
          continue;
        }
        final pts = _sliceExt(a, s);
        _drawSingleThinArrow(canvas, a, pts, _getArrowColor(a), Offset.zero, false, k);
        continue;
      }

      Color c = _getArrowColor(a);
      Offset off = Offset.zero;
      bool glow = false;

      if (a.flashUntilTime > now) {
        c = theme.badColor;
        final q = math.sin((a.flashUntilTime - now) * 25.0) * k * 0.1;
        off = Offset(a.d.x * q, a.d.y * q);
        glow = true;
      } else if (game.hintArrowId == a.id) {
        glow = true;
        if ((now * 4).floor() % 2 == 0) {
          c = theme.acc;
        }
      }

      _drawSingleThinArrow(canvas, a, a.pts, c, off, glow, k);
    }

    // 4. Draw Particle Explosions
    game.updateParticles(0.016);
    for (final p in game.particles) {
      if (p.life <= 0) continue;
      final pColor = theme.cols[p.colorIndex % theme.cols.length].withOpacity(p.life.clamp(0.0, 1.0));
      final pPaint = Paint()..color = pColor;
      canvas.drawCircle(
        Offset(p.x * k, p.y * k),
        p.size * k * 0.08,
        pPaint,
      );
    }

    canvas.restore();
  }

  void _drawSingleThinArrow(
    Canvas canvas,
    Arrow a,
    List<Point2D> pts,
    Color color,
    Offset offset,
    bool glow,
    double k,
  ) {
    if (pts.isEmpty) return;

    canvas.save();
    canvas.translate(offset.dx, offset.dy);

    // Thin crisp polyline stroke
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = k * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (glow) {
      linePaint.maskFilter = MaskFilter.blur(BlurStyle.solid, k * 0.3);
      fillPaint.maskFilter = MaskFilter.blur(BlurStyle.solid, k * 0.3);
    }

    final path = Path();
    final Q = pts.map((p) => Offset((p.x + 0.5) * k, (p.y + 0.5) * k)).toList();
    path.moveTo(Q.first.dx, Q.first.dy);
    for (int i = 1; i < Q.length; i++) {
      path.lineTo(Q[i].dx, Q[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Sharp Triangle Arrowhead Tip
    final h = Q.last;
    final d = a.d;
    final nx = -d.y.toDouble();
    final ny = d.x.toDouble();
    final t = k * 0.16;
    final w = k * 0.22;

    final headPath = Path();
    headPath.moveTo(
      h.dx + d.x * (t + k * 0.14),
      h.dy + d.y * (t + k * 0.14),
    );
    headPath.lineTo(
      h.dx - d.x * k * 0.06 + nx * w,
      h.dy - d.y * k * 0.06 + ny * w,
    );
    headPath.lineTo(
      h.dx - d.x * k * 0.06 - nx * w,
      h.dy - d.y * k * 0.06 - ny * w,
    );
    headPath.close();

    canvas.drawPath(headPath, fillPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
