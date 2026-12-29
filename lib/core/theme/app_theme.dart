import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryPurple = Color(0xFF5125E8);
  static const Color secondaryPurple = Color(0xFF7444F5);
  static const Color deepNavy = Color(0xFF10194F);
  static const Color background = Color(0xFFF5F3FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF171C48);

  static const Color blueArrow = Color(0xFF2196F3);
  static const Color greenArrow = Color(0xFF22C55E);
  static const Color yellowArrow = Color(0xFFFFC928);
  static const Color pinkArrow = Color(0xFFC65BFA);

  static const Color success = Color(0xFF20B86A);
  static const Color error = Color(0xFFF04444);

  static const Color textPrimary = Color(0xFF101438);
  static const Color textSecondary = Color(0xFF68708A);

  static const List<Color> arrowColors = [
    blueArrow,
    greenArrow,
    yellowArrow,
    pinkArrow,
  ];
}

class AppPalette {
  final bool isDark;
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceAlt;
  final Color boardBg;
  final Color boardCell;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color lockedBg;

  const AppPalette({
    required this.isDark,
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceAlt,
    required this.boardBg,
    required this.boardCell,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.lockedBg,
  });

  static const AppPalette light = AppPalette(
    isDark: false,
    scaffoldBg: AppColors.background,
    surface: AppColors.surface,
    surfaceAlt: Color(0xFFEDE8FF),
    boardBg: AppColors.deepNavy,
    boardCell: Color(0xFF1C2666),
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    border: Color(0xFFE3DCFA),
    lockedBg: Color(0xFFE9E6F7),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    scaffoldBg: Color(0xFF0C123B),
    surface: AppColors.darkSurface,
    surfaceAlt: Color(0xFF212863),
    boardBg: Color(0xFF0A0F33),
    boardCell: Color(0xFF1C245B),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA5AED0),
    border: Color(0xFF2D3678),
    lockedBg: Color(0xFF141A46),
  );

  static AppPalette of(bool isDark) => isDark ? dark : light;
}

class AppTheme {
  static ThemeData getThemeData(bool isDark) {
    final p = AppPalette.of(isDark);
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.scaffoldBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryPurple,
        primary: AppColors.primaryPurple,
        secondary: AppColors.secondaryPurple,
        surface: p.surface,
        error: AppColors.error,
        brightness: isDark ? Brightness.dark : Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepNavy,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
