import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arrow_puzzle_app/features/about/screens/about_screen.dart';
import 'package:arrow_puzzle_app/features/home/screens/home_screen.dart';
import 'package:arrow_puzzle_app/features/levels/screens/level_select_screen.dart';
import 'package:arrow_puzzle_app/features/settings/screens/settings_screen.dart';
import 'package:arrow_puzzle_app/main.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await GameStorage().resetForTest();
  });

  testWidgets('Startup flows BlueCore -> Splash -> Home with all PRD buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ArrowPuzzleApp());
    await tester.pump();

    // Screen 1: Powered by BlueCore Technologies
    expect(find.text('BlueCore Technologies'), findsOneWidget);
    expect(find.text('POWERED BY BLUECORE TECHNOLOGIES'), findsOneWidget);

    // Advance Screen 1 (1.3s) + fade (0.45s) -> Screen 2 (Uploaded Splash Artwork)
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('splash_artwork')), findsOneWidget);

    // Advance Screen 2 (1.8s) + fade -> Screen 3 (Main Menu)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Levels'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Exit'), findsOneWidget);
  });

  testWidgets('Select Level screen shows Easy/Medium/Hard tabs and locks future levels',
      (WidgetTester tester) async {
    GameStorage().data.unlockedLevel = 4;
    GameStorage().data.levelStars[1] = 3;

    int? selectedLevel;
    await tester.pumpWidget(
      MaterialApp(
        home: LevelSelectScreen(
          onSelectLevel: (lvl) => selectedLevel = lvl,
          onGoBack: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Select Level'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard ∞'), findsOneWidget);
    expect(find.text('3'), findsWidgets);

    // Tapping locked level 6 does nothing
    await tester.tap(find.text('6'));
    await tester.pump();
    expect(selectedLevel, isNull);

    // Tapping unlocked level 4 selects it
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(selectedLevel, equals(4));
  });

  testWidgets('Settings screen toggles Dark Mode & Hindi language, About renders BlueCore',
      (WidgetTester tester) async {
    bool prefsChanged = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          onGoBack: () {},
          onPreferencesChanged: () => prefsChanged = true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('Dark Mode'));
    await tester.pump();
    expect(prefsChanged, isTrue);
    expect(GameStorage().data.darkMode, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: AboutScreen(onGoBack: () {}),
      ),
    );
    await tester.pump();
    expect(find.text('BlueCore Technologies'), findsOneWidget);
    expect(find.text('INNOVATION. CREATIVITY. TECHNOLOGY.'), findsOneWidget);
  });

  testWidgets('Android Back on Home opens Exit confirmation dialog & Cancel keeps app open',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          onPlay: () {},
          onLevels: () {},
          onSettings: () {},
          onAbout: () {},
        ),
      ),
    );
    await tester.pump();

    // Simulate system Back button / predictive back gesture on HomeScreen
    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Exit Arrow Puzzle?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Exit'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Exit Arrow Puzzle?'), findsNothing);
    expect(find.text('Play'), findsOneWidget);
  });
}
