import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';

class VictoryDialog extends StatelessWidget {
  final int heartsLeft;
  final String formattedTime;
  final String note;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onMenu;

  const VictoryDialog({
    super.key,
    required this.heartsLeft,
    required this.formattedTime,
    required this.note,
    required this.onNextLevel,
    required this.onReplay,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);
    final coinsEarned = heartsLeft * 20;
    final xpEarned = heartsLeft * 50;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SizedBox(
        width: 360,
        child: Material(
          color: theme.card,
          borderRadius: BorderRadius.circular(26),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  heartsLeft == 3 ? 'PERFECT!' : 'LEVEL CLEAR!',
                  style: TextStyle(
                    color: theme.fg,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                // Animated Stars Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final hasStar = index < heartsLeft;
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + index * 200),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Icon(
                              Icons.star_rounded,
                              size: 46,
                              color: hasStar ? theme.acc2 : theme.fg.withOpacity(0.18),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                // Statistics Summary Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.mut,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.line),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildMiniStat('Time', formattedTime, theme),
                      _buildMiniStat('Coins', '+$coinsEarned', theme),
                      _buildMiniStat('XP', '+$xpEarned', theme),
                    ],
                  ),
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    note,
                    style: TextStyle(
                      color: theme.acc,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onNextLevel();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.acc,
                    foregroundColor: theme.onAcc,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Next Level',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onReplay();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.fg,
                          side: BorderSide(color: theme.line),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Replay', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onMenu();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.fg,
                          side: BorderSide(color: theme.line),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Menu', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, GameTheme theme) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: theme.dim, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: theme.fg,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
