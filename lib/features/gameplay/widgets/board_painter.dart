import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/game_controller.dart';
import '../models/arrow.dart';
import '../models/point_2d.dart';

class BoardPainter extends CustomPainter {
  final GameController game;
  final AppPalette palette;
  final double scale;
  final Offset viewOffset;
  final double cellSize;
  final double now;

  BoardPainter({
    required this.game,
    required this.palette,
    required this.scale,
    required this.viewOffset,
    required this.cellSize,
    required this.now,
  });

  Color _getArrowColor(Arrow a) {
    return AppColors.arrowColors[a.ci % AppColors.arrowColors.length];
  }

  List<Point2D> _sliceExt(Arrow a, double s) {
    final e = a.extPts;
    final n = a.pts.length;
    if (e.isEmpty || n == 0) return a.pts;
    final i = s.floor();
    final f = s - i;
    if (i >= e.length - 1) return [];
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

    // 1. Shape Silhouette Backdrop Cells (only active mask cells)
    final cellBgPaint = Paint()
      ..color = palette.boardCell.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    for (int y = 0; y < game.height; y++) {
      for (int x = 0; x < game.width; x++) {
        final idx = y * game.width + x;
        if (!game.mask[idx]) continue;

        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x * k + k * 0.04, y * k + k * 0.04, k * 0.92, k * 0.92),
          Radius.circular(k * 0.18),
        );
        canvas.drawRRect(r, cellBgPaint);

        if (game.own[idx] < 0) {
          canvas.drawCircle(
            Offset((x + 0.5) * k, (y + 0.5) * k),
            k * 0.08,
            dotPaint,
          );
        }
      }
    }

    // 2. Draw Long Winding Polyline Arrows
    for (final a in game.arrows) {
      if (a.done) continue;

      if (a.animStartTime != null) {
        final t = math.max(0.0, now - a.animStartTime!);
        final s = t * 14.0 + t * t * 75.0;
        final exitRayLen = game.width + game.height;
        if (s >= exitRayLen + a.pts.length) {
          a.done = true;
          continue;
        }
        final pts = _sliceExt(a, s);
        if (pts.isEmpty) {
          a.done = true;
          continue;
        }
        _drawPolylineArrow(canvas, a, pts, _getArrowColor(a), Offset.zero, false, k);
        continue;
      }

      Color c = _getArrowColor(a);
      Offset off = Offset.zero;
      bool glow = false;

      if (a.flashUntilTime > now) {
        c = AppColors.error;
        final q = math.sin((a.flashUntilTime - now) * 28.0) * k * 0.12;
        off = Offset(a.d.x * q, a.d.y * q);
        glow = true;
      } else if (game.hintArrowId == a.id || game.selectedArrowId == a.id) {
        glow = true;
        final pulse = (math.sin(now * 6.0) + 1.0) * 0.5;
        c = Color.lerp(c, Colors.white, pulse * 0.65) ?? Colors.white;
      }

      _drawPolylineArrow(canvas, a, a.pts, c, off, glow, k);
    }

    // 3. Particle Bursts
    game.updateParticles(0.016);
    for (final p in game.particles) {
      if (p.life <= 0) continue;
      final pColor = AppColors.arrowColors[p.colorIndex % AppColors.arrowColors.length]
          .withValues(alpha: p.life.clamp(0.0, 1.0));
      final pPaint = Paint()..color = pColor;
      canvas.drawCircle(
        Offset(p.x * k, p.y * k),
        p.size * k * 0.09,
        pPaint,
      );
    }

    canvas.restore();
  }

  void _drawPolylineArrow(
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

    final qPts = pts.map((p) => Offset((p.x + 0.5) * k, (p.y + 0.5) * k)).toList();
    final path = Path()..moveTo(qPts.first.dx, qPts.first.dy);
    for (int i = 1; i < qPts.length; i++) {
      path.lineTo(qPts[i].dx, qPts[i].dy);
    }

    // Subtle soft glow under each winding arrow
    final haloPaint = Paint()
      ..color = color.withValues(alpha: glow ? 0.48 : 0.20)
      ..strokeWidth = k * (glow ? 0.46 : 0.34)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, haloPaint);

    // Crisp main polyline body
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = k * 0.22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (glow) {
      linePaint.maskFilter = MaskFilter.blur(BlurStyle.solid, k * 0.22);
      fillPaint.maskFilter = MaskFilter.blur(BlurStyle.solid, k * 0.22);
    }

    canvas.drawPath(path, linePaint);

    // Sharp Triangle Arrowhead at head point
    final h = qPts.last;
    final d = a.d;
    final nx = -d.y.toDouble();
    final ny = d.x.toDouble();
    final tipAdvance = k * 0.34;
    final baseBack = k * 0.06;
    final halfWidth = k * 0.27;

    final headPath = Path()
      ..moveTo(h.dx + d.x * tipAdvance, h.dy + d.y * tipAdvance)
      ..lineTo(h.dx - d.x * baseBack + nx * halfWidth, h.dy - d.y * baseBack + ny * halfWidth)
      ..lineTo(h.dx - d.x * baseBack - nx * halfWidth, h.dy - d.y * baseBack - ny * halfWidth)
      ..close();

    canvas.drawPath(headPath, fillPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
