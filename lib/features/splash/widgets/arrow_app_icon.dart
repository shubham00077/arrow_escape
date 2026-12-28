import 'package:flutter/material.dart';

class ArrowAppIconWidget extends StatelessWidget {
  final double size;

  const ArrowAppIconWidget({super.key, this.size = 130});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF040817),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: const Color(0xFF35E0FF),
          width: size * 0.045,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF35E0FF).withOpacity(0.35),
            blurRadius: 30,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: CustomPaint(
          size: Size(size, size),
          painter: _ArrowIconPainter(),
        ),
      ),
    );
  }
}

class _ArrowIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final k = w / 100.0;

    void drawPolyArrow(List<Offset> pts, Color color) {
      if (pts.isEmpty) return;
      final strokePaint = Paint()
        ..color = color
        ..strokeWidth = 5.2 * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final path = Path();
      path.moveTo(pts.first.dx * k, pts.first.dy * k);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx * k, pts[i].dy * k);
      }
      canvas.drawPath(path, strokePaint);

      // Arrow head polygon at the tip
      if (pts.length >= 2) {
        final tip = pts.last;
        final prev = pts[pts.length - 2];
        final dx = (tip.dx - prev.dx).clamp(-1.0, 1.0);
        final dy = (tip.dy - prev.dy).clamp(-1.0, 1.0);
        final nx = -dy;
        final ny = dx;

        final headPath = Path();
        headPath.moveTo((tip.dx + dx * 5) * k, (tip.dy + dy * 5) * k);
        headPath.lineTo((tip.dx - dx * 3 + nx * 5.5) * k, (tip.dy - dy * 3 + ny * 5.5) * k);
        headPath.lineTo((tip.dx - dx * 3 - nx * 5.5) * k, (tip.dy - dy * 3 - ny * 5.5) * k);
        headPath.close();

        canvas.drawPath(headPath, fillPaint);
      }
    }

    // Tangled Maze Arrows Palette matching Image 1
    const pink = Color(0xFFFF4FA3);
    const yellow = Color(0xFFFFD447);
    const green = Color(0xFF6DFF8A);
    const cyan = Color(0xFF35E0FF);
    const red = Color(0xFFFF4D5E);
    const purple = Color(0xFFB78BFF);

    // Top Pink Arrow
    drawPolyArrow([const Offset(12, 14), const Offset(32, 14)], pink);

    // Top Yellow U-Arrow
    drawPolyArrow([
      const Offset(12, 30),
      const Offset(32, 30),
      const Offset(32, 22),
      const Offset(12, 22),
    ], yellow);

    // Cyan Vertical Top Arrow
    drawPolyArrow([
      const Offset(52, 26),
      const Offset(52, 14),
      const Offset(64, 14),
    ], cyan);

    // Purple S-Arrow
    drawPolyArrow([
      const Offset(44, 34),
      const Offset(44, 14),
      const Offset(40, 14),
    ], purple);

    // Yellow Top Right Loop
    drawPolyArrow([
      const Offset(88, 30),
      const Offset(72, 30),
      const Offset(72, 18),
      const Offset(88, 18),
    ], yellow);

    // Green Left Snake Arrow
    drawPolyArrow([
      const Offset(38, 42),
      const Offset(22, 42),
      const Offset(22, 34),
      const Offset(12, 34),
    ], green);

    // Middle Red Arrow
    drawPolyArrow([
      const Offset(62, 48),
      const Offset(62, 40),
      const Offset(42, 40),
      const Offset(42, 48),
    ], red);

    // Middle Pink Loop
    drawPolyArrow([
      const Offset(22, 54),
      const Offset(36, 54),
      const Offset(36, 48),
      const Offset(22, 48),
    ], pink);

    // Bottom Left Red Snake
    drawPolyArrow([
      const Offset(12, 68),
      const Offset(24, 68),
      const Offset(24, 78),
      const Offset(18, 78),
      const Offset(18, 90),
      const Offset(24, 90),
    ], red);

    // Bottom Green Snake
    drawPolyArrow([
      const Offset(30, 68),
      const Offset(18, 68),
      const Offset(18, 86),
    ], green);

    // Bottom Yellow Wavy Arrow
    drawPolyArrow([
      const Offset(48, 78),
      const Offset(34, 78),
      const Offset(34, 88),
      const Offset(22, 88),
    ], yellow);

    // Bottom Pink Wavy Loop
    drawPolyArrow([
      const Offset(70, 72),
      const Offset(52, 72),
      const Offset(52, 82),
      const Offset(60, 82),
      const Offset(60, 90),
    ], pink);

    // Bottom Cyan U-Arrow Right
    drawPolyArrow([
      const Offset(74, 64),
      const Offset(74, 80),
      const Offset(86, 80),
      const Offset(86, 64),
    ], cyan);

    // Bottom Right Red Arrow
    drawPolyArrow([
      const Offset(74, 86),
      const Offset(90, 86),
    ], red);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
