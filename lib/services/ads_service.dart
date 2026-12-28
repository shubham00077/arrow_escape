import 'dart:async';
import 'package:flutter/foundation.dart';
import 'purchase_service.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  // Official Google AdMob Test Ad Unit IDs
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  static const int adFreeLevelThreshold = 5;
  static const int interstitialCooldownSeconds = 180;

  DateTime? _lastInterstitialTime;
  bool _isAdShowing = false;

  bool canShowInterstitial(int level) {
    if (PurchaseService().isRemoveAdsActive) return false;
    if (level <= adFreeLevelThreshold) return false;
    if (_isAdShowing) return false;
    if (_lastInterstitialTime == null) return true;

    final elapsed = DateTime.now().difference(_lastInterstitialTime!).inSeconds;
    return elapsed >= interstitialCooldownSeconds;
  }

  Future<void> showInterstitialAd({
    required int level,
    required VoidCallback onDismissed,
  }) async {
    if (!canShowInterstitial(level)) {
      onDismissed();
      return;
    }

    _isAdShowing = true;
    _lastInterstitialTime = DateTime.now();

    if (kDebugMode) {
      print('AdsService: Showing Interstitial Ad (Level $level)');
    }

    // Simulate short ad display duration
    await Future.delayed(const Duration(milliseconds: 300));
    _isAdShowing = false;
    onDismissed();
  }

  Future<void> showRewardedAd({
    required Function(bool rewardGranted) onCompleted,
  }) async {
    if (_isAdShowing) {
      onCompleted(false);
      return;
    }

    _isAdShowing = true;
    if (kDebugMode) {
      print('AdsService: Showing Rewarded Video Ad');
    }

    // Simulate rewarded ad completion
    await Future.delayed(const Duration(milliseconds: 400));
    _isAdShowing = false;
    onCompleted(true);
  }
}
