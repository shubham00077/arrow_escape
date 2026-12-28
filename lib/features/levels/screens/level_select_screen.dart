import 'package:flutter/material.dart';
import '../../gameplay/models/board_config.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../../shared/widgets/banner_ad_widget.dart';

class LevelSelectScreen extends StatelessWidget {
  final Function(int level) onSelectLevel;
  final VoidCallback onGoBack;

  const LevelSelectScreen({
    super.key,
    required this.onSelectLevel,
    required this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    final storage = GameStorage();
    final theme = GameTheme.getById(storage.data.theme);
    final unlockedLvl = storage.data.level;
    final totalLevelsCount = unlockedLvl > 88 ? unlockedLvl + 12 : 100;

    return Scaffold(
      body: Container(
        color: theme.bg1,
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onGoBack,
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.fg),
                      style: IconButton.styleFrom(
                        backgroundColor: theme.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: theme.line),
                        ),
                      ),
                    ),
                    Text(
                      'Select Level',
                      style: TextStyle(
                        color: theme.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 18, color: theme.acc2),
                          const SizedBox(width: 4),
                          Text(
                            '${storage.data.stars}',
                            style: TextStyle(
                              color: theme.fg,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Level Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: totalLevelsCount,
                  itemBuilder: (context, index) {
                    final levelNum = index + 1;
                    final isUnlocked = levelNum <= unlockedLvl;
                    final isCurrent = levelNum == unlockedLvl;
                    final tierName = LevelConfig.getDifficultyTierName(levelNum);

                    return InkWell(
                      onTap: isUnlocked
                          ? () {
                              SoundService().playClick();
                              onSelectLevel(levelNum);
                            }
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? theme.acc.withOpacity(0.2)
                              : (isUnlocked ? theme.card : theme.mut.withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCurrent
                                ? theme.acc
                                : (isUnlocked ? theme.line : theme.line.withOpacity(0.3)),
                            width: isCurrent ? 2.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isUnlocked)
                              Icon(Icons.lock_rounded, size: 22, color: theme.dim)
                            else
                              Text(
                                '$levelNum',
                                style: TextStyle(
                                  color: isCurrent ? theme.acc : theme.fg,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              tierName,
                              style: TextStyle(
                                color: isUnlocked ? theme.dim : theme.dim.withOpacity(0.4),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isUnlocked && levelNum < unlockedLvl) ...[
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(3, (sIdx) {
                                  return Icon(
                                    Icons.star_rounded,
                                    size: 10,
                                    color: theme.acc2,
                                  );
                                }),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
