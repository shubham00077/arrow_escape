import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/game_theme.dart';
import '../../../services/ads_service.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../../shared/widgets/banner_ad_widget.dart';
import '../../../ui/dialogs/about_game_dialog.dart';
import '../../../ui/dialogs/game_mode_select_dialog.dart';
import '../../../ui/dialogs/help_dialog.dart';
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

    final isSunday = DateTime.now().weekday == DateTime.sunday;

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
              // Material 3 Top Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Left: Cartoon Boy Face Avatar + Coins Pill
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            SoundService().playClick();
                            widget.onNavigate('profile');
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [theme.acc, theme.acc2]),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.acc.withOpacity(0.3),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'images/Profile Shubham.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(Icons.face_rounded, color: theme.onAcc, size: 28);
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () {
                            SoundService().playClick();
                            widget.onNavigate('shop');
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: theme.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: theme.line),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.monetization_on_rounded, size: 18, color: theme.acc2),
                                const SizedBox(width: 6),
                                Text(
                                  '${storage.data.coins} C',
                                  style: TextStyle(
                                    color: theme.fg,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Top Right: Settings Gear Icon Button
                    IconButton(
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
                      icon: Icon(Icons.settings_rounded, color: theme.fg, size: 24),
                      style: IconButton.styleFrom(
                        backgroundColor: theme.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: theme.line),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Center Section: App Logo + Name + Tagline
                          AnimatedBuilder(
                            animation: _bobController,
                            builder: (context, child) {
                              final val = _bobController.value;
                              final dy = -6.0 * math.sin(val * math.pi);
                              return Transform.translate(
                                offset: Offset(0, dy),
                                child: child,
                              );
                            },
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: theme.acc, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.acc.withOpacity(0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  'images/Favicon Icon.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.near_me_rounded, size: 48, color: theme.onAcc);
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppConstants.appName,
                            style: TextStyle(
                              color: theme.fg,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'TAP · ESCAPE · RELAX',
                            style: TextStyle(
                              color: theme.fg.withOpacity(0.65),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // 2 Big Hero Cards: Daily Challenges & Sunday Tournaments
                          Row(
                            children: [
                              // Hero Card 1: Daily Challenges
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    SoundService().playClick();
                                    widget.onStartGame('daily');
                                  },
                                  borderRadius: BorderRadius.circular(22),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: theme.card,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(color: theme.acc, width: 1.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: theme.acc.withOpacity(0.15),
                                          blurRadius: 16,
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: theme.acc.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(Icons.local_fire_department_rounded, color: theme.acc, size: 28),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Daily Challenge',
                                          style: TextStyle(
                                            color: theme.fg,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          dailySub,
                                          style: TextStyle(
                                            color: theme.dim,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Hero Card 2: Sunday Tournaments
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    SoundService().playClick();
                                    widget.onStartGame('endless');
                                  },
                                  borderRadius: BorderRadius.circular(22),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: theme.card,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(color: theme.acc2, width: 1.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: theme.acc2.withOpacity(0.15),
                                          blurRadius: 16,
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: theme.acc2.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(Icons.emoji_events_rounded, color: theme.acc2, size: 28),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Tournaments',
                                          style: TextStyle(
                                            color: theme.fg,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isSunday ? 'Live Today!' : 'Sunday Event',
                                          style: TextStyle(
                                            color: isSunday ? theme.acc2 : theme.dim,
                                            fontSize: 11,
                                            fontWeight: isSunday ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Continue Play Button
                          ElevatedButton(
                            onPressed: () {
                              SoundService().playClick();
                              widget.onStartGame('classic');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.acc,
                              foregroundColor: theme.onAcc,
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_arrow_rounded, size: 26),
                                const SizedBox(width: 8),
                                Text(
                                  'Play Level ${storage.data.level}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Watch Ad for Free Coins Button
                          ElevatedButton.icon(
                            onPressed: () {
                              SoundService().playClick();
                              AdsService().showRewardedAd(
                                context: context,
                                onCompleted: (granted) {
                                  if (granted) {
                                    economy.addCoins(100);
                                    setState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Rewarded Ad Completed! +100 Gold Coins Added!')),
                                    );
                                  }
                                },
                              );
                            },
                            icon: const Icon(Icons.video_camera_back_rounded, size: 20),
                            label: const Text('Watch Ad (+100 Coins)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.acc2,
                              foregroundColor: theme.onAcc,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Rewards & Missions Row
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
                                  child: const Text('7-Day Claim', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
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
                                  child: const Text('Missions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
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
                                  child: const Text('Trophies', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Help & About Game Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => const HelpDialog(),
                                    );
                                  },
                                  icon: const Icon(Icons.help_outline_rounded, size: 16),
                                  label: const Text('Help', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    SoundService().playClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => const AboutGameDialog(),
                                    );
                                  },
                                  icon: const Icon(Icons.info_outline_rounded, size: 16),
                                  label: const Text('About Game', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: theme.card,
                                    foregroundColor: theme.fg,
                                    side: BorderSide(color: theme.line),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Powered by BlueCore Technologies Footer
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
}
