import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/bluecore_logo.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onSplashFinished;

  const SplashScreen({super.key, required this.onSplashFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  int _stage = 0; // 0: Powered By BlueCore Technologies, 1: Uploaded Splash Screen
  late AnimationController _fadeController;
  Timer? _stageTimer;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..forward();

    // Screen 1 -> Screen 2
    _stageTimer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      _fadeController.reverse().then((_) {
        if (!mounted) return;
        setState(() => _stage = 1);
        _fadeController.forward();

        // Screen 2 -> Home Screen
        _stageTimer = Timer(const Duration(milliseconds: 1800), () {
          if (mounted) widget.onSplashFinished();
        });
      });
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
    return Scaffold(
      backgroundColor: AppColors.deepNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF060E38), AppColors.deepNavy, Color(0xFF0B195C)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          FadeTransition(
            opacity: _fadeController,
            child: _stage == 0
                ? const SafeArea(child: Center(child: BluecoreLogoWidget()))
                : Image.asset(
                    'images/splash_screen.jpg',
                    key: const ValueKey('splash_artwork'),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return const SafeArea(child: Center(child: BluecoreLogoWidget()));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
