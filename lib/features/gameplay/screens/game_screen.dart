import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/ads_service.dart';
import '../../../services/game_storage.dart';
import '../../../services/notification_service.dart';
import '../../../services/sound_service.dart';
import '../../../ui/dialogs/game_over_screen.dart';
import '../../../ui/dialogs/level_complete_screen.dart';
import '../../../ui/dialogs/pause_dialog.dart';
import '../logic/game_controller.dart';
import '../models/point_2d.dart';
import '../widgets/game_canvas.dart';

class GameScreen extends StatefulWidget {
  final int initialLevel;
  final VoidCallback onGoHome;

  const GameScreen({
    super.key,
    required this.initialLevel,
    required this.onGoHome,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late GameController game;
  final storage = GameStorage();
  final GlobalKey<GameCanvasState> _canvasKey = GlobalKey<GameCanvasState>();
  Timer? _playTimer;
  int _elapsedSeconds = 0;
  bool _isPaused = false;
  bool _isShaking = false;
  String _feedbackBanner = '';
  Timer? _feedbackTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = GameController();
    _loadLevel(widget.initialLevel);

    _playTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!game.isOver && !_isPaused && mounted) {
        _elapsedSeconds++;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _persistActiveSession();
    } else if (state == AppLifecycleState.paused) {
      _persistActiveSession();
      if (!game.isOver && !_isPaused) {
        _openPauseDialog();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playTimer?.cancel();
    _feedbackTimer?.cancel();
    if (!game.isOver) {
      _persistActiveSession();
    }
    super.dispose();
  }

  void _persistActiveSession() {
    if (game.isOver) return;
    final clearedIds = game.arrows
        .where((a) => !a.alive)
        .map((a) => a.id)
        .toList();
    storage.data.activeSession = ActiveGameSession(
      level: game.curLevel,
      movesUsed: game.movesUsed,
      elapsedSeconds: _elapsedSeconds,
      clearedArrowIds: clearedIds,
    );
    storage.save();
  }

  void _clearActiveSession() {
    storage.data.activeSession = null;
    storage.save();
  }

  void _loadLevel(int level, {bool restoreSaved = true}) {
    final seed = level * 7919 + 12345;
    game.generateBoard(level, seed);
    _elapsedSeconds = 0;
    _isPaused = false;
    _feedbackBanner = '';

    final saved = storage.data.activeSession;
    if (restoreSaved && saved != null && saved.level == level) {
      game.movesUsed = saved.movesUsed;
      _elapsedSeconds = saved.elapsedSeconds;
      final clearedSet = saved.clearedArrowIds.toSet();
      for (final a in game.arrows) {
        if (clearedSet.contains(a.id)) {
          a.alive = false;
          a.done = true;
          for (final pt in a.pts) {
            game.own[pt.y * game.width + pt.x] = -1;
          }
        }
      }
    }
    setState(() {});
  }

  void _showFeedback(String msg) {
    _feedbackTimer?.cancel();
    setState(() => _feedbackBanner = msg);
    _feedbackTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _feedbackBanner = '');
    });
  }

  void _triggerShake() {
    setState(() => _isShaking = true);
    Future.delayed(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => _isShaking = false);
    });
  }

  void _openPauseDialog() {
    if (_isPaused || game.isOver) return;
    SoundService().playClick();
    setState(() => _isPaused = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => PauseDialog(
        onResume: () {
          if (mounted) setState(() => _isPaused = false);
        },
        onHome: () {
          storage.save();
          widget.onGoHome();
        },
      ),
    );
  }

  void _handleTapArrow(int arrowId) {
    if (game.isOver || _isPaused) return;
    final a = game.arrows[arrowId];
    if (!a.alive) return;

    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
    setState(() {
      game.selectedArrowId = arrowId;
    });
    SoundService().playSelect();

    game.movesUsed++;
    storage.data.totalMoves++;

    if (game.isArrowClear(a)) {
      a.alive = false;
      a.animStartTime = now;
      game.undoStack.add(UndoSnapshot(arrowId: arrowId, pts: a.pts, d: a.d));
      for (final t in a.pts) {
        game.own[t.y * game.width + t.x] = -1;
      }

      // Build smooth snake exit ray points
      final h = a.pts.last;
      final rayCells = game.width + game.height;
      a.extPts = List<Point2D>.from(a.pts);
      for (int i = 1; i <= rayCells; i++) {
        a.extPts.add(Point2D(h.x + a.d.x * i, h.y + a.d.y * i));
      }

      if (game.hintArrowId == arrowId) game.hintArrowId = null;
      game.selectedArrowId = null;

      SoundService().playValidMove();
      game.spawnParticles(h.x + 0.5, h.y + 0.5, 8, false);
      setState(() {});

      if (game.remainingArrows == 0) {
        _onLevelComplete();
      } else if (game.maxAllowedMoves != null && game.movesUsed >= game.maxAllowedMoves!) {
        _onGameOver();
      } else {
        _persistActiveSession();
      }
    } else {
      a.flashUntilTime = now + 0.45;
      SoundService().playInvalidMove();
      _triggerShake();
      final s = AppStrings(storage.data.language);
      _showFeedback(s.invalidMove);

      setState(() {});

      if (game.maxAllowedMoves != null && game.movesUsed >= game.maxAllowedMoves!) {
        _onGameOver();
      }
    }
  }

  void _onLevelComplete() {
    game.isOver = true;
    _clearActiveSession();
    SoundService().playWin();
    game.spawnParticles(game.width / 2.0, game.height / 2.0, 26, true);

    final starsEarned = game.calculateEarnedStars();
    final prevStars = storage.data.levelStars[game.curLevel] ?? 0;
    if (starsEarned > prevStars) {
      storage.data.levelStars[game.curLevel] = starsEarned;
    }

    final prevBest = storage.data.bestMovesByLevel[game.curLevel];
    if (prevBest == null || game.movesUsed < prevBest) {
      storage.data.bestMovesByLevel[game.curLevel] = game.movesUsed;
    }

    storage.data.totalPlayTimeSeconds += _elapsedSeconds;

    final nextLevel = game.curLevel + 1;
    bool unlockedNewLevel = false;
    if (nextLevel > storage.data.unlockedLevel) {
      storage.data.unlockedLevel = nextLevel;
      unlockedNewLevel = true;
    }
    storage.save();

    if (unlockedNewLevel) {
      final s = AppStrings(storage.data.language);
      NotificationService().notifyLevelUnlocked(
        level: nextLevel,
        title: s.levelUnlockedNotifTitle(nextLevel),
        body: s.levelUnlockedNotifBody,
      );
    }

    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      AdsService().showInterstitialAd(
        level: game.curLevel,
        onDismissed: () {
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LevelCompleteScreen(
                level: game.curLevel,
                starsEarned: starsEarned,
                movesUsed: game.movesUsed,
                onNextLevel: () {
                  Navigator.of(context).pop();
                  _loadLevel(game.curLevel + 1);
                },
                onReplay: () {
                  Navigator.of(context).pop();
                  _loadLevel(game.curLevel);
                },
                onHome: () {
                  Navigator.of(context).pop();
                  widget.onGoHome();
                },
              ),
            ),
          );
        },
      );
    });
  }

  void _onGameOver() {
    game.isOver = true;
    _clearActiveSession();
    SoundService().playGameOver();
    storage.data.totalPlayTimeSeconds += _elapsedSeconds;
    storage.save();

    final score = game.calculateScore();
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GameOverScreen(
            score: score,
            onTryAgain: () {
              Navigator.of(context).pop();
              _loadLevel(game.curLevel);
            },
            onHome: () {
              Navigator.of(context).pop();
              widget.onGoHome();
            },
          ),
        ),
      );
    });
  }

  void _undo() {
    if (game.isOver || _isPaused || game.undoStack.isEmpty) return;
    final snap = game.undoStack.removeLast();
    final a = game.arrows[snap.arrowId];
    if (a.pts.any((t) => game.own[t.y * game.width + t.x] >= 0)) {
      game.undoStack.add(snap);
      return;
    }

    a.alive = true;
    a.animStartTime = null;
    a.done = false;
    for (final t in a.pts) {
      game.own[t.y * game.width + t.x] = snap.arrowId;
    }

    SoundService().playUndo();
    _persistActiveSession();
    setState(() {});
  }

  Future<void> _useHint() async {
    if (game.isOver || _isPaused) return;
    final s = AppStrings(storage.data.language);
    final palette = AppPalette.of(storage.data.darkMode);

    if (storage.data.hints <= 0) {
      final watchAd = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            s.outOfHintsTitle,
            style: TextStyle(color: palette.textPrimary, fontWeight: FontWeight.w800),
          ),
          content: Text(
            s.outOfHintsMessage,
            style: TextStyle(color: palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancel, style: TextStyle(color: palette.textSecondary)),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(ctx).pop(true),
              icon: const Icon(Icons.ondemand_video_rounded, size: 18),
              label: Text(s.watchAd, style: const TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      );

      if (watchAd == true) {
        await AdsService().showRewardedAd(onCompleted: (granted) {
          if (!mounted) return;
          if (granted) {
            setState(() => storage.data.hints += 2);
            storage.save();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.hintsAdded)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.adNotCompleted)),
            );
          }
        });
      }
      return;
    }

    final hintId = game.getSolverHintArrowId();
    if (hintId != null) {
      setState(() {
        game.hintArrowId = hintId;
        storage.data.hints--;
        game.hintsUsed++;
      });
      storage.save();
      SoundService().playHint();
    }
  }

  Future<void> _confirmReset() async {
    if (game.isOver || _isPaused) return;
    SoundService().playClick();
    final s = AppStrings(storage.data.language);
    final palette = AppPalette.of(storage.data.darkMode);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          s.resetTitle,
          style: TextStyle(color: palette.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: Text(
          s.resetMessage,
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel, style: TextStyle(color: palette.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(s.reset, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      _clearActiveSession();
      _loadLevel(game.curLevel, restoreSaved: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = storage.data;
    final palette = AppPalette.of(data.darkMode);
    final s = AppStrings(data.language);
    final shapeName = s.isHindi ? game.currentShape.hindiName : game.currentShape.name;

    Widget screen = PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openPauseDialog();
      },
      child: Scaffold(
        backgroundColor: palette.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _openPauseDialog,
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.levelLabel(game.curLevel),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
              ),
              Text(
                '$shapeName · ${game.difficultyTier}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.center_focus_strong_rounded, size: 22),
              tooltip: 'Fit Board',
              onPressed: () {
                SoundService().playClick();
                _canvasKey.currentState?.fitToScreen();
              },
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.yellowArrow, size: 21),
                  const SizedBox(width: 4),
                  Text(
                    '${data.totalStars}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Clean Status Pills
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatusChip(
                      palette: palette,
                      icon: Icons.near_me_rounded,
                      text: s.arrowsLeft(game.remainingArrows),
                    ),
                    _buildStatusChip(
                      palette: palette,
                      icon: Icons.touch_app_rounded,
                      text: game.maxAllowedMoves != null
                          ? s.movesLimit(game.movesUsed, game.maxAllowedMoves!)
                          : s.movesCount(game.movesUsed),
                      isWarning: game.maxAllowedMoves != null &&
                          (game.maxAllowedMoves! - game.movesUsed) <= 3,
                    ),
                  ],
                ),
              ),
              if (_feedbackBanner.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _feedbackBanner,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 6),
              // Shape Labyrinth Board (Pinch-Zoom + Pan + Tap)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.boardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepNavy.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: GameCanvas(
                        key: _canvasKey,
                        game: game,
                        palette: palette,
                        onTapArrow: _handleTapArrow,
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom Controls: Undo, Hint, Reset
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildBottomControl(
                      palette: palette,
                      icon: Icons.undo_rounded,
                      label: s.undo,
                      enabled: game.undoStack.isNotEmpty,
                      onTap: _undo,
                    ),
                    _buildBottomControl(
                      palette: palette,
                      icon: Icons.lightbulb_rounded,
                      label: s.hint,
                      badge: '${data.hints}',
                      enabled: true,
                      onTap: _useHint,
                    ),
                    _buildBottomControl(
                      palette: palette,
                      icon: Icons.refresh_rounded,
                      label: s.reset,
                      enabled: true,
                      onTap: _confirmReset,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (_isShaking) {
      return TweenAnimationBuilder<double>(
        key: UniqueKey(),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 240),
        builder: (context, val, child) {
          final dx = math.sin(val * math.pi * 4) * 7.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: screen,
      );
    }
    return screen;
  }

  Widget _buildStatusChip({
    required AppPalette palette,
    required IconData icon,
    required String text,
    bool isWarning = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isWarning ? AppColors.error : palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isWarning ? AppColors.error : palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isWarning ? Colors.white : AppColors.primaryPurple,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: isWarning ? Colors.white : palette.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControl({
    required AppPalette palette,
    required IconData icon,
    required String label,
    String? badge,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: enabled ? onTap : null,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.surface,
                      border: Border.all(color: palette.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: palette.isDark ? 0.25 : 0.07),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.primaryPurple,
                      size: 26,
                    ),
                  ),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.scaffoldBg, width: 1.5),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
