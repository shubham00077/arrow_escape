import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/game_controller.dart';
import 'board_painter.dart';

class GameCanvas extends StatefulWidget {
  final GameController game;
  final AppPalette palette;
  final Function(int arrowId) onTapArrow;

  const GameCanvas({
    super.key,
    required this.game,
    required this.palette,
    required this.onTapArrow,
  });

  @override
  State<GameCanvas> createState() => GameCanvasState();
}

class GameCanvasState extends State<GameCanvas> with SingleTickerProviderStateMixin {
  late AnimationController _loopController;

  Offset _viewOffset = Offset.zero;
  double _scale = 1.0;
  double _cellSize = 20.0;
  Size _lastSize = Size.zero;

  double _baseScale = 1.0;
  Offset _baseOffset = Offset.zero;
  Offset _baseFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant GameCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.game.curLevel != widget.game.curLevel ||
        oldWidget.game.width != widget.game.width ||
        oldWidget.game.height != widget.game.height) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lastSize != Size.zero) {
          fitToScreen(_lastSize);
        }
      });
    }
  }

  @override
  void dispose() {
    _loopController.dispose();
    super.dispose();
  }

  void fitToScreen([Size? size]) {
    final target = size ?? _lastSize;
    if (target.width <= 0 || target.height <= 0) return;
    if (widget.game.width <= 0 || widget.game.height <= 0) return;

    final fitCell = math.min(
      (target.width - 18) / widget.game.width,
      (target.height - 18) / widget.game.height,
    );
    _cellSize = math.max(8.0, math.min(36.0, fitCell));
    _scale = 1.0;
    _viewOffset = Offset(
      (target.width - widget.game.width * _cellSize) / 2.0,
      (target.height - widget.game.height * _cellSize) / 2.0,
    );
    if (mounted) setState(() {});
  }

  void _handleTapUp(TapUpDetails details) {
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
        if (_lastSize != size && size.width > 0) {
          _lastSize = size;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) fitToScreen(size);
          });
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) {
            _baseScale = _scale;
            _baseOffset = _viewOffset;
            _baseFocal = details.localFocalPoint;
          },
          onScaleUpdate: (details) {
            setState(() {
              final nextScale = (_baseScale * details.scale).clamp(0.7, 3.8);
              final ratio = nextScale / _baseScale;
              final focalDelta = details.localFocalPoint - _baseFocal;
              _scale = nextScale;
              _viewOffset = details.localFocalPoint -
                  (_baseFocal - _baseOffset) * ratio +
                  focalDelta * 0.15;
            });
          },
          onTapUp: _handleTapUp,
          onDoubleTap: () => fitToScreen(size),
          child: AnimatedBuilder(
            animation: _loopController,
            builder: (context, _) {
              return CustomPaint(
                size: size,
                painter: BoardPainter(
                  game: widget.game,
                  palette: widget.palette,
                  scale: _scale,
                  viewOffset: _viewOffset,
                  cellSize: _cellSize,
                  now: DateTime.now().millisecondsSinceEpoch / 1000.0,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
