import 'package:flutter/material.dart';
import '../../../models/game_theme.dart';
import '../../../services/game_storage.dart';

import '../../../services/purchase_service.dart';
import '../../../services/sound_service.dart';
import '../../economy/services/economy_service.dart';

class ShopScreen extends StatefulWidget {
  final VoidCallback onGoBack;
  final VoidCallback onStateUpdated;

  const ShopScreen({
    super.key,
    required this.onGoBack,
    required this.onStateUpdated,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final storage = GameStorage();
  final purchase = PurchaseService();
  final economy = EconomyService();

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(storage.data.theme);
    final isAdFree = purchase.isRemoveAdsActive;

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
                    Text(
                      'Game Shop',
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
                          Icon(Icons.monetization_on_rounded, size: 18, color: theme.acc2),
                          const SizedBox(width: 4),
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
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Remove Ads Card
                      _buildShopItemCard(
                        title: 'Remove Ads',
                        description: 'Enjoy permanent ad-free gameplay across all modes!',
                        priceText: isAdFree ? 'Purchased' : r'$1.99',
                        icon: Icons.block_rounded,
                        accentColor: theme.acc2,
                        isEnabled: !isAdFree,
                        onTap: () async {
                          SoundService().playClick();
                          await purchase.purchaseRemoveAds();
                          setState(() {});
                          widget.onStateUpdated();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Remove Ads active! Forced ads disabled.')),
                            );
                          }
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            SoundService().playClick();
                            final restored = await purchase.restorePurchases();
                            setState(() {});
                            widget.onStateUpdated();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    restored
                                        ? 'Purchases restored successfully!'
                                        : 'No prior purchases found to restore.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: Icon(Icons.restore_rounded, size: 16, color: theme.dim),
                          label: Text(
                            'Restore Purchases',
                            style: TextStyle(color: theme.dim, fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'COIN BUNDLES',
                        style: TextStyle(
                          color: theme.dim,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Coin Packs List
                      _buildCoinPackRow(PurchaseService.productIdCoins500, theme),
                      _buildCoinPackRow(PurchaseService.productIdCoins1500, theme),
                      _buildCoinPackRow(PurchaseService.productIdCoins5000, theme),
                      const SizedBox(height: 16),
                      Text(
                        'THEME PACKS',
                        style: TextStyle(
                          color: theme.dim,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Theme Cards List
                      Column(
                        children: GameTheme.themes.map((t) {
                          final isUnlocked = storage.data.unlockedThemeIds.contains(t.id) ||
                              storage.data.stars >= t.needStars;
                          final isEquipped = storage.data.theme == t.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.card,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isEquipped ? t.acc : theme.line,
                                  width: isEquipped ? 2.0 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(
                                        colors: [t.bg1, t.bg2, t.acc],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.name,
                                          style: TextStyle(
                                            color: theme.fg,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          isUnlocked
                                              ? 'Unlocked'
                                              : 'Requires ${t.needStars} Stars or 300 Coins',
                                          style: TextStyle(
                                            color: theme.dim,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isUnlocked)
                                    ElevatedButton(
                                      onPressed: () {
                                        SoundService().playClick();
                                        setState(() {
                                          storage.data.theme = t.id;
                                          storage.save();
                                          widget.onStateUpdated();
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isEquipped ? theme.acc2 : theme.acc,
                                        foregroundColor: theme.onAcc,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        isEquipped ? 'Equipped' : 'Equip',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  else
                                    ElevatedButton(
                                      onPressed: () {
                                        if (economy.deductCoins(300)) {
                                          SoundService().playClick();
                                          setState(() {
                                            storage.data.unlockedThemeIds.add(t.id);
                                            storage.data.theme = t.id;
                                            storage.save();
                                            widget.onStateUpdated();
                                          });
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Unlocked ${t.name} theme!')),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Not enough coins! Need 300 coins.')),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: theme.acc,
                                        foregroundColor: theme.onAcc,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Unlock 300C', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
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

  Widget _buildCoinPackRow(String productId, GameTheme theme) {
    final prod = PurchaseService.products[productId]!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _buildShopItemCard(
        title: prod.title,
        description: prod.description,
        priceText: prod.priceString,
        icon: Icons.monetization_on_rounded,
        accentColor: theme.acc,
        isEnabled: true,
        onTap: () async {
          SoundService().playClick();
          final ok = await purchase.purchaseCoinPack(productId);
          if (ok) {
            setState(() {});
            widget.onStateUpdated();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Purchased ${prod.title}!')),
              );
            }
          }
        },
        theme: theme,
      ),
    );
  }

  Widget _buildShopItemCard({
    required String title,
    required String description,
    required String priceText,
    required IconData icon,
    required Color accentColor,
    required bool isEnabled,
    required VoidCallback onTap,
    required GameTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accentColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.fg,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(color: theme.dim, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: isEnabled ? onTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isEnabled ? accentColor : theme.mut,
              foregroundColor: isEnabled ? theme.onAcc : theme.dim,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              priceText,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
