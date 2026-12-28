import 'package:flutter/material.dart';
import '../../../services/game_storage.dart';
import '../../gameplay/logic/game_controller.dart';
import '../models/economy_data.dart';

class EconomyService {
  static final EconomyService _instance = EconomyService._internal();
  factory EconomyService() => _instance;
  EconomyService._internal();

  final storage = GameStorage();

  static final List<DailyMission> defaultMissionTemplates = [
    DailyMission(
      id: 'solve_3',
      title: 'Puzzle Explorer',
      description: 'Solve 3 puzzle levels',
      targetCount: 3,
      rewardCoins: 100,
    ),
    DailyMission(
      id: 'win_no_hint',
      title: 'Sharp Mind',
      description: 'Clear a level without using hints',
      targetCount: 1,
      rewardCoins: 150,
    ),
    DailyMission(
      id: 'play_daily',
      title: 'Daily Challenger',
      description: 'Play today\'s Daily Challenge',
      targetCount: 1,
      rewardCoins: 200,
    ),
  ];

  static final List<AchievementTrophy> defaultAchievementTemplates = [
    AchievementTrophy(
      id: 'first_win',
      title: 'First Escape',
      description: 'Solve your first arrow puzzle level',
      targetCount: 1,
      rewardCoins: 100,
      icon: Icons.near_me_rounded,
    ),
    AchievementTrophy(
      id: 'win_10',
      title: 'Decathlon Solver',
      description: 'Solve 10 puzzle levels',
      targetCount: 10,
      rewardCoins: 300,
      icon: Icons.military_tech_rounded,
    ),
    AchievementTrophy(
      id: 'win_100',
      title: 'Centurion Master',
      description: 'Solve 100 puzzle levels',
      targetCount: 100,
      rewardCoins: 1000,
      icon: Icons.emoji_events_rounded,
    ),
    AchievementTrophy(
      id: 'no_hint_5',
      title: 'Hintless Genius',
      description: 'Solve 5 levels without taking any hints',
      targetCount: 5,
      rewardCoins: 500,
      icon: Icons.lightbulb_outline_rounded,
    ),
    AchievementTrophy(
      id: 'streak_3',
      title: 'Daily Champion',
      description: 'Maintain a 3-day Daily Challenge streak',
      targetCount: 3,
      rewardCoins: 600,
      icon: Icons.local_fire_department_rounded,
    ),
  ];

  void addCoins(int amount) {
    storage.data.coins += amount;
    storage.save();
  }

  bool deductCoins(int amount) {
    if (storage.data.coins >= amount) {
      storage.data.coins -= amount;
      storage.save();
      return true;
    }
    return false;
  }

  void addXp(int amount) {
    storage.data.xp += amount;
    storage.save();
  }

  int get playerXpLevel => (storage.data.xp ~/ 200) + 1;

  String get playerXpTitle {
    final level = playerXpLevel;
    if (level < 5) return 'Apprentice';
    if (level < 15) return 'Tactician';
    if (level < 30) return 'Strategist';
    if (level < 50) return 'Grandmaster';
    return 'Legend';
  }

  List<DailyMission> getMissions() {
    final Map<String, dynamic> saved = storage.data.missionsData;
    return defaultMissionTemplates.map((tmpl) {
      final json = saved[tmpl.id] as Map<String, dynamic>?;
      return DailyMission.fromJson(tmpl, json);
    }).toList();
  }

  void updateMissionProgress(String missionId, int delta) {
    final missions = getMissions();
    final target = missions.firstWhere((m) => m.id == missionId, orElse: () => missions[0]);
    target.currentCount += delta;
    _saveMissions(missions);
  }

  void claimMissionReward(String missionId) {
    final missions = getMissions();
    final target = missions.firstWhere((m) => m.id == missionId, orElse: () => missions[0]);
    if (target.isCompleted && !target.isClaimed) {
      target.isClaimed = true;
      addCoins(target.rewardCoins);
      _saveMissions(missions);
    }
  }

  void _saveMissions(List<DailyMission> missions) {
    final Map<String, dynamic> data = {};
    for (final m in missions) {
      data[m.id] = m.toJson();
    }
    storage.data.missionsData = data;
    storage.save();
  }

  List<AchievementTrophy> getAchievements() {
    final Map<String, dynamic> saved = storage.data.achievementsData;
    return defaultAchievementTemplates.map((tmpl) {
      final json = saved[tmpl.id] as Map<String, dynamic>?;
      return AchievementTrophy.fromJson(tmpl, json);
    }).toList();
  }

  void updateAchievementProgress(String trophyId, int delta) {
    final achievements = getAchievements();
    final target = achievements.firstWhere((a) => a.id == trophyId, orElse: () => achievements[0]);
    target.currentCount += delta;
    _saveAchievements(achievements);
  }

  void claimAchievementReward(String trophyId) {
    final achievements = getAchievements();
    final target = achievements.firstWhere((a) => a.id == trophyId, orElse: () => achievements[0]);
    if (target.isUnlocked && !target.isClaimed) {
      target.isClaimed = true;
      addCoins(target.rewardCoins);
      _saveAchievements(achievements);
    }
  }

  void _saveAchievements(List<AchievementTrophy> achievements) {
    final Map<String, dynamic> data = {};
    for (final a in achievements) {
      data[a.id] = a.toJson();
    }
    storage.data.achievementsData = data;
    storage.save();
  }

  bool get isDailyRewardClaimable {
    final today = GameController.getTodayKey();
    return storage.data.lastRewardClaimDay != today;
  }

  DailyRewardItem get currentDailyRewardItem {
    final dayNum = storage.data.currentClaimCycleDay.clamp(1, 7);
    return DailyRewardItem.cycle7Days[dayNum - 1];
  }

  bool claimDailyReward() {
    if (!isDailyRewardClaimable) return false;
    final today = GameController.getTodayKey();
    final item = currentDailyRewardItem;

    addCoins(item.rewardCoins);
    if (item.rewardStars > 0) {
      storage.data.stars += item.rewardStars;
    }

    storage.data.lastRewardClaimDay = today;
    storage.data.currentClaimCycleDay = (storage.data.currentClaimCycleDay % 7) + 1;
    storage.save();
    return true;
  }

  void recordLevelVictory({
    required int level,
    required int heartsLeft,
    required bool usedHints,
  }) {
    final coins = heartsLeft * 20;
    final xp = heartsLeft * 50;

    addCoins(coins);
    addXp(xp);

    updateMissionProgress('solve_3', 1);
    if (!usedHints) {
      updateMissionProgress('win_no_hint', 1);
      updateAchievementProgress('no_hint_5', 1);
    }

    updateAchievementProgress('first_win', 1);
    updateAchievementProgress('win_10', 1);
    updateAchievementProgress('win_100', 1);

    final streak = storage.data.daily['streak'] as int? ?? 0;
    if (streak >= 3) {
      updateAchievementProgress('streak_3', 3);
    }
  }
}
