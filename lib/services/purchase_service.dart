import 'package:flutter/foundation.dart';
import '../features/economy/services/economy_service.dart';
import 'game_storage.dart';

class ShopProduct {
  final String id;
  final String title;
  final String description;
  final String priceString;
  final bool isConsumable;

  const ShopProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.priceString,
    required this.isConsumable,
  });
}

class PurchaseService {
  static final PurchaseService _instance = PurchaseService._internal();
  factory PurchaseService() => _instance;
  PurchaseService._internal();

  final storage = GameStorage();
  final economy = EconomyService();

  static const String productIdRemoveAds = 'remove_ads';
  static const String productIdCoins500 = 'coins_500';
  static const String productIdCoins1500 = 'coins_1500';
  static const String productIdCoins5000 = 'coins_5000';

  static const Map<String, ShopProduct> products = {
    productIdRemoveAds: ShopProduct(
      id: productIdRemoveAds,
      title: 'Remove Ads',
      description: 'Permanent ad-free gameplay for all modes.',
      priceString: r'$1.99',
      isConsumable: false,
    ),
    productIdCoins500: ShopProduct(
      id: productIdCoins500,
      title: '500 Coins Bundle',
      description: 'Small pack of 500 gold coins.',
      priceString: r'$0.99',
      isConsumable: true,
    ),
    productIdCoins1500: ShopProduct(
      id: productIdCoins1500,
      title: '1500 Coins Bundle',
      description: 'Medium pack of 1500 gold coins.',
      priceString: r'$2.99',
      isConsumable: true,
    ),
    productIdCoins5000: ShopProduct(
      id: productIdCoins5000,
      title: '5000 Mega Coins',
      description: 'Huge pack of 5000 gold coins.',
      priceString: r'$7.99',
      isConsumable: true,
    ),
  };

  bool get isRemoveAdsActive => storage.data.isRemoveAdsPurchased;

  Future<bool> purchaseRemoveAds() async {
    storage.data.isRemoveAdsPurchased = true;
    await storage.save();
    if (kDebugMode) {
      print('PurchaseService: Remove Ads purchased!');
    }
    return true;
  }

  Future<bool> purchaseCoinPack(String productId) async {
    int coinAmount = 0;
    if (productId == productIdCoins500) {
      coinAmount = 500;
    } else if (productId == productIdCoins1500) {
      coinAmount = 1500;
    } else if (productId == productIdCoins5000) {
      coinAmount = 5000;
    }

    if (coinAmount > 0) {
      economy.addCoins(coinAmount);
      if (kDebugMode) {
        print('PurchaseService: Purchased $productId ($coinAmount coins)');
      }
      return true;
    }
    return false;
  }

  Future<bool> restorePurchases() async {
    // Restores non-consumable entitlements from persistent storage or billing API
    if (storage.data.isRemoveAdsPurchased) {
      await storage.save();
      return true;
    }
    return false;
  }
}
