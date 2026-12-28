import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../models/economy_data.dart';
import '../services/economy_service.dart';

class DailyRewardDialog extends StatefulWidget {
  final VoidCallback onClaimed;

  const DailyRewardDialog({super.key, required this.onClaimed});

  @override
  State<DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends State<DailyRewardDialog> {
  final economy = EconomyService();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);
    final canClaim = economy.isDailyRewardClaimable;
    final currentDay = GameStorage().data.currentClaimCycleDay;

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
                    Icon(Icons.calendar_month_rounded, color: theme.acc, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      '7-Day Rewards',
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
            // 7-Day Rewards Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemCount: 7,
              itemBuilder: (context, index) {
                final dayItem = DailyRewardItem.cycle7Days[index];
                final isToday = dayItem.dayNumber == currentDay;
                final isPast = dayItem.dayNumber < currentDay || (!canClaim && isToday);

                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isToday
                        ? theme.acc.withOpacity(0.2)
                        : (isPast ? theme.mut.withOpacity(0.5) : theme.card),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isToday ? theme.acc : theme.line,
                      width: isToday ? 2.0 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Day ${dayItem.dayNumber}',
                        style: TextStyle(
                          color: isToday ? theme.acc : theme.dim,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        dayItem.dayNumber == 7 ? Icons.stars_rounded : Icons.monetization_on_rounded,
                        color: isToday ? theme.acc2 : (isPast ? theme.dim : theme.acc),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dayItem.rewardCoins} C',
                        style: TextStyle(
                          color: theme.fg,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isPast)
                        Icon(Icons.check_circle_rounded, size: 14, color: theme.acc)
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: canClaim
                  ? () {
                      SoundService().playClick();
                      economy.claimDailyReward();
                      widget.onClaimed();
                      Navigator.of(context).pop();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.acc,
                foregroundColor: theme.onAcc,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                canClaim ? 'Claim Today\'s Reward!' : 'Claimed Today (Come back tomorrow)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
