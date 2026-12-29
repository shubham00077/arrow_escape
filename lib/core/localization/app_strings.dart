class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isHindi => lang == 'hi';

  String get appTitle => isHindi ? 'एरो पज़ल' : 'Arrow Puzzle';
  String get arrowWord => isHindi ? 'एरो' : 'Arrow';
  String get puzzleWord => isHindi ? 'पज़ल' : 'Puzzle';
  String get tagline => isHindi ? 'सोचें • चलें • सुलझाएं' : 'Think • Move • Solve';
  String get poweredBy => isHindi
      ? 'ब्लूकोर टेक्नोलॉजीज़ द्वारा संचालित'
      : 'POWERED BY BLUECORE TECHNOLOGIES';
  String get poweredByLabel => isHindi ? 'द्वारा संचालित' : 'Powered by';
  String get companyTagline => 'INNOVATION. CREATIVITY. TECHNOLOGY.';

  // Home Menu
  String get play => isHindi ? 'खेलें' : 'Play';
  String get levels => isHindi ? 'लेवल' : 'Levels';
  String get settings => isHindi ? 'सेटिंग्स' : 'Settings';
  String get about => isHindi ? 'जानकारी' : 'About';
  String get exit => isHindi ? 'बाहर निकलें' : 'Exit';

  // Exit Dialog
  String get exitTitle => isHindi ? 'गेम बंद करें?' : 'Exit Arrow Puzzle?';
  String get exitMessage => isHindi
      ? 'क्या आप वाकई गेम से बाहर निकलना चाहते हैं?'
      : 'Are you sure you want to exit the game?';
  String get cancel => isHindi ? 'रद्द करें' : 'Cancel';

  // Level Select
  String get selectLevel => isHindi ? 'लेवल चुनें' : 'Select Level';
  String get easy => isHindi ? 'आसान' : 'Easy';
  String get medium => isHindi ? 'मध्यम' : 'Medium';
  String get hard => isHindi ? 'कठिन' : 'Hard';

  // Gameplay
  String levelLabel(int level) => isHindi ? 'लेवल $level' : 'Level $level';
  String get undo => isHindi ? 'पूर्ववत' : 'Undo';
  String get hint => isHindi ? 'संकेत' : 'Hint';
  String get reset => isHindi ? 'रीसेट' : 'Reset';
  String movesCount(int moves) => isHindi ? 'चालें: $moves' : 'Moves: $moves';
  String movesLimit(int moves, int max) =>
      isHindi ? 'चालें: $moves / $max' : 'Moves: $moves / $max';
  String arrowsLeft(int count) => isHindi ? 'बचे तीर: $count' : 'Arrows: $count';
  String get invalidMove => isHindi
      ? 'रास्ता बंद है! दूसरा तीर चुनें।'
      : 'Path blocked! Try another arrow.';

  // Reset Dialog
  String get resetTitle => isHindi ? 'लेवल रीसेट करें?' : 'Reset Level?';
  String get resetMessage => isHindi
      ? 'क्या आप बोर्ड को शुरुआत से रीसेट करना चाहते हैं? आपकी चालें 0 हो जाएंगी।'
      : 'Restore the puzzle to its starting positions? Your move count will reset.';

  // Hint Ad Dialog
  String get outOfHintsTitle => isHindi ? 'और संकेत चाहिए?' : 'Need More Hints?';
  String get outOfHintsMessage => isHindi
      ? 'आपके पास मुफ्त संकेत खत्म हो गए हैं। +2 अतिरिक्त संकेत पाने के लिए एक छोटा विज्ञापन देखें।'
      : 'You are out of free hints. Watch a short optional ad to earn +2 extra hints!';
  String get watchAd => isHindi ? 'विज्ञापन देखें (+2)' : 'Watch Ad (+2)';
  String get hintsAdded => isHindi
      ? '+2 संकेत जोड़े गए!'
      : '+2 extra hints unlocked!';
  String get adNotCompleted => isHindi
      ? 'इनाम पाने के लिए पूरा विज्ञापन देखें।'
      : 'Complete the ad to earn your reward.';

  // Level Complete
  String get levelComplete => isHindi ? 'लेवल पूरा हुआ!' : 'Level Complete!';
  String yourMoves(int moves) =>
      isHindi ? 'आपकी चालें: $moves' : 'Your Moves: $moves';
  String get nextLevel => isHindi ? 'अगला लेवल' : 'Next Level';
  String get replay => isHindi ? 'फिर खेलें' : 'Replay';
  String get home => isHindi ? 'होम' : 'Home';

  // Pause
  String get gamePaused => isHindi ? 'गेम रुका है' : 'Game Paused';
  String get continuePlaying => isHindi ? 'खेलना जारी रखें?' : 'Continue playing?';
  String get resume => isHindi ? 'जारी रखें' : 'Resume';

  // Game Over
  String get gameOver => isHindi ? 'गेम ओवर' : 'Game Over';
  String get betterLuck =>
      isHindi ? 'अगली बार बेहतर किस्मत!' : 'Better Luck Next Time!';
  String yourScore(int score) =>
      isHindi ? 'आपका स्कोर: $score' : 'Your Score: $score';
  String get tryAgain => isHindi ? 'फिर प्रयास करें' : 'Try Again';

  // Settings
  String get gameSettings => isHindi ? 'गेम सेटिंग्स' : 'Game Settings';
  String get music => isHindi ? 'संगीत' : 'Music';
  String get soundEffects => isHindi ? 'ध्वनि प्रभाव' : 'Sound Effects';
  String get vibration => isHindi ? 'वाइब्रेशन' : 'Vibration';
  String get display => isHindi ? 'डिस्प्ले' : 'Display';
  String get darkMode => isHindi ? 'डार्क मोड' : 'Dark Mode';
  String get language => isHindi ? 'भाषा' : 'Language';
  String get notifications => isHindi ? 'सूचनाएं' : 'Notifications';
  String get others => isHindi ? 'अन्य' : 'Others';
  String get rateUs => isHindi ? 'रेटिंग दें' : 'Rate Us';
  String get shareApp => isHindi ? 'ऐप शेयर करें' : 'Share App';
  String get privacyPolicy => isHindi ? 'गोपनीयता नीति' : 'Privacy Policy';
  String get termsAndConditions =>
      isHindi ? 'नियम और शर्तें' : 'Terms and Conditions';
  String get rateUsMsg => isHindi
      ? 'Arrow Puzzle को पसंद करने के लिए धन्यवाद!'
      : 'Thank you for supporting Arrow Puzzle!';
  String get shareAppMsg => isHindi
      ? 'शेयर टेक्स्ट कॉपी हो गया: Arrow Puzzle खेलें - Think • Move • Solve!'
      : 'Share message copied: Play Arrow Puzzle - Think • Move • Solve!';

  // About
  String get aboutDescription => isHindi
      ? 'एक मज़ेदार और चुनौतीपूर्ण एरो पज़ल गेम। तीरों को सही दिशा में चलाएं और स्मार्ट चालों से हर लेवल हल करें।'
      : 'A fun and challenging arrow puzzle game. Move the arrows and solve each level with smart moves.';
  String get versionLabel => isHindi ? 'संस्करण 1.0.0' : 'Version 1.0.0';
  String get developedBy => isHindi ? 'निर्माता' : 'Developed by';
  String get contactUs => isHindi ? 'संपर्क करें' : 'Contact';

  // Notifications
  String levelUnlockedNotifTitle(int level) =>
      isHindi ? 'लेवल $level अनलॉक!' : 'Level $level Unlocked!';
  String get levelUnlockedNotifBody =>
      isHindi ? 'अभी खेलने के लिए टैप करें।' : 'Tap to play now.';
}
