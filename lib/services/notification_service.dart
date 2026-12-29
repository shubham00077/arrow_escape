import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'game_storage.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const MethodChannel _channel = MethodChannel('com.bluecore.arrow_puzzle/notifications');

  bool _initialized = false;
  int? _pendingLevelToOpen;
  Function(int level)? _onOpenLevelHandler;

  int? consumePendingLevel() {
    final lvl = _pendingLevelToOpen;
    _pendingLevelToOpen = null;
    return lvl;
  }

  void setOnOpenLevel(Function(int level)? handler) {
    _onOpenLevelHandler = handler;
  }

  Future<void> init({Function(int level)? onOpenLevel}) async {
    if (onOpenLevel != null) {
      _onOpenLevelHandler = onOpenLevel;
    }
    if (_initialized) return;
    _initialized = true;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationTapped') {
        final lvl = call.arguments as int?;
        if (lvl != null) {
          if (_onOpenLevelHandler != null) {
            _onOpenLevelHandler!(lvl);
          } else {
            _pendingLevelToOpen = lvl;
          }
        }
      }
    });

    try {
      final initialLevel = await _channel.invokeMethod<int>('getInitialNotificationLevel');
      if (initialLevel != null) {
        _pendingLevelToOpen = initialLevel;
      }
    } catch (_) {}
  }

  Future<void> requestPermissionIfNeeded() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (!GameStorage().data.notificationsEnabled) return;
    try {
      await _channel.invokeMethod('requestNotificationPermission');
    } catch (_) {}
  }

  Future<void> notifyLevelUnlocked({
    required int level,
    required String title,
    required String body,
  }) async {
    if (!GameStorage().data.notificationsEnabled) return;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod('showLevelUnlockedNotification', {
        'level': level,
        'title': title,
        'body': body,
      });
    } catch (_) {}
  }
}
