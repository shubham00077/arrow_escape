import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onGoBack;

  const ProfileScreen({super.key, required this.onGoBack});

  @override
  Widget build(BuildContext context) {
    final storage = GameStorage();
    final theme = GameTheme.getById(storage.data.theme);

    final currentLevel = storage.data.level;
    final totalStars = storage.data.stars;
    final bestLevel = storage.data.best;
    final currentStreak = storage.data.daily['streak'] as int? ?? 0;
    final topStreak = storage.data.daily['top'] as int? ?? 0;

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
                    const SizedBox(width: 14),
                    Text(
                      'Player Profile',
                      style: TextStyle(
                        color: theme.fg,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Avatar Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: theme.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: theme.acc, width: 2),
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'images/Profile Shubham.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.person_rounded, size: 36, color: theme.acc);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Shubham',
                                    style: TextStyle(
                                      color: theme.fg,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Active Theme: ${theme.name}',
                                    style: TextStyle(
                                      color: theme.dim,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Stats Grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.3,
                        children: [
                          _buildStatCard('Current Level', '$currentLevel', Icons.near_me_rounded, theme),
                          _buildStatCard('Total Stars', '$totalStars ⭐', Icons.star_rounded, theme),
                          _buildStatCard('Best Level', '$bestLevel', Icons.emoji_events_rounded, theme),
                          _buildStatCard('Daily Streak', '$currentStreak days', Icons.local_fire_department_rounded, theme),
                          _buildStatCard('Best Streak', '$topStreak days', Icons.military_tech_rounded, theme),
                          _buildStatCard('Themes Unlocked', '${_countUnlockedThemes(totalStars)} / 6', Icons.palette_rounded, theme),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _countUnlockedThemes(int stars) {
    return GameTheme.themes.where((t) => stars >= t.needStars).length;
  }

  Widget _buildStatCard(String title, String value, IconData icon, GameTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: theme.dim,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: theme.acc, size: 20),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: theme.fg,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
