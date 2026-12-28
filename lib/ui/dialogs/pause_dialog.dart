import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';
import '../../services/sound_service.dart';

class PauseDialog extends StatefulWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const PauseDialog({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
  });

  @override
  State<PauseDialog> createState() => _PauseDialogState();
}

class _PauseDialogState extends State<PauseDialog> {
  final storage = GameStorage();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(storage.data.theme);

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pause_circle_filled_rounded, color: theme.acc, size: 32),
                const SizedBox(width: 8),
                Text(
                  'Paused',
                  style: TextStyle(
                    color: theme.fg,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Quick Toggles Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickToggle(
                  icon: storage.data.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  label: 'Sound',
                  isActive: storage.data.sound,
                  onTap: () {
                    setState(() {
                      storage.data.sound = !storage.data.sound;
                      storage.save();
                      SoundService().playClick();
                    });
                  },
                  theme: theme,
                ),
                _buildQuickToggle(
                  icon: storage.data.haptic ? Icons.vibration_rounded : Icons.smartphone_rounded,
                  label: 'Haptics',
                  isActive: storage.data.haptic,
                  onTap: () {
                    setState(() {
                      storage.data.haptic = !storage.data.haptic;
                      storage.save();
                      SoundService().playClick();
                    });
                  },
                  theme: theme,
                ),
                _buildQuickToggle(
                  icon: Icons.grid_on_rounded,
                  label: 'Grid',
                  isActive: storage.data.grid,
                  onTap: () {
                    setState(() {
                      storage.data.grid = !storage.data.grid;
                      storage.save();
                      SoundService().playClick();
                    });
                  },
                  theme: theme,
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onResume();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.acc,
                foregroundColor: theme.onAcc,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Resume',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onRestart();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.fg,
                side: BorderSide(color: theme.line),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Restart Level',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onMenu();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.fg,
                side: BorderSide(color: theme.line),
                padding: const EdgeInsets.symmetric(vertical: 14),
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

  Widget _buildQuickToggle({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required GameTheme theme,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive ? theme.acc : theme.mut,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.line),
            ),
            child: Icon(
              icon,
              color: isActive ? theme.onAcc : theme.fg,
              size: 22,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: theme.dim, fontSize: 11),
        ),
      ],
    );
  }
}
