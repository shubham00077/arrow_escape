import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/features/gameplay/logic/game_controller.dart';
import 'package:arrow_puzzle_app/features/gameplay/models/game_mode.dart';

void main() {
  group('Game Modes Specifications Tests', () {
    test('GameModeConfig returns all 7 modes correctly', () {
      expect(GameModeConfig.modes.length, equals(7));

      final classic = GameModeConfig.getByModeId('classic');
      expect(classic.initialHearts, equals(3));
      expect(classic.hasTimer, isTrue);

      final timeAttack = GameModeConfig.getByModeId('timeAttack');
      expect(timeAttack.isCountdownTimer, isTrue);
      expect(timeAttack.timeLimitSeconds, equals(60));

      final limitedMoves = GameModeConfig.getByModeId('limitedMoves');
      expect(limitedMoves.hasMoveLimit, isTrue);

      final zen = GameModeConfig.getByModeId('zen');
      expect(zen.initialHearts, equals(999));
      expect(zen.hasTimer, isFalse);

      final expert = GameModeConfig.getByModeId('expert');
      expect(expert.initialHearts, equals(1));

      final daily = GameModeConfig.getByModeId('daily');
      expect(daily.id, equals('daily'));

      final endless = GameModeConfig.getByModeId('endless');
      expect(endless.id, equals('endless'));
    });

    test('GameController initializes mode rules correctly', () {
      final controller = GameController();
      controller.generateBoard(1, 12345, modeId: 'timeAttack');

      expect(controller.modeConfig.isCountdownTimer, isTrue);
      expect(controller.countdownTimeSeconds, equals(60));

      controller.generateBoard(1, 12345, modeId: 'expert');
      expect(controller.hearts, equals(1));

      controller.generateBoard(1, 12345, modeId: 'zen');
      expect(controller.hearts, equals(999));
    });
  });
}
