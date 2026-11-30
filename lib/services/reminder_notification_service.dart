import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'reminder_platform_stub.dart'
    if (dart.library.js_interop) 'reminder_platform_web.dart';

class ReminderNotificationService {
  static const _channel = MethodChannel('pl.fiszki.flashcards_app/reminders');
  static const _lastFiredKey = 'fc_reminder_last_fired_v1';

  Timer? _foregroundTimer;
  void Function(String title, String body)? onInAppReminder;

  void syncSettings(
    AppSettingsData settings, {
    bool requestPermission = false,
  }) {
    _foregroundTimer?.cancel();
    _foregroundTimer = null;

    final (hour, minute) = _parseTime(settings.reminderTime);

    if (kIsWeb) {
      if (settings.reminderEnabled && requestPermission) {
        unawaited(requestWebNotificationPermission());
      }
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_syncAndroidAlarm(
        enabled: settings.reminderEnabled,
        hour: hour,
        minute: minute,
        requestPermission: requestPermission,
      ));
    }

    if (!settings.reminderEnabled) {
      return;
    }

    _scheduleInProcessCheck(settings.reminderTime);
  }

  Future<void> _syncAndroidAlarm({
    required bool enabled,
    required int hour,
    required int minute,
    required bool requestPermission,
  }) async {
    try {
      if (enabled && requestPermission) {
        await _channel.invokeMethod<bool>('requestPermission');
      }
      await _channel.invokeMethod<bool>('scheduleReminder', {
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
      });
    } catch (_) {}
  }

  void _scheduleInProcessCheck(String reminderTime) {
    final (hour, minute) = _parseTime(reminderTime);

    _foregroundTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final now = DateTime.now();
      if (now.hour != hour || now.minute != minute) {
        return;
      }

      final stamp =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} $reminderTime';
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_lastFiredKey) == stamp) {
        return;
      }
      await prefs.setString(_lastFiredKey, stamp);

      await triggerNotification(
        title: 'Czas na Fiszki!',
        body: 'Zrealizuj swój dzisiejszy cel nauki fiszek.',
      );
    });
  }

  Future<void> triggerNotification({
    String title = 'Czas na Fiszki!',
    String body = 'Zrealizuj swój dzisiejszy cel nauki fiszek.',
  }) async {
    var shownSystem = false;

    if (kIsWeb) {
      shownSystem = await showWebNotification(title: title, body: body);
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<bool>('showNotification', {
          'title': title,
          'body': body,
        });
        shownSystem = true;
      } catch (_) {}
    }

    if (!shownSystem || kIsWeb) {
      onInAppReminder?.call(title, body);
    }
  }

  (int, int) _parseTime(String raw) {
    final parts = raw.split(':');
    final hour = int.tryParse(parts.firstOrNull ?? '8') ?? 8;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return (hour.clamp(0, 23), minute.clamp(0, 59));
  }

  void dispose() {
    _foregroundTimer?.cancel();
  }
}
