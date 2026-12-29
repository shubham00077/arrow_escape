import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';

class LevelCompleteScreen extends StatefulWidget {
  final int level;
  final int starsEarned;
  final int movesUsed;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  const LevelCompleteScreen({
    super.key,
    required this.level,
    required this.starsEarned,
    required this.movesUsed,
    required this.onNextLevel,
    required this.onReplay,
    required this.onHome,
  });

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _checkScale;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _checkScale = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = GameStorage().data;
    final palette = AppPalette.of(data.darkMode);
    final s = AppStrings(data.language);

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      body: Stack(
        children: [
          // Subtle confetti accents
          const _ConfettiOverlay(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Large Green Circular Success Icon with Checkmark Animation
                      ScaleTransition(
                        scale: _checkScale,
                        child: Container(
                          width: 108,
                          height: 108,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.success,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.success.withValues(alpha: 0.35),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 62,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        s.levelComplete,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      // Three Golden Stars
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final earned = index < widget.starsEarned;
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.5, end: 1.0),
                            duration: Duration(milliseconds: 450 + index * 150),
                            curve: Curves.elasticOut,
                            builder: (context, scale, child) {
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                Icons.star_rounded,
                                size: 48,
                                color: earned
                                    ? AppColors.yellowArrow
                                    : palette.textSecondary.withValues(alpha: 0.25),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                      // Moves Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                        decoration: BoxDecoration(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: palette.border),
                        ),
                        child: Text(
                          s.yourMoves(widget.movesUsed),
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      // Purple Next Level Button
                      Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryPurple, AppColors.secondaryPurple],
                          ),
                          borderRadius: BorderRadius.circular(27),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryPurple.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(27),
                            onTap: () {
                              SoundService().playClick();
                              widget.onNextLevel();
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  s.nextLevel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Home Button
                      Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: palette.border),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(25),
                            onTap: () {
                              SoundService().playClick();
                              widget.onHome();
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.home_rounded, color: palette.textPrimary, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  s.home,
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          SoundService().playClick();
                          widget.onReplay();
                        },
                        icon: Icon(Icons.replay_rounded, size: 18, color: palette.textSecondary),
                        label: Text(
                          s.replay,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiOverlay extends StatelessWidget {
  const _ConfettiOverlay();

  @override
  Widget build(BuildContext context) {
    final pieces = [
      (top: 52.0, left: 36.0, color: AppColors.yellowArrow, rot: 0.4),
      (top: 76.0, left: 290.0, color: AppColors.blueArrow, rot: -0.5),
      (top: 130.0, left: 60.0, color: AppColors.pinkArrow, rot: 0.9),
      (top: 150.0, left: 315.0, color: AppColors.greenArrow, rot: -0.2),
      (top: 215.0, left: 28.0, color: AppColors.secondaryPurple, rot: 0.7),
      (top: 225.0, left: 300.0, color: AppColors.yellowArrow, rot: -0.8),
    ];

    return IgnorePointer(
      child: Stack(
        children: pieces.map((p) {
          return Positioned(
            top: p.top,
            left: p.left,
            child: Transform.rotate(
              angle: p.rot * math.pi,
              child: Container(
                width: 10,
                height: 16,
                decoration: BoxDecoration(
                  color: p.color.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
