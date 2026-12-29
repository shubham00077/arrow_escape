import 'dart:async';
import 'package:flutter/material.dart';
import '../models/game_theme.dart';
import 'game_storage.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  static const int adFreeLevelThreshold = 5;
  static const int interstitialCooldownSeconds = 60;

  DateTime? _lastInterstitialTime;
  bool _isAdShowing = false;

  Future<void> init() async {
    // Pure Dart init with 0 native crashes
  }

  bool canShowInterstitial(int level) {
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
          onClose: () => Navigator.of(ctx).pop(),
        ),
      );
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
      _isAdShowing = false;
      onCompleted(true);
    }
  }
}

class _TestInterstitialDialog extends StatelessWidget {
  final VoidCallback onClose;

  const _TestInterstitialDialog({required this.onClose});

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
                'ADVERTISEMENT',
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
              'Great Job Clearing Level!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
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
              child: const Text('Continue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TestRewardedDialog extends StatefulWidget {
  final VoidCallback onRewardGranted;
  final VoidCallback onClose;

  const _TestRewardedDialog({
    required this.onRewardGranted,
    required this.onClose,
  });

  @override
  State<_TestRewardedDialog> createState() => _TestRewardedDialogState();
}

class _TestRewardedDialogState extends State<_TestRewardedDialog> {
  int _secondsLeft = 2;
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
                'REWARDED ADVERTISEMENT',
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
              'Claiming Reward in $_secondsLeft...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 140,
              child: LinearProgressIndicator(
                value: (2 - _secondsLeft) / 2.0,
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
