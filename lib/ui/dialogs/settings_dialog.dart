import 'package:flutter/material.dart';
import '../../models/game_theme.dart';
import '../../services/game_storage.dart';
import '../../services/sound_service.dart';

class SettingsDialog extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const SettingsDialog({super.key, required this.onThemeChanged});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  final storage = GameStorage();

  @override
  Widget build(BuildContext context) {
    final currentTheme = GameTheme.getById(storage.data.theme);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 380,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: currentTheme.card,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: currentTheme.line, width: 1.5),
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
                Text(
                  'Settings',
                  style: TextStyle(
                    color: currentTheme.fg,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: currentTheme.fg),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSwitchRow('Sound effects', storage.data.sound, (val) {
              setState(() {
                storage.data.sound = val;
                storage.save();
                SoundService().playClick();
              });
            }, currentTheme),
            _buildSwitchRow('Music', storage.data.music, (val) {
              setState(() {
                storage.data.music = val;
                storage.save();
                SoundService().playClick();
              });
            }, currentTheme),
            _buildSwitchRow('Haptics', storage.data.haptic, (val) {
              setState(() {
                storage.data.haptic = val;
                storage.save();
                SoundService().playClick();
              });
            }, currentTheme),
            _buildSwitchRow('Grid lines', storage.data.grid, (val) {
              setState(() {
                storage.data.grid = val;
                storage.save();
                SoundService().playClick();
                widget.onThemeChanged();
              });
            }, currentTheme),
            const SizedBox(height: 16),
            Text(
              'THEMES',
              style: TextStyle(
                color: currentTheme.dim,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: GameTheme.themes.length,
                  itemBuilder: (context, index) {
                    final theme = GameTheme.themes[index];
                    final isLocked = storage.data.stars < theme.needStars;
                    final isSelected = storage.data.theme == theme.id;

                    return InkWell(
                      onTap: () {
                        if (isLocked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Earn ${theme.needStars - storage.data.stars} more stars to unlock ${theme.name}',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        setState(() {
                          storage.data.theme = theme.id;
                          storage.save();
                          widget.onThemeChanged();
                          SoundService().playClick();
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: currentTheme.mut,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.acc : currentTheme.line,
                            width: isSelected ? 2.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 32,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  colors: [theme.bg1, theme.bg2, theme.acc],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: isLocked
                                  ? const Center(
                                      child: Icon(Icons.lock, size: 16, color: Colors.white),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              theme.name,
                              style: TextStyle(
                                color: currentTheme.fg,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (isLocked)
                              Text(
                                '${theme.needStars} ⭐',
                                style: TextStyle(
                                  color: currentTheme.dim,
                                  fontSize: 10,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
    GameTheme theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.fg,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: theme.acc,
            activeTrackColor: theme.acc.withOpacity(0.4),
          ),
        ],
      ),
    );
  }
}
