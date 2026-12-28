import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/services/ads_service.dart';
import 'package:arrow_puzzle_app/services/game_storage.dart';
import 'package:arrow_puzzle_app/services/purchase_service.dart';

void main() {
  setUp(() async {
    await GameStorage().init();
  });

  group('Purchase Service & Entitlements Tests', () {
    test('Remove Ads purchase persists and suppresses interstitial ads', () async {
      final purchase = PurchaseService();
      final ads = AdsService();

      expect(purchase.isRemoveAdsActive, isFalse);

      await purchase.purchaseRemoveAds();

      expect(purchase.isRemoveAdsActive, isTrue);
      expect(GameStorage().data.isRemoveAdsPurchased, isTrue);
      expect(ads.canShowInterstitial(10), isFalse, reason: 'Remove Ads entitlement should disable interstitial ads');
    });

    test('Coin Pack purchases credit gold coins correctly', () async {
      final purchase = PurchaseService();
      final initialCoins = GameStorage().data.coins;

      final ok = await purchase.purchaseCoinPack(PurchaseService.productIdCoins500);
      expect(ok, isTrue);
      expect(GameStorage().data.coins, equals(initialCoins + 500));
    });

    test('Restore Purchases restores Remove Ads state', () async {
      final purchase = PurchaseService();
      final restored = await purchase.restorePurchases();
      expect(restored, isTrue);
      expect(purchase.isRemoveAdsActive, isTrue);
    });
  });
}
