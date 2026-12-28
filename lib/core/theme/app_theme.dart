import 'package:flutter/material.dart';
import '../../models/game_theme.dart';

class AppTheme {
  static ThemeData getThemeData(GameTheme theme) {
    return ThemeData(
      brightness: theme.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: theme.bg1,
      colorScheme: ColorScheme.fromSeed(
        seedColor: theme.acc,
        brightness: theme.isDark ? Brightness.dark : Brightness.light,
      ),
      useMaterial3: true,
    );
  }
}
