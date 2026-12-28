import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';
import '../../../services/sound_service.dart';

class InventoryScreen extends StatefulWidget {
  final VoidCallback onGoBack;

  const InventoryScreen({super.key, required this.onGoBack});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final storage = GameStorage();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(storage.data.theme);
    final unlockedThemes = GameTheme.themes.where((t) {
      return storage.data.unlockedThemeIds.contains(t.id) || storage.data.stars >= t.needStars;
    }).toList();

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
                      onPressed: widget.onGoBack,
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
                      'Inventory',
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UNLOCKED THEMES',
                        style: TextStyle(
                          color: theme.dim,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.1,
                        ),
                        itemCount: unlockedThemes.length,
                        itemBuilder: (context, index) {
                          final t = unlockedThemes[index];
                          final isEquipped = storage.data.theme == t.id;

                          return InkWell(
                            onTap: () {
                              SoundService().playClick();
                              setState(() {
                                storage.data.theme = t.id;
                                storage.save();
                              });
                            },
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.card,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isEquipped ? t.acc : theme.line,
                                  width: isEquipped ? 2.5 : 1.0,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 36,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: LinearGradient(
                                        colors: [t.bg1, t.bg2, t.acc],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    t.name,
                                    style: TextStyle(
                                      color: theme.fg,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isEquipped ? 'Active' : 'Equip',
                                    style: TextStyle(
                                      color: isEquipped ? theme.acc : theme.dim,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
}
