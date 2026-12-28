import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../logic/game_controller.dart';
import '../models/arrow.dart';
import 'board_painter.dart';

class GameCanvas extends StatefulWidget {
  final GameController game;
  final GameTheme theme;
  final bool showGrid;
  final Function(int arrowId) onTapArrow;
  final VoidCallback onFitBoard;

  const GameCanvas({
    super.key,
    required this.game,
    required this.theme,
    required this.showGrid,
    required this.onTapArrow,
    required this.onFitBoard,
  });

  @override
  State<GameCanvas> createState() => GameCanvasState();
}

class GameCanvasState extends State<GameCanvas> with TickerProviderStateMixin {
  late AnimationController _loopController;
  late AnimationController _pulseController;

  Offset _viewOffset = Offset.zero;
  double _scale = 1.0;
  double _cellSize = 40.0;

  double _baseScale = 1.0;
  Offset _baseOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 100),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _loopController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void fitToScreen(Size size) {
    if (widget.game.width <= 0 || widget.game.height <= 0) return;
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final f = math.min((w - 24) / widget.game.width, (h - 24) / widget.game.height);
    _cellSize = math.max(22.0, math.min(72.0, f));
    _scale = math.max(0.4, math.min(1.0, f / _cellSize));
    _viewOffset = Offset(
      (w - widget.game.width * _cellSize * _scale) / 2.0,
      (h - widget.game.height * _cellSize * _scale) / 2.0,
    );
    setState(() {});
  }

  void _handleTapUp(TapUpDetails details, Size size) {
    final local = details.localPosition;
    final wx = (local.dx - _viewOffset.dx) / _scale / _cellSize;
    final wy = (local.dy - _viewOffset.dy) / _scale / _cellSize;

    final bestId = widget.game.pickAt(wx, wy);
    if (bestId >= 0) {
      widget.onTapArrow(bestId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (_viewOffset == Offset.zero && size.width > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            fitToScreen(size);
          });
        }

        Arrow? tutorialArrow;
        Offset? tutorialPos;
        if (widget.game.mode == 'level' &&
            widget.game.curLevel == 1 &&
            !widget.game.isOver) {
          for (final a in widget.game.arrows) {
            if (a.alive && widget.game.isArrowClear(a)) {
              tutorialArrow = a;
              final mid = a.pts[a.pts.length ~/ 2];
              tutorialPos = Offset(
                _viewOffset.dx + (mid.x + 0.5) * _cellSize * _scale,
                _viewOffset.dy + (mid.y + 0.5) * _cellSize * _scale,
              );
              break;
            }
          }
        }

        return GestureDetector(
          onScaleStart: (details) {
            _baseScale = _scale;
            _baseOffset = _viewOffset;
          },
          onScaleUpdate: (details) {
            setState(() {
              _scale = (_baseScale * details.scale).clamp(0.4, 4.0);
              _viewOffset = _baseOffset + details.focalPointDelta;
            });
          },
          onTapUp: (details) => _handleTapUp(details, size),
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _loopController,
                builder: (context, child) {
                  return CustomPaint(
                    size: size,
                    painter: BoardPainter(
                      game: widget.game,
                      theme: widget.theme,
                      showGrid: widget.showGrid,
                      scale: _scale,
                      viewOffset: _viewOffset,
                      cellSize: _cellSize,
                      now: DateTime.now().millisecondsSinceEpoch / 1000.0,
                    ),
                  );
                },
              ),
              if (tutorialPos != null && tutorialArrow != null)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulse = _pulseController.value;
                    return Stack(
                      children: [
                        Positioned(
                          left: tutorialPos!.dx - 32,
                          top: tutorialPos!.dy - 32,
                          child: IgnorePointer(
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: widget.theme.acc.withOpacity(1.0 - pulse * 0.5),
                                  width: 3 + pulse * 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: tutorialPos.dx - 12,
                          top: tutorialPos.dy + (pulse * 8),
                          child: IgnorePointer(
                            child: Icon(
                              Icons.touch_app,
                              color: widget.theme.acc,
                              size: 42,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
