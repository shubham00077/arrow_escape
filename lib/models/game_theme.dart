import 'package:flutter/material.dart';

class GameTheme {
  final String id;
  final String name;
  final int needStars;
  final bool isDark;
  final bool isMono;
  final Color bg1;
  final Color bg2;
  final Color card;
  final Color line;
  final Color mut;
  final Color fg;
  final Color dot;
  final Color acc;
  final Color acc2;
  final Color onAcc;
  final Color shade;
  final Color dim;
  final List<Color> cols;

  const GameTheme({
    required this.id,
    required this.name,
    required this.needStars,
    required this.isDark,
    this.isMono = false,
    required this.bg1,
    required this.bg2,
    required this.card,
    required this.line,
    required this.mut,
    required this.fg,
    required this.dot,
    required this.acc,
    required this.acc2,
    required this.onAcc,
    required this.shade,
    required this.dim,
    required this.cols,
  });

  Color get badColor => isDark ? const Color(0xFFFF4D5E) : const Color(0xFFD6293A);

  static const List<GameTheme> themes = [
    GameTheme(
      id: 'neon',
      name: 'Neon Night',
      needStars: 0,
      isDark: true,
      bg1: Color(0xFF0B1026),
      bg2: Color(0xFF231552),
      card: Color(0xCC0E1534),
      line: Color(0xFF2B3668),
      mut: Color(0xFF1A2250),
      fg: Color(0xFFEEF2FF),
      dot: Color(0xFF2D386F),
      acc: Color(0xFF35E0FF),
      acc2: Color(0xFFFF4FA3),
      onAcc: Color(0xFF04101F),
      shade: Color(0xD9050A1C),
      dim: Color(0xFF6573A8),
      cols: [
        Color(0xFF35E0FF),
        Color(0xFFFF4FA3),
        Color(0xFFFFD447),
        Color(0xFF6DFF8A),
        Color(0xFFB78BFF),
        Color(0xFFFF8A47),
      ],
    ),
    GameTheme(
      id: 'mono',
      name: 'Classic',
      needStars: 0,
      isDark: true,
      isMono: true,
      bg1: Color(0xFF1C1C1C),
      bg2: Color(0xFF000000),
      card: Color(0xE6111111),
      line: Color(0xFF2C2C2C),
      mut: Color(0xFF1A1A1A),
      fg: Color(0xFFFFFFFF),
      dot: Color(0xFF383838),
      acc: Color(0xFFFFFFFF),
      acc2: Color(0xFFCCCCCC),
      onAcc: Color(0xFF000000),
      shade: Color(0xD9000000),
      dim: Color(0xFF777777),
      cols: [
        Color(0xFFFFFFFF),
        Color(0xFFBBBBBB),
      ],
    ),
    GameTheme(
      id: 'paper',
      name: 'Paper',
      needStars: 0,
      isDark: false,
      bg1: Color(0xFFFBF7EE),
      bg2: Color(0xFFE6EDF2),
      card: Color(0xD9FFFFFF),
      line: Color(0xFFD9D3C4),
      mut: Color(0xFFECE6D8),
      fg: Color(0xFF1C2430),
      dot: Color(0xFFCFC8B6),
      acc: Color(0xFF2F6FED),
      acc2: Color(0xFFE8453C),
      onAcc: Color(0xFFFFFFFF),
      shade: Color(0xE6F6F1E6),
      dim: Color(0xFFA9A393),
      cols: [
        Color(0xFFE8453C),
        Color(0xFF2F6FED),
        Color(0xFF1EA672),
        Color(0xFFF2A007),
        Color(0xFF8A4FD6),
        Color(0xFFE8603C),
      ],
    ),
    GameTheme(
      id: 'sunset',
      name: 'Sunset',
      needStars: 12,
      isDark: true,
      bg1: Color(0xFF2A0F2E),
      bg2: Color(0xFF7B2B45),
      card: Color(0xCC2A0F2E),
      line: Color(0xFF6B2F52),
      mut: Color(0xFF3D1A3C),
      fg: Color(0xFFFFF1F0),
      dot: Color(0xFF5A2848),
      acc: Color(0xFFFFB347),
      acc2: Color(0xFFFF4FA3),
      onAcc: Color(0xFF2A0F2E),
      shade: Color(0xD91C0820),
      dim: Color(0xFF9A6A86),
      cols: [
        Color(0xFFFFB347),
        Color(0xFFFF6B6B),
        Color(0xFFFF4FA3),
        Color(0xFFFFE08A),
        Color(0xFFFF8FAB),
        Color(0xFFF9F871),
      ],
    ),
    GameTheme(
      id: 'ocean',
      name: 'Ocean',
      needStars: 30,
      isDark: true,
      bg1: Color(0xFF031B2E),
      bg2: Color(0xFF0B4A5E),
      card: Color(0xCC042338),
      line: Color(0xFF14566B),
      mut: Color(0xFF08334A),
      fg: Color(0xFFE9FBFF),
      dot: Color(0xFF12495E),
      acc: Color(0xFF4DF0D0),
      acc2: Color(0xFF4AA8FF),
      onAcc: Color(0xFF031B2E),
      shade: Color(0xD9021522),
      dim: Color(0xFF5F8FA0),
      cols: [
        Color(0xFF4DF0D0),
        Color(0xFF4AA8FF),
        Color(0xFF9BE15D),
        Color(0xFFB3F1FF),
        Color(0xFF7A8CFF),
        Color(0xFF39D98A),
      ],
    ),
    GameTheme(
      id: 'aurora',
      name: 'Aurora',
      needStars: 60,
      isDark: true,
      bg1: Color(0xFF0A1F14),
      bg2: Color(0xFF2A1A4D),
      card: Color(0xCC0B2216),
      line: Color(0xFF2F5A3C),
      mut: Color(0xFF143323),
      fg: Color(0xFFF2FFE9),
      dot: Color(0xFF27503A),
      acc: Color(0xFFB6FF5C),
      acc2: Color(0xFFFF9F5C),
      onAcc: Color(0xFF0A1F14),
      shade: Color(0xD906140E),
      dim: Color(0xFF6F9A7A),
      cols: [
        Color(0xFFB6FF5C),
        Color(0xFF5CFFB0),
        Color(0xFFF6FF8A),
        Color(0xFFFF9F5C),
        Color(0xFF5CD2FF),
        Color(0xE58AFF),
      ],
    ),
  ];

  static GameTheme getById(String id) {
    return themes.firstWhere(
      (t) => t.id == id,
      orElse: () => themes[0],
    );
  }
}
