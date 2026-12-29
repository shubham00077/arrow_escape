import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';
import '../../splash/widgets/arrow_app_icon.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onPlay;
  final VoidCallback onLevels;
  final VoidCallback onSettings;
  final VoidCallback onAbout;

  const HomeScreen({
    super.key,
    required this.onPlay,
    required this.onLevels,
    required this.onSettings,
    required this.onAbout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isExitDialogOpen = false;

  Future<void> _confirmExit(BuildContext context, AppStrings s, AppPalette palette) async {
    if (_isExitDialogOpen) return;
    _isExitDialogOpen = true;
    SoundService().playClick();

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            s.exitTitle,
            style: TextStyle(color: palette.textPrimary, fontWeight: FontWeight.w800),
          ),
          content: Text(
            s.exitMessage,
            style: TextStyle(color: palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancel, style: TextStyle(color: palette.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(s.exit, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );

    _isExitDialogOpen = false;
    if (shouldExit == true) {
      await GameStorage().save();
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = GameStorage().data;
    final palette = AppPalette.of(data.darkMode);
    final s = AppStrings(data.language);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmExit(context, s, palette);
        }
      },
      child: Scaffold(
        backgroundColor: palette.scaffoldBg,
        body: Stack(
          children: [
            // Soft subtle lavender/purple decorative shapes matching reference
            Positioned(
              top: -80,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryPurple.withValues(alpha: data.darkMode ? 0.14 : 0.10),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              right: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryPurple.withValues(alpha: data.darkMode ? 0.16 : 0.08),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Top Area: Settings Icon in Upper-Right Corner
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () {
                            SoundService().playClick();
                            widget.onSettings();
                          },
                          icon: Icon(
                            Icons.settings_rounded,
                            color: palette.textPrimary,
                            size: 28,
                          ),
                          tooltip: s.settings,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const ArrowAppIconWidget(size: 98),
                              const SizedBox(height: 18),
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    height: 1.08,
                                    letterSpacing: -0.6,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '${s.arrowWord}\n',
                                      style: TextStyle(color: palette.textPrimary),
                                    ),
                                    TextSpan(
                                      text: s.puzzleWord,
                                      style: const TextStyle(color: AppColors.yellowArrow),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.tagline,
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 28),
                              // Main Play Button (Purple gradient, full-width rounded)
                              Container(
                                width: double.infinity,
                                height: 58,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.primaryPurple, AppColors.secondaryPurple],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(29),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryPurple.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 7),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(29),
                                    onTap: () {
                                      SoundService().playClick();
                                      widget.onPlay();
                                    },
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                                        const SizedBox(width: 8),
                                        Text(
                                          s.play,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Menu Buttons: Levels, Settings, About, Exit
                              _buildMenuButton(
                                palette: palette,
                                icon: Icons.bar_chart_rounded,
                                iconColor: palette.textPrimary,
                                label: s.levels,
                                onTap: () {
                                  SoundService().playClick();
                                  widget.onLevels();
                                },
                              ),
                              const SizedBox(height: 11),
                              _buildMenuButton(
                                palette: palette,
                                icon: Icons.settings_rounded,
                                iconColor: palette.textPrimary,
                                label: s.settings,
                                onTap: () {
                                  SoundService().playClick();
                                  widget.onSettings();
                                },
                              ),
                              const SizedBox(height: 11),
                              _buildMenuButton(
                                palette: palette,
                                icon: Icons.info_rounded,
                                iconColor: palette.textPrimary,
                                label: s.about,
                                onTap: () {
                                  SoundService().playClick();
                                  widget.onAbout();
                                },
                              ),
                              const SizedBox(height: 11),
                              _buildMenuButton(
                                palette: palette,
                                icon: Icons.exit_to_app_rounded,
                                iconColor: AppColors.error,
                                label: s.exit,
                                onTap: () => _confirmExit(context, s, palette),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required AppPalette palette,
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.22 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 21),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
