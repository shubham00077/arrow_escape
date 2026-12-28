import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/game_theme.dart';
import 'game_storage.dart';
import 'purchase_service.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  // Official Google AdMob Test Ad Unit IDs
  static const String appId = 'ca-app-pub-3940256099942544~3347511713';
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  static const String appOpenAdUnitId = 'ca-app-pub-3940256099942544/9257395921';

  static const int adFreeLevelThreshold = 5;
  static const int interstitialCooldownSeconds = 60; // 60 seconds cooldown for easy testing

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
    BuildContext? context,
  }) async {
    if (!canShowInterstitial(level)) {
      onDismissed();
      return;
    }

    _isAdShowing = true;
    _lastInterstitialTime = DateTime.now();

    if (context != null && context.mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _TestInterstitialDialog(
          unitId: interstitialAdUnitId,
          onClose: () {
            Navigator.of(ctx).pop();
          },
        ),
      );
    } else {
      await Future.delayed(const Duration(milliseconds: 300));
    }

    _isAdShowing = false;
    onDismissed();
  }

  Future<void> showRewardedAd({
    required Function(bool rewardGranted) onCompleted,
    BuildContext? context,
  }) async {
    if (_isAdShowing) {
      onCompleted(false);
      return;
    }

    _isAdShowing = true;

    if (context != null && context.mounted) {
      bool granted = false;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _TestRewardedDialog(
          unitId: rewardedAdUnitId,
          onRewardGranted: () {
            granted = true;
            Navigator.of(ctx).pop();
          },
          onClose: () {
            Navigator.of(ctx).pop();
          },
        ),
      );
      _isAdShowing = false;
      onCompleted(granted);
    } else {
      await Future.delayed(const Duration(milliseconds: 400));
      _isAdShowing = false;
      onCompleted(true);
    }
  }
}

class _TestInterstitialDialog extends StatelessWidget {
  final String unitId;
  final VoidCallback onClose;

  const _TestInterstitialDialog({
    required this.unitId,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Dialog.fullscreen(
      child: Container(
        color: const Color(0xFF0B1026),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: theme.acc,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'GOOGLE ADMOB TEST INTERSTITIAL AD',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Icon(Icons.ads_click_rounded, size: 70, color: theme.acc),
            const SizedBox(height: 16),
            const Text(
              'Nice Job Clearing the Level!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ad Unit ID: $unitId',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onClose,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.acc,
                foregroundColor: theme.onAcc,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Close Test Ad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TestRewardedDialog extends StatefulWidget {
  final String unitId;
  final VoidCallback onRewardGranted;
  final VoidCallback onClose;

  const _TestRewardedDialog({
    required this.unitId,
    required this.onRewardGranted,
    required this.onClose,
  });

  @override
  State<_TestRewardedDialog> createState() => _TestRewardedDialogState();
}

class _TestRewardedDialogState extends State<_TestRewardedDialog> {
  int _secondsLeft = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft > 1) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        _timer?.cancel();
        widget.onRewardGranted();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameTheme.getById(GameStorage().data.theme);

    return Dialog.fullscreen(
      child: Container(
        color: const Color(0xFF0B1026),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton.icon(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                label: const Text('Skip', style: TextStyle(color: Colors.white54)),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: theme.acc2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'GOOGLE ADMOB TEST REWARDED VIDEO AD',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Icon(Icons.video_library_rounded, size: 70, color: theme.acc2),
            const SizedBox(height: 16),
            Text(
              'Reward in $_secondsLeft seconds...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ad Unit ID: ${widget.unitId}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 140,
              child: LinearProgressIndicator(
                value: (3 - _secondsLeft) / 3.0,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(theme.acc2),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
