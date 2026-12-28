import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';

class HowToPlayDialog extends StatelessWidget {
  const HowToPlayDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 380,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: theme.line, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'How to play',
              style: TextStyle(
                color: theme.fg,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            _buildGuideItem(
              Icons.navigation_rounded,
              'Tap an arrow whose path ahead is clear and it flies off the board. Clear them all to win.',
              theme,
            ),
            _buildGuideItem(
              Icons.favorite,
              'Tap a blocked arrow and you lose a heart. You have 3 hearts per level.',
              theme,
            ),
            _buildGuideItem(
              Icons.lightbulb_outline,
              'Hints show a free arrow. Undo brings the last one back.',
              theme,
            ),
            _buildGuideItem(
              Icons.star_rounded,
              'Finish with more hearts left to earn up to 3 stars. Stars unlock new themes.',
              theme,
            ),
            _buildGuideItem(
              Icons.local_fire_department,
              'Play the Daily Challenge every day to build your streak.',
              theme,
            ),
            _buildGuideItem(
              Icons.zoom_in_map,
              'Drag to pan, pinch to zoom. Tap Center to reset board camera.',
              theme,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.acc,
                foregroundColor: theme.onAcc,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Got it!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(IconData icon, String text, GameTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.acc, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: theme.fg.withOpacity(0.9),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
