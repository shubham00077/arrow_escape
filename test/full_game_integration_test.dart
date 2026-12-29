import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arrow_puzzle_app/features/gameplay/logic/game_controller.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/level_generator.dart';
import 'package:arrow_puzzle_app/features/gameplay/solver/puzzle_solver.dart';
import 'package:arrow_puzzle_app/services/ads_service.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await GameStorage().resetForTest();
  });

  group('PRD Core Integration Suite', () {
    test('1. Offline Persistent Storage & Settings Persistence', () async {
      final storage = GameStorage();
      expect(storage.data.unlockedLevel, equals(1));
      expect(storage.data.hints, equals(3));
      expect(storage.data.darkMode, isFalse);
      expect(storage.data.language, equals('en'));

      storage.data.unlockedLevel = 4;
      storage.data.levelStars[1] = 3;
      storage.data.levelStars[2] = 2;
      storage.data.darkMode = true;
      storage.data.language = 'hi';
      storage.data.activeSession = const ActiveGameSession(
        level: 4,
        movesUsed: 5,
        elapsedSeconds: 42,
        clearedArrowIds: [0, 1, 2],
      );
      await storage.save();

      final freshData = GameSaveData.fromJson(storage.data.toJson());
      expect(freshData.unlockedLevel, equals(4));
      expect(freshData.totalStars, equals(5));
      expect(freshData.darkMode, isTrue);
      expect(freshData.language, equals('hi'));
      expect(freshData.activeSession?.level, equals(4));
      expect(freshData.activeSession?.movesUsed, equals(5));
      expect(freshData.activeSession?.clearedArrowIds, equals([0, 1, 2]));
    });

    test('2. Winding Shape Arrow Movement Rules, Hint & Star Calculation', () {
      final controller = GameController();
      controller.generateBoard(1, 1 * 7919 + 12345);

      expect(controller.arrows.isNotEmpty, isTrue);
      final hintId = controller.getSolverHintArrowId();
      expect(hintId, isNotNull);

      final hintArrow = controller.arrows.firstWhere((a) => a.id == hintId);
      expect(controller.isArrowClear(hintArrow), isTrue);

      while (controller.remainingArrows > 0) {
        final nextId = controller.getSolverHintArrowId();
        expect(nextId, isNotNull);
        final a = controller.arrows.firstWhere((el) => el.id == nextId);
        expect(controller.isArrowClear(a), isTrue);
        a.alive = false;
        for (final pt in a.pts) {
          controller.own[pt.y * controller.width + pt.x] = -1;
        }
        controller.movesUsed++;
      }

      expect(controller.remainingArrows, equals(0));
      expect(controller.calculateEarnedStars(), equals(3));
    });

    test('3. Unlimited Shape-Based Levels Across All Tiers', () {
      for (int lvl in [1, 2, 3, 4, 5, 50, 51, 100, 101, 150, 250, 500]) {
        final board = LevelGenerator.generate(level: lvl, seed: lvl * 7919 + 12345);
        final solver = PuzzleSolver(width: board.width, height: board.height, mask: board.mask);
        expect(solver.solve(board.arrows, board.own).isSolvable, isTrue);
      }
    });

    test('4. AdMob Test Ads Rules (Ad-Free Early Levels + Optional Rewarded)', () async {
      final ads = AdsService();
      expect(ads.canShowInterstitial(1), isFalse);
      expect(ads.canShowInterstitial(5), isFalse);
      expect(ads.canShowInterstitial(6), isTrue);

      bool granted = false;
      await ads.showRewardedAd(onCompleted: (ok) => granted = ok);
      expect(granted, isTrue);
    });
  });
}
