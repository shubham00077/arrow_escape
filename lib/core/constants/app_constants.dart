class AppConstants {
  static const String appName = 'ARROW ESCAPE';
  static const String saveFileName = 'arrow_puzzle_save.json';

  static const List<String> difficultyTiers = [
    'Easy',
    'Medium',
    'Hard',
    'Expert',
    'Insane',
  ];

  static const Map<int, String> tutorialTips = {
    1: 'Tap an arrow that has free space ahead',
    2: 'Careful: blocked arrows cost a heart',
    3: 'Stuck? Tap the lightbulb for a hint',
    6: 'Drag to pan, pinch to zoom',
  };
}
