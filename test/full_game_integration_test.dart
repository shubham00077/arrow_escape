import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/features/economy/services/economy_service.dart';
import 'package:arrow_puzzle_app/features/gameplay/logic/game_controller.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/board_config.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/game_mode.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/level_generator.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/puzzle_solver.dart';
import 'package:arrow_puzzle_app/services/ads_service.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';
import 'package:arrow_puzzle_app/services/purchase_service.dart';

void main() {
  setUp(() async {
    await GameStorage().init();
  });

  group('Full Game End-to-End Integration Suite', () {
    test('1. System Storage & Engine Initialization', () async {
      expect(GameStorage().data.level, greaterThanOrEqualTo(1));
      expect(GameStorage().data.coins, greaterThanOrEqualTo(0));
      expect(GameStorage().data.theme, isNotEmpty);
    });

    test('2. Procedural Board Generation & Solver Solvability', () {
      for (int level = 1; level <= 50; level++) {
        final seed = level * 7919 + 12345;
        final board = LevelGenerator.generate(level: level, seed: seed);

        expect(board.arrows.isNotEmpty, isTrue, reason: 'Level $level arrows empty');
        expect(board.solveResult.isSolvable, isTrue, reason: 'Level $level not clearable');

        final solver = PuzzleSolver(width: board.width, height: board.height, mask: board.mask);
        final res = solver.solve(board.arrows, board.own);
        expect(res.isSolvable, isTrue);
      }
    });

    test('3. Game Modes Configurations & Rules', () {
      final controller = GameController();

      // Classic
      controller.generateBoard(1, 12345, modeId: 'classic');
      expect(controller.hearts, equals(3));

      // Time Attack
      controller.generateBoard(1, 12345, modeId: 'timeAttack');
      expect(controller.modeConfig.isCountdownTimer, isTrue);
      expect(controller.countdownTimeSeconds, equals(60));

      // Limited Moves
      controller.generateBoard(1, 12345, modeId: 'limitedMoves');
      expect(controller.modeConfig.hasMoveLimit, isTrue);
      expect(controller.maxAllowedMoves, greaterThan(controller.arrows.length));

      // Zen Mode
      controller.generateBoard(1, 12345, modeId: 'zen');
      expect(controller.hearts, equals(999));
      expect(controller.modeConfig.hasTimer, isFalse);

      // Expert Mode
      controller.generateBoard(1, 12345, modeId: 'expert');
      expect(controller.hearts, equals(1));
    });

    test('4. Economy Wallet, XP Progression & Rewards', () {
      final economy = EconomyService();
      final initialCoins = GameStorage().data.coins;

      economy.addCoins(250);
      expect(GameStorage().data.coins, equals(initialCoins + 250));

      economy.addXp(500);
      expect(economy.playerXpLevel, greaterThanOrEqualTo(3));
      expect(economy.playerXpTitle, isNotEmpty);

      // Record victory rewards
      economy.recordLevelVictory(level: 1, heartsLeft: 3, usedHints: false);
      expect(GameStorage().data.coins, greaterThan(initialCoins + 250));
    });

    test('5. AdMob Rules & Remove Ads Entitlement', () async {
      final ads = AdsService();
      final purchase = PurchaseService();

      // First 5 levels ad-free
      expect(ads.canShowInterstitial(3), isFalse);

      // Level 6 eligible
      expect(ads.canShowInterstitial(6), isTrue);

      // Purchase Remove Ads
      await purchase.purchaseRemoveAds();
      expect(purchase.isRemoveAdsActive, isTrue);

      // Interstitial disabled after purchase
      expect(ads.canShowInterstitial(6), isFalse);
    });
  });
}
