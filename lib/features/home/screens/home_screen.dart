import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../../shared/widgets/banner_ad_widget.dart';
import '../../../ui/dialogs/game_mode_select_dialog.dart';
import '../../../ui/dialogs/how_to_play_dialog.dart';
import '../../../ui/dialogs/new_game_dialog.dart';
import '../../../ui/dialogs/settings_dialog.dart';
import '../../economy/dialogs/achievements_dialog.dart';
import '../../economy/dialogs/daily_reward_dialog.dart';
import '../../economy/dialogs/missions_dialog.dart';
import '../../economy/services/economy_service.dart';
import '../../gameplay/logic/game_controller.dart';

class HomeScreen extends StatefulWidget {
  final Function(String mode) onStartGame;
  final Function(String route) onNavigate;
  final VoidCallback onStateUpdated;

  const HomeScreen({
    super.key,
    required this.onStartGame,
    required this.onNavigate,
    required this.onStateUpdated,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bobController;

  @override
  void initState() {
    super.initState();
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = GameStorage();
    final economy = EconomyService();
    final theme = GameTheme.getById(storage.data.theme);

    final todayKey = GameController.getTodayKey();
    final yesterdayKey = GameController.getYesterdayKey();

    final dailyDone = storage.data.daily['day'] == todayKey;
    final streak = storage.data.daily['streak'] as int? ?? 0;
    final lastDay = storage.data.daily['day'] as int? ?? 0;

    String dailySub;
    if (dailyDone) {
      dailySub = 'Done today';
    } else if (streak > 0 && lastDay == yesterdayKey) {
      dailySub = 'Streak $streak';
    } else {
      dailySub = 'New puzzle';
    }

    final lockedThemes = GameTheme.themes
        .where((t) => t.needStars > storage.data.stars)
        .toList()
      ..sort((a, b) => a.needStars.compareTo(b.needStars));

    final unlockNotice = lockedThemes.isNotEmpty
        ? '${lockedThemes.first.needStars - storage.data.stars} more stars to unlock ${lockedThemes.first.name} theme'
        : 'All themes unlocked!';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.bg1, theme.bg2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Animated Logo
                          AnimatedBuilder(
                            animation: _bobController,
                            builder: (context, child) {
                              final val = _bobController.value;
                              final dy = -8.0 * math.sin(val * math.pi);
                              final rot = -0.07 * math.sin(val * math.pi);
                              return Transform.translate(
                                offset: Offset(0, dy),
                                child: Transform.rotate(
                                  angle: rot,
                                  child: child,
                                ),
                              );
                            },
                            child: Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                gradient: LinearGradient(
                                  colors: [theme.acc, theme.acc2],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 30,
                                    offset: Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.near_me_rounded,
                                size: 56,
                                color: theme.onAcc,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppConstants.appName,
                            style: TextStyle(
                              color: theme.fg,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'TAP · ESCAPE · RELAX',
                            style: TextStyle(
                              color: theme.fg.withOpacity(0.65),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(height: 18),
                          // Stats & Economy Chips
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildChip(Icons.monetization_on_rounded, '${storage.data.coins} C', theme, accent: theme.acc2),
                              _buildChip(Icons.near_me_outlined, 'Lvl ${storage.data.level}', theme),
                              _buildChip(Icons.star_rounded, '${storage.data.stars}', theme),
                              _buildChip(Icons.military_tech_rounded, '${economy.playerXpTitle}', theme),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Main Play Button
                          ElevatedButton(
                            onPressed: () {
                              SoundService().playClick();
                              widget.onStartGame('classic');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.acc,
                              foregroundColor: theme.onAcc,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 6,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_arrow_rounded, size: 28),
                                const SizedBox(width: 8),
                                Text(
                                  'Continue (Level ${storage.data.level})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Rewards & Missions Quick Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => DailyRewardDialog(
                                        onClaimed: () => setState(() {}),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.calendar_month_rounded, size: 18, color: theme.acc),
                                      const SizedBox(width: 6),
                                      const Text('7-Day Claim', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => MissionsDialog(
                                        onStateUpdated: () => setState(() {}),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.assignment_rounded, size: 18, color: theme.acc),
                                      const SizedBox(width: 6),
                                      const Text('Missions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => AchievementsDialog(
                                        onStateUpdated: () => setState(() {}),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.emoji_events_rounded, size: 18, color: theme.acc2),
                                      const SizedBox(width: 6),
                                      const Text('Trophies', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => GameModeSelectDialog(
                                        onSelectMode: (modeId) => widget.onStartGame(modeId),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.grid_view_rounded, size: 18),
                                      SizedBox(width: 6),
                                      Text('Game Modes', style: TextStyle(fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    widget.onStartGame('daily');
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.local_fire_department_rounded, size: 18, color: theme.acc2),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'Daily ($dailySub)',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => const HowToPlayDialog(),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: const Text('How to play', style: TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => SettingsDialog(
                                        onThemeChanged: () {
                                          setState(() {});
                                          widget.onStateUpdated();
                                        },
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () {
                              SoundService().playClick();
                              showDialog(
                                context: context,
                                builder: (_) => NewGameDialog(
                                  onConfirm: () {
                                    setState(() {
                                      storage.data.level = 1;
                                      storage.data.tips.clear();
                                      storage.save();
                                    });
                                    widget.onStartGame('classic');
                                  },
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: theme.card,
                              foregroundColor: theme.fg,
                              side: BorderSide(color: theme.line),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.refresh_rounded, size: 20),
                                SizedBox(width: 8),
                                Text('New Game', style: TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            unlockNotice,
                            style: TextStyle(
                              color: theme.fg.withOpacity(0.65),
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          // Powered by BlueCore Technologies Branding Footer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shield_rounded, size: 12, color: theme.acc),
                              const SizedBox(width: 4),
                              Text(
                                'Powered By BlueCore Technologies',
                                style: TextStyle(
                                  color: theme.fg.withOpacity(0.4),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const BannerAdWidget(),
              // Bottom Navigation Bar for Screens
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.card,
                  border: Border(top: BorderSide(color: theme.line)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavTab(Icons.format_list_bulleted_rounded, 'Levels', () => widget.onNavigate('levelSelect'), theme),
                    _buildNavTab(Icons.person_rounded, 'Profile', () => widget.onNavigate('profile'), theme),
                    _buildNavTab(Icons.shopping_bag_rounded, 'Shop', () => widget.onNavigate('shop'), theme),
                    _buildNavTab(Icons.inventory_2_rounded, 'Inventory', () => widget.onNavigate('inventory'), theme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab(IconData icon, String label, VoidCallback onTap, GameTheme theme) {
    return InkWell(
      onTap: () {
        SoundService().playClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: theme.acc, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: theme.fg, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String text, GameTheme theme, {Color? accent}) {
    final chipColor = accent ?? theme.acc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: chipColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: theme.fg,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
