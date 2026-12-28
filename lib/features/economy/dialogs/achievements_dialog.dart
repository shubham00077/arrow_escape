import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../services/economy_service.dart';

class AchievementsDialog extends StatefulWidget {
  final VoidCallback onStateUpdated;

  const AchievementsDialog({super.key, required this.onStateUpdated});

  @override
  State<AchievementsDialog> createState() => _AchievementsDialogState();
}

class _AchievementsDialogState extends State<AchievementsDialog> {
  final economy = EconomyService();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);
    final trophies = economy.getAchievements();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(20),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.emoji_events_rounded, color: theme.acc, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      'Achievements',
                      style: TextStyle(
                        color: theme.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: theme.fg),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: trophies.map((t) {
                    final isReadyToClaim = t.isUnlocked && !t.isClaimed;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.mut,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: t.isUnlocked ? theme.acc.withOpacity(0.2) : theme.card,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                t.icon,
                                color: t.isUnlocked ? theme.acc2 : theme.dim,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.title,
                                    style: TextStyle(
                                      color: theme.fg,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    t.description,
                                    style: TextStyle(color: theme.dim, fontSize: 11),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${t.currentCount}/${t.targetCount} · +${t.rewardCoins} Coins',
                                    style: TextStyle(
                                      color: theme.acc,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isReadyToClaim)
                              ElevatedButton(
                                onPressed: () {
                                  SoundService().playClick();
                                  economy.claimAchievementReward(t.id);
                                  setState(() {});
                                  widget.onStateUpdated();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.acc,
                                  foregroundColor: theme.onAcc,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text('Claim', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              )
                            else if (t.isClaimed)
                              Icon(Icons.check_circle_rounded, color: theme.acc, size: 22),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
