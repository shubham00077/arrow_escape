import 'dart:math' as math;
import 'package:flutter/material.dart';

class BluecoreLogoWidget extends StatefulWidget {
  final double size;

  const BluecoreLogoWidget({super.key, this.size = 140});

  @override
  State<BluecoreLogoWidget> createState() => _BluecoreLogoWidgetState();
}

class _BluecoreLogoWidgetState extends State<BluecoreLogoWidget> with TickerProviderStateMixin {
  late AnimationController _poweredByController;
  late AnimationController _logoController;

  late Animation<double> _poweredByOpacity;
  late Animation<Offset> _poweredBySlide;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();

    // 1. Powered By Entrance Animation (0ms to 500ms)
    _poweredByController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _poweredByOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _poweredByController, curve: Curves.easeOut),
    );
    _poweredBySlide = Tween<Offset>(
      begin: const Offset(0, -0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _poweredByController, curve: Curves.easeOutCubic),
    );

    // 2. Logo Entrance Animation (300ms to 900ms)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // Start Staggered Sequence
    _poweredByController.forward();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _logoController.forward();
      }
    });
  }

  @override
  void dispose() {
    _poweredByController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. POWERED BY (Fades & Slides down first)
        SlideTransition(
          position: _poweredBySlide,
          child: FadeTransition(
            opacity: _poweredByOpacity,
            child: Text(
              'POWERED BY',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 4.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // 2. BLUECORE LOGO BADGE & TITLE (Scales & Fades in second)
        FadeTransition(
          opacity: _logoOpacity,
          child: ScaleTransition(
            scale: _logoScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xFF1E3A8A),
                        Color(0xFF0B1026),
                      ],
                      radius: 0.85,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withOpacity(0.45),
                        blurRadius: 36,
                        spreadRadius: 3,
                      ),
                      BoxShadow(
                        color: const Color(0xFFFFD700).withOpacity(0.25),
                        blurRadius: 24,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: _LionLogoPainter(),
                  ),
                ),
                const SizedBox(height: 20),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFF3B82F6),
                      Color(0xFF60A5FA),
                      Color(0xFFFFD700),
                      Color(0xFFF59E0B),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: const Text(
                    'BLUECORE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'TECHNOLOGIES',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4.0,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Text(
                    'INNOVATION · CREATIVITY · TECHNOLOGY',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LionLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Outer Glowing Ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..shader = const LinearGradient(
        colors: [Color(0xFF2563EB), Color(0xFFFFD700), Color(0xFF1D4ED8)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawCircle(center, w * 0.44, ringPaint);

    // Lion Mane Flares (Blue & Gold Metallic Strands)
    final blueManePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    final goldManePaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    // Draw stylized lion mane spikes
    for (int i = 0; i < 7; i++) {
      final angle = -math.pi / 2 + (i - 3) * 0.35;
      final path = Path();
      final p1 = Offset(
        center.dx + math.cos(angle) * (w * 0.15),
        center.dy + math.sin(angle) * (h * 0.15),
      );
      final p2 = Offset(
        center.dx + math.cos(angle - 0.25) * (w * 0.4),
        center.dy + math.sin(angle - 0.25) * (h * 0.4),
      );
      final p3 = Offset(
        center.dx + math.cos(angle + 0.1) * (w * 0.32),
        center.dy + math.sin(angle + 0.1) * (h * 0.32),
      );

      path.moveTo(p1.dx, p1.dy);
      path.quadraticBezierTo(p2.dx, p2.dy, p3.dx, p3.dy);
      path.close();

      canvas.drawPath(path, i % 2 == 0 ? blueManePaint : goldManePaint);
    }

    // Lion Profile Face
    final facePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFF59E0B), Color(0xFF2563EB)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final facePath = Path();
    facePath.moveTo(w * 0.45, h * 0.30);
    facePath.quadraticBezierTo(w * 0.65, h * 0.35, w * 0.72, h * 0.48); // Forehead to Nose
    facePath.lineTo(w * 0.62, h * 0.55); // Snout
    facePath.quadraticBezierTo(w * 0.58, h * 0.62, w * 0.48, h * 0.68); // Chin
    facePath.quadraticBezierTo(w * 0.38, h * 0.52, w * 0.45, h * 0.30); // Jaw to Crown
    facePath.close();

    canvas.drawPath(facePath, facePaint);

    // Lion Crown Ear
    final earPaint = Paint()
      ..color = const Color(0xFF1D4ED8)
      ..style = PaintingStyle.fill;

    final earPath = Path();
    earPath.moveTo(w * 0.48, h * 0.32);
    earPath.lineTo(w * 0.54, h * 0.24);
    earPath.lineTo(w * 0.56, h * 0.35);
    earPath.close();

    canvas.drawPath(earPath, earPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
