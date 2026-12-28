import 'package:flutter/material.dart';

enum GameModeType {
  classic,
  timeAttack,
  limitedMoves,
  zen,
  expert,
  daily,
  endless,
}

class GameModeConfig {
  final GameModeType type;
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final int initialHearts;
  final bool hasTimer;
  final bool isCountdownTimer;
  final int timeLimitSeconds;
  final bool hasMoveLimit;
  final int extraMoveAllowance;
  final bool allowHints;
  final bool allowUndos;

  const GameModeConfig({
    required this.type,
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.initialHearts = 3,
    this.hasTimer = true,
    this.isCountdownTimer = false,
    this.timeLimitSeconds = 0,
    this.hasMoveLimit = false,
    this.extraMoveAllowance = 0,
    this.allowHints = true,
    this.allowUndos = true,
  });

  static const Map<GameModeType, GameModeConfig> modes = {
    GameModeType.classic: GameModeConfig(
      type: GameModeType.classic,
      id: 'classic',
      name: 'Classic',
      description: 'Standard puzzle mode with 3 hearts & progressive levels.',
      icon: Icons.play_arrow_rounded,
      initialHearts: 3,
    ),
    GameModeType.timeAttack: GameModeConfig(
      type: GameModeType.timeAttack,
      id: 'timeAttack',
      name: 'Time Attack',
      description: 'Beat the 60-second countdown clock per level!',
      icon: Icons.timer_rounded,
      initialHearts: 3,
      hasTimer: true,
      isCountdownTimer: true,
      timeLimitSeconds: 60,
    ),
    GameModeType.limitedMoves: GameModeConfig(
      type: GameModeType.limitedMoves,
      id: 'limitedMoves',
      name: 'Limited Moves',
      description: 'Clear all arrows within a strict move budget!',
      icon: Icons.touch_app_rounded,
      initialHearts: 3,
      hasMoveLimit: true,
      extraMoveAllowance: 3,
    ),
    GameModeType.zen: GameModeConfig(
      type: GameModeType.zen,
      id: 'zen',
      name: 'Zen Mode',
      description: 'Relaxing gameplay with infinite hearts and no timers.',
      icon: Icons.spa_rounded,
      initialHearts: 999,
      hasTimer: false,
    ),
    GameModeType.expert: GameModeConfig(
      type: GameModeType.expert,
      id: 'expert',
      name: 'Expert Mode',
      description: 'High-stakes puzzles with 1 single heart. Zero room for mistakes!',
      icon: Icons.flash_on_rounded,
      initialHearts: 1,
    ),
    GameModeType.daily: GameModeConfig(
      type: GameModeType.daily,
      id: 'daily',
      name: 'Daily Challenge',
      description: 'Unique daily puzzle with bonus rewards & streak tracking.',
      icon: Icons.calendar_month_rounded,
      initialHearts: 3,
    ),
    GameModeType.endless: GameModeConfig(
      type: GameModeType.endless,
      id: 'endless',
      name: 'Endless Mode',
      description: 'Non-stop auto-advancing levels. See how far you can go!',
      icon: Icons.all_inclusive_rounded,
      initialHearts: 3,
    ),
  };

  static GameModeConfig getByModeId(String modeId) {
    return modes.values.firstWhere(
      (m) => m.id == modeId,
      orElse: () => modes[GameModeType.classic]!,
    );
  }
}
