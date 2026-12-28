import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';

class GameOverDialog extends StatelessWidget {
  final bool isWin;
  final int heartsLeft;
  final String formattedTime;
  final String note;
  final VoidCallback onPrimaryAction;
  final VoidCallback onMenuAction;

  const GameOverDialog({
    super.key,
    required this.isWin,
    required this.heartsLeft,
    required this.formattedTime,
    required this.note,
    required this.onPrimaryAction,
    required this.onMenuAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 360,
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              isWin
                  ? (heartsLeft == 3 ? 'Perfect!' : 'Level Clear!')
                  : 'Out of Hearts!',
              style: TextStyle(
                color: theme.fg,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (isWin)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final hasStar = index < heartsLeft;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Icon(
                      Icons.star_rounded,
                      size: 42,
                      color: hasStar ? theme.acc2 : theme.fg.withOpacity(0.2),
                    ),
                  );
                }),
              ),
            const SizedBox(height: 12),
            Text(
              isWin
                  ? 'Time: $formattedTime  |  $heartsLeft of 3 hearts left'
                  : 'This level is waiting for you. Try again!',
              style: TextStyle(
                color: theme.fg.withOpacity(0.85),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                note,
                style: TextStyle(
                  color: theme.acc,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onPrimaryAction();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.acc,
                foregroundColor: theme.onAcc,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                isWin ? 'Next Level' : 'Retry',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onMenuAction();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.fg,
                side: BorderSide(color: theme.line),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Main Menu',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
