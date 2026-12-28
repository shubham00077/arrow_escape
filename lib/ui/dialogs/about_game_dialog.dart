import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';
import '../../services/sound_service.dart';

class AboutGameDialog extends StatelessWidget {
  const AboutGameDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SizedBox(
        width: 380,
        child: Material(
          color: theme.card,
          borderRadius: BorderRadius.circular(26),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'About Game',
                      style: TextStyle(
                        color: theme.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: theme.fg),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Developer Photo Card (Shubham's Profile Photo)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.mut,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.acc, width: 2),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'images/Profile Shubham.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.face_rounded, size: 34, color: theme.acc);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shubham',
                              style: TextStyle(
                                color: theme.fg,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Lead Game Developer',
                              style: TextStyle(color: theme.dim, fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Instagram: @code_with_shubham_07',
                              style: TextStyle(color: theme.acc, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Company Details Card (BlueCore Tech Logo)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.mut,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(
                          'images/bluecore tech.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.shield_rounded, color: theme.acc, size: 28);
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BlueCore Technologies',
                              style: TextStyle(
                                color: theme.fg,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Innovation · Creativity · Technology',
                              style: TextStyle(color: theme.dim, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Arrow Escape is an addicting directional logic puzzle game featuring 7 game modes, procedural shape puzzles, and customizable themes.',
                  style: TextStyle(color: theme.fg.withOpacity(0.8), fontSize: 12.5, height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    SoundService().playClick();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening Instagram @code_with_shubham_07...')),
                    );
                  },
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Follow on Instagram', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.acc,
                    foregroundColor: theme.onAcc,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
