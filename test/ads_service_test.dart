import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_puzzle_app/services/ads_service.dart';

void main() {
  group('Ads Service Rules & Cooldown Tests', () {
    test('First 5 levels are 100% Ad-Free for interstitials', () {
      final ads = AdsService();

      for (int level = 1; level <= 5; level++) {
        expect(ads.canShowInterstitial(level), isFalse, reason: 'Level $level should be ad-free');
      }

      expect(ads.canShowInterstitial(6), isTrue, reason: 'Level 6 should be eligible for interstitial ad');
    });

    test('Rewarded ad callback executes safely', () async {
      final ads = AdsService();
      bool rewardGranted = false;

      await ads.showRewardedAd(onCompleted: (granted) {
        rewardGranted = granted;
      });

      expect(rewardGranted, isTrue);
    });
  });
}
