import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/gameplay/screens/game_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/inventory/screens/inventory_screen.dart';
import 'features/levels/screens/level_select_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/shop/screens/shop_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'models/game_theme.dart';
import 'services/game_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GameStorage().init();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ArrowPuzzleApp());
}

class ArrowPuzzleApp extends StatefulWidget {
  const ArrowPuzzleApp({super.key});

  @override
  State<ArrowPuzzleApp> createState() => _ArrowPuzzleAppState();
}

class _ArrowPuzzleAppState extends State<ArrowPuzzleApp> {
  String _currentRoute = 'splash'; // 'splash', 'home', 'levelSelect', 'gameplay', 'profile', 'shop', 'inventory'
  String _activeGameMode = 'classic';

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: theme.isDark ? Brightness.light : Brightness.dark,
    ));

    Widget bodyWidget;
    switch (_currentRoute) {
      case 'splash':
        bodyWidget = SplashScreen(
          onSplashFinished: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
        );
        break;
      case 'levelSelect':
        bodyWidget = LevelSelectScreen(
          onSelectLevel: (lvl) {
            GameStorage().data.level = lvl;
            GameStorage().save();
            setState(() {
              _activeGameMode = 'classic';
              _currentRoute = 'gameplay';
            });
          },
          onGoBack: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
        );
        break;
      case 'profile':
        bodyWidget = ProfileScreen(
          onGoBack: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
        );
        break;
      case 'shop':
        bodyWidget = ShopScreen(
          onGoBack: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
          onStateUpdated: () {
            setState(() {});
          },
        );
        break;
      case 'inventory':
        bodyWidget = InventoryScreen(
          onGoBack: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
        );
        break;
      case 'gameplay':
        bodyWidget = GameScreen(
          mode: _activeGameMode,
          onGoHome: () {
            setState(() {
              _currentRoute = 'home';
            });
          },
        );
        break;
      case 'home':
      default:
        bodyWidget = HomeScreen(
          onStartGame: (mode) {
            setState(() {
              _activeGameMode = mode;
              _currentRoute = 'gameplay';
            });
          },
          onNavigate: (route) {
            setState(() {
              _currentRoute = route;
            });
          },
          onStateUpdated: () {
            setState(() {});
          },
        );
        break;
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getThemeData(theme),
      home: bodyWidget,
    );
  }
}
