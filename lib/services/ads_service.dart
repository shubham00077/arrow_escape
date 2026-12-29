import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  // Official Google AdMob Test Ad Unit IDs (Android & iOS)
  static const String androidInterstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const String androidRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  static const String iosInterstitialAdUnitId = 'ca-app-pub-3940256099942544/4411468910';
  static const String iosRewardedAdUnitId = 'ca-app-pub-3940256099942544/1712485313';

  static const String interstitialAdUnitId = androidInterstitialAdUnitId;
  static const String rewardedAdUnitId = androidRewardedAdUnitId;

  static const int adFreeLevelThreshold = 5;
  static const int interstitialCooldownSeconds = 180;

  bool _isInitialized = false;
  DateTime? _lastInterstitialTime;
  bool _isAdShowing = false;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isLoadingInterstitial = false;
  bool _isLoadingRewarded = false;

  bool get isInitialized => _isInitialized;

  static bool get isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String get currentInterstitialAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? iosInterstitialAdUnitId
          : androidInterstitialAdUnitId;

  static String get currentRewardedAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS ? iosRewardedAdUnitId : androidRewardedAdUnitId;

  Future<void> init() async {
    if (_isInitialized || !isMobilePlatform) return;
    try {
      await MobileAds.instance.initialize().timeout(
        const Duration(seconds: 2),
        onTimeout: () => InitializationStatus({}),
      );
      _isInitialized = true;
      loadInterstitialAd();
      loadRewardedAd();
    } catch (e) {
      debugPrint('AdsService init error: $e');
    }
  }

  void loadInterstitialAd() {
    if (!_isInitialized || _isLoadingInterstitial || _interstitialAd != null) return;

    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: currentInterstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isLoadingInterstitial = false;
        },
      ),
    );
  }

  void loadRewardedAd() {
    if (!_isInitialized || _isLoadingRewarded || _rewardedAd != null) return;

    _isLoadingRewarded = true;
    RewardedAd.load(
      adUnitId: currentRewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoadingRewarded = false;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isLoadingRewarded = false;
        },
      ),
    );
  }

  bool canShowInterstitial(int level) {
    if (level <= adFreeLevelThreshold) return false;
    if (_isAdShowing) return false;
    if (_lastInterstitialTime == null) return true;

    final elapsed = DateTime.now().difference(_lastInterstitialTime!).inSeconds;
    return elapsed >= interstitialCooldownSeconds;
  }

  /// Shows an optional interstitial ad strictly between completed levels.
  Future<void> showInterstitialAd({
    required int level,
    required VoidCallback onDismissed,
  }) async {
    if (!canShowInterstitial(level)) {
      onDismissed();
      return;
    }

    if (!_isInitialized) {
      _isAdShowing = true;
      _lastInterstitialTime = DateTime.now();
      await Future.delayed(const Duration(milliseconds: 200));
      _isAdShowing = false;
      onDismissed();
      return;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      loadInterstitialAd();
      onDismissed();
      return;
    }

    _interstitialAd = null;
    _isAdShowing = true;
    _lastInterstitialTime = DateTime.now();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isAdShowing = false;
        loadInterstitialAd();
        onDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isAdShowing = false;
        loadInterstitialAd();
        onDismissed();
      },
    );

    await ad.show();
  }

  /// Optional rewarded ad for extra hints.
  Future<void> showRewardedAd({
    required Function(bool rewardGranted) onCompleted,
  }) async {
    if (_isAdShowing) {
      onCompleted(false);
      return;
    }

    if (!_isInitialized) {
      _isAdShowing = true;
      await Future.delayed(const Duration(milliseconds: 250));
      _isAdShowing = false;
      onCompleted(true);
      return;
    }

    RewardedAd? ad = _rewardedAd;
    ad ??= await _loadRewardedOnDemand();

    if (ad == null) {
      loadRewardedAd();
      onCompleted(false);
      return;
    }

    _rewardedAd = null;
    _isAdShowing = true;
    bool rewardEarned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isAdShowing = false;
        loadRewardedAd();
        onCompleted(rewardEarned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isAdShowing = false;
        loadRewardedAd();
        onCompleted(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        rewardEarned = true;
      },
    );
  }

  Future<RewardedAd?> _loadRewardedOnDemand() {
    final completer = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: currentRewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () => null,
    );
  }
}
