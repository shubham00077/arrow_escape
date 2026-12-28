import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class GameSaveData {
  int level;
  int stars;
  int best;
  int coins;
  int xp;
  bool sound;
  bool music;
  bool haptic;
  String theme;
  bool grid;
  bool isRemoveAdsPurchased;
  List<String> unlockedThemeIds;
  int lastRewardClaimDay;
  int currentClaimCycleDay;
  Map<String, dynamic> tips;
  Map<String, dynamic> daily;
  Map<String, dynamic> missionsData;
  Map<String, dynamic> achievementsData;

  GameSaveData({
    this.level = 1,
    this.stars = 0,
    this.best = 0,
    this.coins = 100,
    this.xp = 0,
    this.sound = true,
    this.music = true,
    this.haptic = true,
    this.theme = 'neon',
    this.grid = false,
    this.isRemoveAdsPurchased = false,
    List<String>? unlockedThemeIds,
    this.lastRewardClaimDay = 0,
    this.currentClaimCycleDay = 1,
    Map<String, dynamic>? tips,
    Map<String, dynamic>? daily,
    Map<String, dynamic>? missionsData,
    Map<String, dynamic>? achievementsData,
  })  : unlockedThemeIds = unlockedThemeIds ?? ['neon', 'mono', 'paper'],
        tips = tips ?? {},
        daily = daily ?? {'day': 0, 'streak': 0, 'top': 0},
        missionsData = missionsData ?? {},
        achievementsData = achievementsData ?? {};

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    return GameSaveData(
      level: json['level'] as int? ?? 1,
      stars: json['stars'] as int? ?? 0,
      best: json['best'] as int? ?? 0,
      coins: json['coins'] as int? ?? 100,
      xp: json['xp'] as int? ?? 0,
      sound: json['sound'] == null ? true : (json['sound'] == 1 || json['sound'] == true),
      music: json['music'] == null ? true : (json['music'] == 1 || json['music'] == true),
      haptic: json['haptic'] == null ? true : (json['haptic'] == 1 || json['haptic'] == true),
      theme: (json['theme'] as String?) ?? 'neon',
      grid: json['grid'] == 1 || json['grid'] == true,
      isRemoveAdsPurchased: json['isRemoveAdsPurchased'] == true,
      unlockedThemeIds: json['unlockedThemeIds'] != null
          ? List<String>.from(json['unlockedThemeIds'] as List)
          : ['neon', 'mono', 'paper'],
      lastRewardClaimDay: json['lastRewardClaimDay'] as int? ?? 0,
      currentClaimCycleDay: json['currentClaimCycleDay'] as int? ?? 1,
      tips: (json['tips'] as Map<String, dynamic>?) ?? {},
      daily: (json['daily'] as Map<String, dynamic>?) ?? {'day': 0, 'streak': 0, 'top': 0},
      missionsData: (json['missionsData'] as Map<String, dynamic>?) ?? {},
      achievementsData: (json['achievementsData'] as Map<String, dynamic>?) ?? {},
    );
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'stars': stars,
        'best': best,
        'coins': coins,
        'xp': xp,
        'sound': sound,
        'music': music,
        'haptic': haptic,
        'theme': theme,
        'grid': grid,
        'isRemoveAdsPurchased': isRemoveAdsPurchased,
        'unlockedThemeIds': unlockedThemeIds,
        'lastRewardClaimDay': lastRewardClaimDay,
        'currentClaimCycleDay': currentClaimCycleDay,
        'tips': tips,
        'daily': daily,
        'missionsData': missionsData,
        'achievementsData': achievementsData,
      };
}

class GameStorage {
  static final GameStorage _instance = GameStorage._internal();
  factory GameStorage() => _instance;
  GameStorage._internal();

  GameSaveData data = GameSaveData();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      final file = await _getSaveFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.isNotEmpty) {
          final decoded = json.decode(raw) as Map<String, dynamic>;
          data = GameSaveData.fromJson(decoded);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('GameStorage init error: $e');
      }
    } finally {
      _initialized = true;
    }
  }

  Future<File> _getSaveFile() async {
    final sysTemp = Directory.systemTemp;
    final saveDir = Directory('${sysTemp.path}/arrow_puzzle');
    if (!await saveDir.exists()) {
      await saveDir.create(recursive: true);
    }
    return File('${saveDir.path}/arrow_puzzle_save.json');
  }

  Future<void> save() async {
    try {
      final file = await _getSaveFile();
      await file.writeAsString(json.encode(data.toJson()));
    } catch (e) {
      if (kDebugMode) {
        print('GameStorage save error: $e');
      }
    }
  }
}
