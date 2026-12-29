import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/notification_service.dart';
import '../../../services/sound_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onGoBack;
  final VoidCallback onPreferencesChanged;

  const SettingsScreen({
    super.key,
    required this.onGoBack,
    required this.onPreferencesChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final storage = GameStorage();

  void _showInfoSheet(String title, String body, AppPalette palette) {
    SoundService().playClick();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          title,
          style: TextStyle(color: palette.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Text(
            body,
            style: TextStyle(color: palette.textSecondary, height: 1.45, fontSize: 13.5),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = storage.data;
    final palette = AppPalette.of(data.darkMode);
    final s = AppStrings(data.language);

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
          s.settings,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _buildSectionTitle(s.gameSettings, palette),
          const SizedBox(height: 8),
          _buildCard(
            palette,
            Column(
              children: [
                _buildSwitchTile(
                  palette: palette,
                  icon: Icons.music_note_rounded,
                  title: s.music,
                  value: data.music,
                  onChanged: (val) {
                    setState(() => data.music = val);
                    storage.save();
                    SoundService().playClick();
                    SoundService().updateMusicState();
                  },
                ),
                Divider(height: 1, color: palette.border),
                _buildSwitchTile(
                  palette: palette,
                  icon: Icons.volume_up_rounded,
                  title: s.soundEffects,
                  value: data.sound,
                  onChanged: (val) {
                    setState(() => data.sound = val);
                    storage.save();
                    SoundService().playClick();
                  },
                ),
                Divider(height: 1, color: palette.border),
                _buildSwitchTile(
                  palette: palette,
                  icon: Icons.vibration_rounded,
                  title: s.vibration,
                  value: data.haptic,
                  onChanged: (val) {
                    setState(() => data.haptic = val);
                    storage.save();
                    SoundService().playClick();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle(s.display, palette),
          const SizedBox(height: 8),
          _buildCard(
            palette,
            Column(
              children: [
                _buildSwitchTile(
                  palette: palette,
                  icon: Icons.dark_mode_rounded,
                  title: s.darkMode,
                  value: data.darkMode,
                  onChanged: (val) {
                    setState(() => data.darkMode = val);
                    storage.save();
                    SoundService().playClick();
                    widget.onPreferencesChanged();
                  },
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(Icons.language_rounded, color: palette.textPrimary),
                  title: Text(
                    s.language,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  trailing: DropdownButton<String>(
                    value: data.language,
                    underline: const SizedBox.shrink(),
                    dropdownColor: palette.surface,
                    style: TextStyle(
                      color: AppColors.primaryPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => data.language = val);
                      storage.save();
                      SoundService().playClick();
                      widget.onPreferencesChanged();
                    },
                  ),
                ),
                Divider(height: 1, color: palette.border),
                _buildSwitchTile(
                  palette: palette,
                  icon: Icons.notifications_active_rounded,
                  title: s.notifications,
                  value: data.notificationsEnabled,
                  onChanged: (val) async {
                    setState(() => data.notificationsEnabled = val);
                    storage.save();
                    SoundService().playClick();
                    if (val) {
                      await NotificationService().requestPermissionIfNeeded();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle(s.others, palette),
          const SizedBox(height: 8),
          _buildCard(
            palette,
            Column(
              children: [
                _buildActionTile(
                  palette: palette,
                  icon: Icons.star_rounded,
                  title: s.rateUs,
                  onTap: () {
                    SoundService().playClick();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.rateUsMsg)),
                    );
                  },
                ),
                Divider(height: 1, color: palette.border),
                _buildActionTile(
                  palette: palette,
                  icon: Icons.share_rounded,
                  title: s.shareApp,
                  onTap: () {
                    SoundService().playClick();
                    Clipboard.setData(
                      const ClipboardData(
                        text: '${AppConstants.appName} - ${AppConstants.tagline}',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.shareAppMsg)),
                    );
                  },
                ),
                Divider(height: 1, color: palette.border),
                _buildActionTile(
                  palette: palette,
                  icon: Icons.privacy_tip_rounded,
                  title: s.privacyPolicy,
                  onTap: () => _showInfoSheet(
                    s.privacyPolicy,
                    'Arrow Puzzle by ${AppConstants.companyName} stores game progress and preferences locally on your device for offline play. Optional advertisements use Google Mobile Ads SDK subject to platform consent rules. No personal registration is required.',
                    palette,
                  ),
                ),
                Divider(height: 1, color: palette.border),
                _buildActionTile(
                  palette: palette,
                  icon: Icons.description_rounded,
                  title: s.termsAndConditions,
                  onTap: () => _showInfoSheet(
                    s.termsAndConditions,
                    'Arrow Puzzle (${AppConstants.appVersion}) is provided by ${AppConstants.companyName}. For support or inquiries contact ${AppConstants.contactEmail}.',
                    palette,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, AppPalette palette) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: palette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildCard(AppPalette palette, Widget child) {
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildSwitchTile({
    required AppPalette palette,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: palette.textPrimary),
      title: Text(
        title,
        style: TextStyle(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      value: value,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.primaryPurple,
      onChanged: onChanged,
    );
  }

  Widget _buildActionTile({
    required AppPalette palette,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: palette.textPrimary),
      title: Text(
        title,
        style: TextStyle(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
      onTap: onTap,
    );
  }
}
