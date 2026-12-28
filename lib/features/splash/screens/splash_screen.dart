import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../widgets/arrow_app_icon.dart';
import '../widgets/bluecore_logo.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onSplashFinished;

  const SplashScreen({super.key, required this.onSplashFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  int _currentScreenStage = 0; // 0 = Powered By Bluecore, 1 = Game Splash Screen
  late AnimationController _fadeController;
  Timer? _stageTimer;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    // Stage 0: Powered By Screen (1.8 seconds)
    _stageTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        _fadeController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _currentScreenStage = 1;
            });
            _fadeController.forward();

            // Stage 1: Game Splash Screen (2.2 seconds) -> Finish to Home
            _stageTimer = Timer(const Duration(milliseconds: 2200), () {
              if (mounted) {
                widget.onSplashFinished();
              }
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _stageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.bg1, theme.bg2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeController,
              child: _currentScreenStage == 0
                  ? const BluecoreLogoWidget()
                  : _buildGameSplashScreen(theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameSplashScreen(GameTheme theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ArrowAppIconWidget(size: 130),
        const SizedBox(height: 28),
        Text(
          AppConstants.appName,
          style: TextStyle(
            color: theme.fg,
            fontSize: 38,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'TAP · ESCAPE · RELAX',
          style: TextStyle(
            color: theme.fg.withOpacity(0.65),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 4.0,
          ),
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: 170,
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  backgroundColor: theme.mut,
                  valueColor: AlwaysStoppedAnimation<Color>(theme.acc),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Loading Essential Assets...',
                style: TextStyle(
                  color: theme.dim,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
