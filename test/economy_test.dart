import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/features/economy/services/economy_service.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';

void main() {
  setUp(() async {
    await GameStorage().init();
  });

  group('Economy & Rewards System Tests', () {
    test('Coins and XP transactions update storage correctly', () {
      final economy = EconomyService();
      final initialCoins = GameStorage().data.coins;
      final initialXp = GameStorage().data.xp;

      economy.addCoins(150);
      expect(GameStorage().data.coins, equals(initialCoins + 150));

      expect(economy.deductCoins(50), isTrue);
      expect(GameStorage().data.coins, equals(initialCoins + 100));

      economy.addXp(250);
      expect(GameStorage().data.xp, equals(initialXp + 250));
      expect(economy.playerXpLevel, greaterThanOrEqualTo(2));
    });

    test('Daily missions load and track progress', () {
      final economy = EconomyService();
      final missions = economy.getMissions();
      expect(missions.length, equals(3));

      economy.updateMissionProgress('solve_3', 1);
      final updated = economy.getMissions();
      final solveMission = updated.firstWhere((m) => m.id == 'solve_3');
      expect(solveMission.currentCount, greaterThanOrEqualTo(1));
    });

    test('Achievements load and track progress', () {
      final economy = EconomyService();
      final trophies = economy.getAchievements();
      expect(trophies.length, equals(5));

      economy.updateAchievementProgress('first_win', 1);
      final updated = economy.getAchievements();
      final firstWinTrophy = updated.firstWhere((a) => a.id == 'first_win');
      expect(firstWinTrophy.isUnlocked, isTrue);
    });
  });
}
