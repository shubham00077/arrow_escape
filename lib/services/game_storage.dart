import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class ActiveGameSession {
  final int level;
  final int movesUsed;
  final int elapsedSeconds;
  final List<int> clearedArrowIds;

  const ActiveGameSession({
    required this.level,
    required this.movesUsed,
    required this.elapsedSeconds,
    required this.clearedArrowIds,
  });

  factory ActiveGameSession.fromJson(Map<String, dynamic> json) {
    return ActiveGameSession(
      level: json['level'] as int? ?? 1,
      movesUsed: json['movesUsed'] as int? ?? 0,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      clearedArrowIds: (json['clearedArrowIds'] as List<dynamic>? ?? [])
          .whereType<int>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'movesUsed': movesUsed,
        'elapsedSeconds': elapsedSeconds,
        'clearedArrowIds': clearedArrowIds,
      };
}

class GameSaveData {
  int unlockedLevel;
  Map<int, int> levelStars;
  Map<int, int> bestMovesByLevel;
  int hints;
  int totalMoves;
  int totalPlayTimeSeconds;
  bool sound;
  bool music;
  bool haptic;
  bool darkMode;
  String language; // 'en' or 'hi'
  bool notificationsEnabled;
  ActiveGameSession? activeSession;

  GameSaveData({
    this.unlockedLevel = 1,
    Map<int, int>? levelStars,
    Map<int, int>? bestMovesByLevel,
    this.hints = AppConstants.initialHints,
    this.totalMoves = 0,
    this.totalPlayTimeSeconds = 0,
    this.sound = true,
    this.music = true,
    this.haptic = true,
    this.darkMode = false,
    this.language = 'en',
    this.notificationsEnabled = true,
    this.activeSession,
  })  : levelStars = levelStars ?? {},
        bestMovesByLevel = bestMovesByLevel ?? {};

  int get totalStars => levelStars.values.fold(0, (sum, s) => sum + s);
  int get completedLevelsCount => levelStars.length;

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    final rawStars = (json['levelStars'] as Map<String, dynamic>?) ?? {};
    final parsedStars = <int, int>{};
    rawStars.forEach((k, v) {
      final lvl = int.tryParse(k);
      if (lvl != null && v is int) parsedStars[lvl] = v;
    });

    final rawMoves = (json['bestMovesByLevel'] as Map<String, dynamic>?) ?? {};
    final parsedMoves = <int, int>{};
    rawMoves.forEach((k, v) {
      final lvl = int.tryParse(k);
      if (lvl != null && v is int) parsedMoves[lvl] = v;
    });

    final rawSession = json['activeSession'] as Map<String, dynamic>?;

    return GameSaveData(
      unlockedLevel: json['unlockedLevel'] as int? ?? 1,
      levelStars: parsedStars,
      bestMovesByLevel: parsedMoves,
      hints: json['hints'] as int? ?? AppConstants.initialHints,
      totalMoves: json['totalMoves'] as int? ?? 0,
      totalPlayTimeSeconds: json['totalPlayTimeSeconds'] as int? ?? 0,
      sound: json['sound'] as bool? ?? true,
      music: json['music'] as bool? ?? true,
      haptic: json['haptic'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
      language: json['language'] as String? ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      activeSession: rawSession != null ? ActiveGameSession.fromJson(rawSession) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'unlockedLevel': unlockedLevel,
        'levelStars': levelStars.map((k, v) => MapEntry(k.toString(), v)),
        'bestMovesByLevel': bestMovesByLevel.map((k, v) => MapEntry(k.toString(), v)),
        'hints': hints,
        'totalMoves': totalMoves,
        'totalPlayTimeSeconds': totalPlayTimeSeconds,
        'sound': sound,
        'music': music,
        'haptic': haptic,
        'darkMode': darkMode,
        'language': language,
        'notificationsEnabled': notificationsEnabled,
        if (activeSession != null) 'activeSession': activeSession!.toJson(),
      };
}

class GameStorage {
  static final GameStorage _instance = GameStorage._internal();
  factory GameStorage() => _instance;
  GameStorage._internal();

  static const String _storageKey = 'arrow_puzzle_save_v1';

  GameSaveData data = GameSaveData();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = json.decode(raw) as Map<String, dynamic>;
        data = GameSaveData.fromJson(decoded);
      }
    } catch (e) {
      if (kDebugMode) {
        print('GameStorage init error: $e');
      }
    } finally {
      _initialized = true;
    }
  }

  Future<void> resetForTest() async {
    data = GameSaveData();
    _initialized = true;
    await save();
  }

  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, json.encode(data.toJson()));
    } catch (e) {
      if (kDebugMode) {
        print('GameStorage save error: $e');
      }
    }
  }
}
