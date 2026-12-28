import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/game_theme.dart';
import '../../../services/ads_service.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../../ui/dialogs/game_over_dialog.dart';
import '../../economy/services/economy_service.dart';
import '../../../ui/dialogs/pause_dialog.dart';
import '../../../ui/dialogs/settings_dialog.dart';
import '../logic/game_controller.dart';
import '../models/game_mode.dart';
import '../models/point_2d.dart';
import '../widgets/game_canvas.dart';

class GameScreen extends StatefulWidget {
  final String mode;
  final VoidCallback onGoHome;

  const GameScreen({
    super.key,
    required this.mode,
    required this.onGoHome,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late GameController game;
  final storage = GameStorage();
  final GlobalKey<GameCanvasState> _canvasKey = GlobalKey<GameCanvasState>();

  Timer? _gameTimer;
  int _elapsedSeconds = 0;
  String _tipText = '';
  Timer? _tipTimer;
  String _comboText = '';
  Timer? _comboTimer;
  bool _isShaking = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = GameController();
    _startNewLevel(widget.mode);

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!game.isOver && !_isPaused && mounted) {
        setState(() {
          _elapsedSeconds++;
          if (game.modeConfig.isCountdownTimer) {
            game.countdownTimeSeconds--;
            if (game.countdownTimeSeconds <= 0) {
              _onLose();
            }
          }
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !game.isOver && !_isPaused) {
      _pauseGame();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gameTimer?.cancel();
    _tipTimer?.cancel();
    _comboTimer?.cancel();
    super.dispose();
  }

  void _pauseGame() {
    setState(() {
      _isPaused = true;
    });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PauseDialog(
        onResume: () {
          setState(() {
            _isPaused = false;
          });
        },
        onRestart: () {
          setState(() {
            _isPaused = false;
          });
          _startNewLevel(game.mode);
        },
        onMenu: widget.onGoHome,
      ),
    );
  }

  void _startNewLevel(String modeId) {
    game.mode = modeId;
    final lvl = modeId == 'daily' ? GameController.getDailyLevel() : storage.data.level;
    final seed = modeId == 'daily' ? GameController.getTodayKey() : lvl * 7919 + 12345;

    game.generateBoard(lvl, seed, modeId: modeId);
    _elapsedSeconds = 0;
    _tipText = '';
    _isPaused = false;

    if (modeId == 'level' || modeId == 'classic') {
      if (AppConstants.tutorialTips.containsKey(lvl) && storage.data.tips[lvl.toString()] == null) {
        _showTip(AppConstants.tutorialTips[lvl]!, durationMs: lvl == 1 ? 0 : 6000);
      }
    }
    setState(() {});
  }

  void _showTip(String msg, {int durationMs = 3000}) {
    _tipTimer?.cancel();
    setState(() {
      _tipText = msg;
    });
    if (durationMs > 0) {
      _tipTimer = Timer(Duration(milliseconds: durationMs), () {
        if (mounted) {
          setState(() {
            _tipText = '';
          });
        }
      });
    }
  }

  void _showCombo(int comboCount) {
    if (comboCount < 2) return;
    _comboTimer?.cancel();
    setState(() {
      _comboText = 'Combo x$comboCount!';
    });
    _comboTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _comboText = '';
        });
      }
    });
  }

  void _triggerShake() {
    setState(() {
      _isShaking = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isShaking = false;
        });
      }
    });
  }

  void _handleTapArrow(int arrowId) {
    if (game.isOver || _isPaused) return;
    final a = game.arrows[arrowId];
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;

    game.movesUsed++;

    if (game.isArrowClear(a)) {
      a.alive = false;
      a.animStartTime = now;
      game.undoStack.add(UndoSnapshot(arrowId: arrowId, pts: a.pts, d: a.d));
      game.taps++;

      for (final t in a.pts) {
        game.own[t.y * game.width + t.x] = -1;
      }

      final h = a.pts.last;
      final rayCells = game.width + game.height;
      a.extPts = List<Point2D>.from(a.pts);
      for (int i = 1; i <= rayCells; i++) {
        a.extPts.add(Point2D(h.x + a.d.x * i, h.y + a.d.y * i));
      }

      // Combo & Sound
      if (now - game.lastOkTime < 1.6) {
        game.combo++;
      } else {
        game.combo = 1;
      }
      game.lastOkTime = now;
      _showCombo(game.combo);

      SoundService().playOk(game.combo);
      game.spawnParticles(h.x + a.d.x * 2 + 0.5, h.y + a.d.y * 2 + 0.5, 8, false);

      if (game.hintArrowId == arrowId) {
        game.hintArrowId = null;
      }

      if (game.curLevel == 1 && (game.mode == 'level' || game.mode == 'classic')) {
        if (game.taps == 1) _showTip('Nice! Keep going');
        if (game.taps == 3) {
          _showTip('');
          storage.data.tips['1'] = 1;
          storage.save();
        }
      }

      setState(() {});

      if (game.remainingArrows == 0) {
        _onWin();
      }
    } else {
      a.flashUntilTime = now + 0.5;
      game.combo = 0;
      SoundService().playBad();
      _triggerShake();

      if (game.modeConfig.type != GameModeType.zen) {
        game.hearts--;
      }

      setState(() {});

      if (game.hearts <= 0) {
        _onLose();
        return;
      }

      if (game.modeConfig.hasMoveLimit && game.movesUsed >= game.maxAllowedMoves) {
        _onLose();
      }
    }
  }

  void _onWin() {
    game.isOver = true;
    SoundService().playWin();
    game.spawnParticles(game.width / 2.0, game.height / 2.0, 35, true);

    EconomyService().recordLevelVictory(
      level: game.curLevel,
      heartsLeft: game.hearts,
      usedHints: game.hintArrowId != null,
    );

    final beforeStars = storage.data.stars;
    String note = '';

    if (game.mode == 'daily') {
      final todayKey = GameController.getTodayKey();
      final yesterdayKey = GameController.getYesterdayKey();
      final currentDay = storage.data.daily['day'] as int? ?? 0;
      final currentStreak = storage.data.daily['streak'] as int? ?? 0;

      if (currentDay != todayKey) {
        final newStreak = (currentDay == yesterdayKey) ? currentStreak + 1 : 1;
        storage.data.daily['streak'] = newStreak;
        storage.data.daily['day'] = todayKey;
        final topStreak = storage.data.daily['top'] as int? ?? 0;
        storage.data.daily['top'] = math.max(topStreak, newStreak);
        storage.data.stars += game.hearts + 2;
        note = 'Streak: $newStreak day${newStreak > 1 ? "s" : ""} (+2 bonus stars)';
      } else {
        note = 'Come back tomorrow for a new puzzle!';
      }
    } else {
      if (game.curLevel == storage.data.level) {
        storage.data.level++;
        storage.data.best = math.max(storage.data.best, game.curLevel);
      }
      storage.data.stars += game.modeConfig.type == GameModeType.zen ? 1 : game.hearts;
    }

    final newlyUnlocked = GameTheme.themes
        .where((t) => t.needStars > beforeStars && t.needStars <= storage.data.stars)
        .toList();

    if (newlyUnlocked.isNotEmpty) {
      final themeNames = newlyUnlocked.map((t) => t.name).join(', ');
      note = note.isEmpty ? 'Unlocked: $themeNames' : '$note\nUnlocked: $themeNames';
    }

    storage.save();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        AdsService().showInterstitialAd(
          level: game.curLevel,
          context: context,
          onDismissed: () {
            if (mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => GameOverDialog(
                  isWin: true,
                  heartsLeft: game.hearts,
                  formattedTime: _formatTime(_elapsedSeconds),
                  note: note,
                  onPrimaryAction: () {
                    if (game.modeConfig.type == GameModeType.endless) {
                      _startNewLevel('endless');
                    } else {
                      _startNewLevel(game.mode);
                    }
                  },
                  onMenuAction: widget.onGoHome,
                ),
              );
            }
          },
        );
      }
    });
  }

  void _onLose() {
    game.isOver = true;
    SoundService().playLose();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => GameOverDialog(
            isWin: false,
            heartsLeft: 0,
            formattedTime: _formatTime(_elapsedSeconds),
            note: '',
            onPrimaryAction: () => _startNewLevel(game.mode),
            onMenuAction: widget.onGoHome,
          ),
        );
      }
    });
  }

  void _undo() {
    if (game.isOver || game.undoStack.isEmpty) return;
    if (game.undos <= 0 && game.modeConfig.type != GameModeType.zen) {
      AdsService().showRewardedAd(
        context: context,
        onCompleted: (granted) {
          if (granted && mounted) {
            setState(() {
              game.undos += 2;
            });
          }
        },
      );
      return;
    }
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

    if (game.modeConfig.type != GameModeType.zen) {
      game.undos--;
    }
    SoundService().playUndo();
    setState(() {});
  }

  void _useHint() {
    if (game.isOver) return;
    if (game.hints <= 0 && game.modeConfig.type != GameModeType.zen) {
      AdsService().showRewardedAd(
        context: context,
        onCompleted: (granted) {
          if (granted && mounted) {
            setState(() {
              game.hints += 2;
            });
          }
        },
      );
      return;
    }
    final hintId = game.getSolverHintArrowId();
    if (hintId != null) {
      game.hintArrowId = hintId;
      if (game.modeConfig.type != GameModeType.zen) {
        game.hints--;
      }
      SoundService().playHint();
      setState(() {});
    }
  }

  String _formatTime(int totalSecs) {
    final m = totalSecs ~/ 60;
    final s = totalSecs % 60;
    return '$m:${s.toString().padLeft(2, "0")}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(storage.data.theme);
    final totalArrows = game.arrows.length;
    final remArrows = game.remainingArrows;
    final progress = totalArrows > 0 ? (1.0 - remArrows / totalArrows) : 0.0;

    Widget bodyWidget = Container(
      color: theme.bg1,
      child: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: widget.onGoHome,
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.fg),
                    style: IconButton.styleFrom(
                      backgroundColor: theme.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: theme.line),
                      ),
                    ),
                  ),
                  Text(
                    game.modeConfig.name,
                    style: TextStyle(
                      color: theme.fg,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _pauseGame,
                        icon: Icon(Icons.pause_rounded, color: theme.fg),
                        style: IconButton.styleFrom(
                          backgroundColor: theme.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: theme.line),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: () {
                          SoundService().playClick();
                          showDialog(
                            context: context,
                            builder: (_) => SettingsDialog(
                              onThemeChanged: () => setState(() {}),
                            ),
                          );
                        },
                        icon: Icon(Icons.tune_rounded, color: theme.fg),
                        style: IconButton.styleFrom(
                          backgroundColor: theme.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: theme.line),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPill(Icons.near_me_outlined, '$remArrows', theme),
                  // Hearts Row
                  if (game.modeConfig.type == GameModeType.zen)
                    _buildPill(Icons.spa_rounded, 'Zen', theme)
                  else
                    Row(
                      children: List.generate(math.min(3, game.hearts), (index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Icon(
                            Icons.favorite_rounded,
                            color: theme.badColor,
                            size: 22,
                          ),
                        );
                      }),
                    ),
                  // Timer / Moves Pill
                  if (game.modeConfig.isCountdownTimer)
                    _buildPill(
                      Icons.timer_rounded,
                      _formatTime(game.countdownTimeSeconds),
                      theme,
                      isWarning: game.countdownTimeSeconds <= 10,
                    )
                  else if (game.modeConfig.hasMoveLimit)
                    _buildPill(
                      Icons.touch_app_rounded,
                      '${game.movesUsed}/${game.maxAllowedMoves}',
                      theme,
                    )
                  else if (game.modeConfig.hasTimer)
                    _buildPill(Icons.timer_outlined, _formatTime(_elapsedSeconds), theme)
                  else
                    _buildPill(Icons.all_inclusive_rounded, 'Infinite', theme),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: theme.acc,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      game.difficultyTier,
                      style: TextStyle(
                        color: theme.onAcc,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: theme.mut,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [theme.acc, theme.acc2]),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Game Canvas Wrap
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: theme.line, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        GameCanvas(
                          key: _canvasKey,
                          game: game,
                          theme: theme,
                          showGrid: storage.data.grid,
                          onTapArrow: _handleTapArrow,
                          onFitBoard: () => _canvasKey.currentState?.fitToScreen(Size.zero),
                        ),
                        // Tip Overlay
                        if (_tipText.isNotEmpty)
                          Positioned(
                            top: 12,
                            left: 16,
                            right: 16,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: theme.acc,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _tipText,
                                  style: TextStyle(
                                    color: theme.onAcc,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        // Combo Popup
                        if (_comboText.isNotEmpty)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: theme.acc,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _comboText,
                                style: TextStyle(
                                  color: theme.onAcc,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom Action Bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRoundButton(
                    icon: Icons.undo_rounded,
                    badgeText: game.modeConfig.type == GameModeType.zen ? '∞' : '${game.undos}',
                    label: 'Undo',
                    enabled: game.undoStack.isNotEmpty && (game.undos > 0 || game.modeConfig.type == GameModeType.zen),
                    onTap: _undo,
                    theme: theme,
                  ),
                  _buildRoundButton(
                    icon: Icons.lightbulb_outline_rounded,
                    badgeText: game.modeConfig.type == GameModeType.zen ? '∞' : '${game.hints}',
                    label: 'Hint',
                    enabled: game.hints > 0 || game.modeConfig.type == GameModeType.zen,
                    onTap: _useHint,
                    theme: theme,
                  ),
                  _buildRoundButton(
                    icon: Icons.grid_on_rounded,
                    badgeText: null,
                    label: 'Grid',
                    isActive: storage.data.grid,
                    onTap: () {
                      setState(() {
                        storage.data.grid = !storage.data.grid;
                        storage.save();
                      });
                    },
                    theme: theme,
                  ),
                  _buildRoundButton(
                    icon: Icons.center_focus_strong_rounded,
                    badgeText: null,
                    label: 'Center',
                    onTap: () {
                      SoundService().playClick();
                      _canvasKey.currentState?.fitToScreen(MediaQuery.of(context).size);
                    },
                    theme: theme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (_isShaking) {
      return TweenAnimationBuilder<double>(
        key: UniqueKey(),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 250),
        builder: (context, val, child) {
          final offset = math.sin(val * math.pi * 4) * 8.0;
          return Transform.translate(
            offset: Offset(offset, 0),
            child: child,
          );
        },
        child: bodyWidget,
      );
    }

    return bodyWidget;
  }

  Widget _buildPill(
    IconData icon,
    String text,
    GameTheme theme, {
    bool isWarning = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isWarning ? theme.badColor : theme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isWarning ? theme.badColor : theme.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isWarning ? Colors.white : theme.acc),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: isWarning ? Colors.white : theme.fg,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundButton({
    required IconData icon,
    required String? badgeText,
    required String label,
    bool enabled = true,
    bool isActive = false,
    required VoidCallback onTap,
    required GameTheme theme,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(28),
              child: Opacity(
                opacity: enabled ? 1.0 : 0.4,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? theme.acc : theme.card,
                    border: Border.all(color: theme.line, width: 1.5),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: isActive ? theme.onAcc : theme.fg,
                  ),
                ),
              ),
            ),
            if (badgeText != null)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.acc,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: theme.bg1, width: 1.5),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: theme.onAcc,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: theme.fg.withOpacity(0.7),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
