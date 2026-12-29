import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/about/screens/about_screen.dart';
import 'features/gameplay/screens/game_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/levels/screens/level_select_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'services/ads_service.dart';
import 'services/game_storage.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await GameStorage().init();
  } catch (e) {
    debugPrint('GameStorage init error: $e');
  }

  try {
    await AdsService().init();
  } catch (e) {
    debugPrint('AdsService init error: $e');
  }

  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('NotificationService init error: $e');
  }

  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (e) {
    debugPrint('SystemChrome init error: $e');
  }

  runApp(const ArrowPuzzleApp());
}

class ArrowPuzzleApp extends StatefulWidget {
  const ArrowPuzzleApp({super.key});

  @override
  State<ArrowPuzzleApp> createState() => _ArrowPuzzleAppState();
}

class _ArrowPuzzleAppState extends State<ArrowPuzzleApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService().setOnOpenLevel(_openGameplayFromNotification);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationService().setOnOpenLevel(null);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      GameStorage().save();
    }
  }

  void _openGameplayFromNotification(int level) {
    if (!mounted) return;
    if (_showSplash) {
      setState(() => _showSplash = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pushGameplay(level);
      });
      return;
    }
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _pushGameplay(level);
  }

  void _pushLevels() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/levels'),
        builder: (ctx) => LevelSelectScreen(
          onSelectLevel: (lvl) => _pushGameplay(lvl),
          onGoBack: () => Navigator.of(ctx).maybePop(),
        ),
      ),
    );
  }

  void _pushSettings() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/settings'),
        builder: (ctx) => SettingsScreen(
          onGoBack: () => Navigator.of(ctx).maybePop(),
          onPreferencesChanged: () => setState(() {}),
        ),
      ),
    );
  }

  void _pushAbout() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/about'),
        builder: (ctx) => AboutScreen(
          onGoBack: () => Navigator.of(ctx).maybePop(),
        ),
      ),
    );
  }

  void _pushGameplay(int level) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        settings: RouteSettings(name: '/gameplay/$level'),
        builder: (ctx) => GameScreen(
          initialLevel: level,
          onGoHome: () => _navigatorKey.currentState?.popUntil((r) => r.isFirst),
        ),
      ),
    );
  }

  void _applySystemUiStyle(bool isDark) {
    final palette = AppPalette.of(isDark);
    final iconBrightness = _showSplash || isDark ? Brightness.light : Brightness.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        systemNavigationBarColor: _showSplash
            ? AppColors.deepNavy
            : palette.scaffoldBg,
        systemNavigationBarIconBrightness: iconBrightness,
        systemNavigationBarContrastEnforced: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = GameStorage().data.darkMode;
    _applySystemUiStyle(isDark);

    final Widget rootHome = _showSplash
        ? SplashScreen(
            onSplashFinished: () {
              final pendingLvl = NotificationService().consumePendingLevel();
              setState(() => _showSplash = false);
              if (pendingLvl != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _pushGameplay(pendingLvl);
                });
              }
            },
          )
        : HomeScreen(
            onPlay: () {
              final active = GameStorage().data.activeSession;
              _pushGameplay(active?.level ?? GameStorage().data.unlockedLevel);
            },
            onLevels: _pushLevels,
            onSettings: _pushSettings,
            onAbout: _pushAbout,
          );

    return MaterialApp(
      navigatorKey: _navigatorKey,
      restorationScopeId: 'arrow_puzzle_app',
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getThemeData(false),
      darkTheme: AppTheme.getThemeData(true),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: rootHome,
    );
  }
}
