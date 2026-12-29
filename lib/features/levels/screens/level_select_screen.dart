import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../gameplay/models/board_config.dart';
import '../../gameplay/models/board_shapes.dart';

class LevelSelectScreen extends StatefulWidget {
  final Function(int level) onSelectLevel;
  final VoidCallback onGoBack;

  const LevelSelectScreen({
    super.key,
    required this.onSelectLevel,
    required this.onGoBack,
  });

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late LevelDifficulty _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    final unlocked = GameStorage().data.unlockedLevel;
    _selectedDifficulty = LevelConfig.difficultyForLevel(unlocked);
  }

  List<int> _levelsForDifficulty(LevelDifficulty diff) {
    switch (diff) {
      case LevelDifficulty.easy:
        return List.generate(50, (i) => i + 1); // 1 - 50
      case LevelDifficulty.medium:
        return List.generate(50, (i) => i + 51); // 51 - 100
      case LevelDifficulty.hard:
        // Unlimited levels: always extends ahead of unlockedLevel
        final unlocked = GameStorage().data.unlockedLevel;
        final hardCount = unlocked >= AppConstants.totalInitialLevels
            ? (unlocked - 100) + 30
            : 50; // 101 - 150+ (Unlimited)
        return List.generate(hardCount, (i) => i + 101);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = GameStorage().data;
    final palette = AppPalette.of(data.darkMode);
    final s = AppStrings(data.language);
    final unlockedLevel = data.unlockedLevel;
    final levels = _levelsForDifficulty(_selectedDifficulty);

    return Scaffold(
      backgroundColor: palette.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            SoundService().playClick();
            widget.onGoBack();
          },
        ),
        title: Text(
          s.selectLevel,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.yellowArrow, size: 22),
                const SizedBox(width: 4),
                Text(
                  '${data.totalStars}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Difficulty Tabs: Easy, Medium, Hard (Unlimited)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  _buildDiffTab(LevelDifficulty.easy, s.easy, palette),
                  _buildDiffTab(LevelDifficulty.medium, s.medium, palette),
                  _buildDiffTab(LevelDifficulty.hard, '${s.hard} ∞', palette),
                ],
              ),
            ),
          ),
          // 3-Column Level Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.90,
              ),
              itemCount: levels.length,
              itemBuilder: (context, index) {
                final lvl = levels[index];
                final isUnlocked = lvl <= unlockedLevel;
                final isCurrent = lvl == unlockedLevel;
                final earnedStars = data.levelStars[lvl] ?? 0;
                final shape = BoardShape.getForLevel(lvl);
                final shapeLabel = s.isHindi ? shape.hindiName : shape.name;

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isUnlocked
                        ? () {
                            SoundService().playClick();
                            widget.onSelectLevel(lvl);
                          }
                        : null,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isCurrent
                            ? const LinearGradient(
                                colors: [AppColors.primaryPurple, AppColors.secondaryPurple],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isCurrent
                            ? null
                            : (isUnlocked ? palette.surface : palette.lockedBg),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isCurrent ? AppColors.primaryPurple : palette.border,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isCurrent
                                ? AppColors.primaryPurple.withValues(alpha: 0.30)
                                : Colors.black.withValues(alpha: palette.isDark ? 0.2 : 0.05),
                            blurRadius: isCurrent ? 14 : 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!isUnlocked) ...[
                            Icon(
                              Icons.lock_rounded,
                              color: palette.textSecondary.withValues(alpha: 0.65),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$lvl',
                              style: TextStyle(
                                color: palette.textSecondary.withValues(alpha: 0.65),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ] else ...[
                            Text(
                              '$lvl',
                              style: TextStyle(
                                color: isCurrent ? Colors.white : palette.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              shapeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isCurrent
                                    ? Colors.white.withValues(alpha: 0.85)
                                    : palette.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (starIdx) {
                                final filled = starIdx < earnedStars;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 15,
                                    color: filled
                                        ? AppColors.yellowArrow
                                        : (isCurrent
                                            ? Colors.white.withValues(alpha: 0.35)
                                            : palette.textSecondary.withValues(alpha: 0.3)),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiffTab(LevelDifficulty diff, String label, AppPalette palette) {
    final isSelected = _selectedDifficulty == diff;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          SoundService().playClick();
          setState(() => _selectedDifficulty = diff);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : palette.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}
