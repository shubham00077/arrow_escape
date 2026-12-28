import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../services/economy_service.dart';

class MissionsDialog extends StatefulWidget {
  final VoidCallback onStateUpdated;

  const MissionsDialog({super.key, required this.onStateUpdated});

  @override
  State<MissionsDialog> createState() => _MissionsDialogState();
}

class _MissionsDialogState extends State<MissionsDialog> {
  final economy = EconomyService();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);
    final missions = economy.getMissions();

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
                    Icon(Icons.assignment_rounded, color: theme.acc, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      'Daily Missions',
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
            const SizedBox(height: 14),
            Column(
              children: missions.map((m) {
                final isReadyToClaim = m.isCompleted && !m.isClaimed;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.mut,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              m.title,
                              style: TextStyle(
                                color: theme.fg,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '+${m.rewardCoins} Coins',
                              style: TextStyle(
                                color: theme.acc2,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.description,
                          style: TextStyle(color: theme.dim, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (m.currentCount / m.targetCount).clamp(0.0, 1.0),
                                  backgroundColor: theme.card,
                                  valueColor: AlwaysStoppedAnimation<Color>(theme.acc),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${m.currentCount}/${m.targetCount}',
                              style: TextStyle(
                                color: theme.fg,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (isReadyToClaim) ...[
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              SoundService().playClick();
                              economy.claimMissionReward(m.id);
                              setState(() {});
                              widget.onStateUpdated();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.acc,
                              foregroundColor: theme.onAcc,
                              minimumSize: const Size.fromHeight(36),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Claim Reward!', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
