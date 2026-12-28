// Arrow Puzzle widget test

import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/main.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';

void main() {
  testWidgets('ArrowPuzzleApp loads home screen test', (WidgetTester tester) async {
    await GameStorage().init();

    await tester.pumpWidget(const ArrowPuzzleApp());
    await tester.pump();

    // Verify that Arrow Puzzle title is displayed on home screen.
    expect(find.text('Arrow Puzzle'), findsOneWidget);
  });
}
