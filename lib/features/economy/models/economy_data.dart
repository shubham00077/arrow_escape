import 'package:flutter/material.dart';

class DailyMission {
  final String id;
  final String title;
  final String description;
  final int targetCount;
  int currentCount;
  final int rewardCoins;
  bool isClaimed;

  DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    this.currentCount = 0,
    required this.rewardCoins,
    this.isClaimed = false,
  });

  bool get isCompleted => currentCount >= targetCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'currentCount': currentCount,
        'isClaimed': isClaimed,
      };

  factory DailyMission.fromJson(DailyMission template, Map<String, dynamic>? json) {
    if (json == null) return template;
    return DailyMission(
      id: template.id,
      title: template.title,
      description: template.description,
      targetCount: template.targetCount,
      currentCount: json['currentCount'] as int? ?? 0,
      rewardCoins: template.rewardCoins,
      isClaimed: json['isClaimed'] == true,
    );
  }
}

class AchievementTrophy {
  final String id;
  final String title;
  final String description;
  final int targetCount;
  int currentCount;
  final int rewardCoins;
  bool isClaimed;
  final IconData icon;

  AchievementTrophy({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    this.currentCount = 0,
    required this.rewardCoins,
    this.isClaimed = false,
    required this.icon,
  });

  bool get isUnlocked => currentCount >= targetCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'currentCount': currentCount,
        'isClaimed': isClaimed,
      };

  factory AchievementTrophy.fromJson(AchievementTrophy template, Map<String, dynamic>? json) {
    if (json == null) return template;
    return AchievementTrophy(
      id: template.id,
      title: template.title,
      description: template.description,
      targetCount: template.targetCount,
      currentCount: json['currentCount'] as int? ?? 0,
      rewardCoins: template.rewardCoins,
      isClaimed: json['isClaimed'] == true,
      icon: template.icon,
    );
  }
}

class DailyRewardItem {
  final int dayNumber;
  final int rewardCoins;
  final int rewardHints;
  final int rewardStars;
  final String label;

  const DailyRewardItem({
    required this.dayNumber,
    required this.rewardCoins,
    this.rewardHints = 0,
    this.rewardStars = 0,
    required this.label,
  });

  static const List<DailyRewardItem> cycle7Days = [
    DailyRewardItem(dayNumber: 1, rewardCoins: 50, label: '50 Coins'),
    DailyRewardItem(dayNumber: 2, rewardCoins: 80, rewardHints: 1, label: '80 Coins + 1 Hint'),
    DailyRewardItem(dayNumber: 3, rewardCoins: 120, label: '120 Coins'),
    DailyRewardItem(dayNumber: 4, rewardCoins: 160, rewardHints: 2, label: '160 Coins + 2 Hints'),
    DailyRewardItem(dayNumber: 5, rewardCoins: 200, label: '200 Coins'),
    DailyRewardItem(dayNumber: 6, rewardCoins: 300, rewardHints: 3, label: '300 Coins + 3 Hints'),
    DailyRewardItem(dayNumber: 7, rewardCoins: 500, rewardStars: 5, label: '500 Coins + 5 Stars!'),
  ];
}
