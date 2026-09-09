import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules/cancels the single daily-nudge local notification. Wraps
/// `flutter_local_notifications` behind a small API, same pattern as the
/// other services in this folder.
class NotificationService {
  static const int _dailyNudgeId = 1;

  /// Created up-front in [init]: on Android 8+ a notification posted to a
  /// channel that doesn't exist yet is silently dropped, and the scheduled
  /// notification fires from a broadcast receiver that may run while the
  /// app process is dead — so the channel can't be created lazily.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'daily_nudge',
    'Daily nudge',
    description: 'A once-a-day reminder to rate your outfit',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final localTimeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimeZone.identifier));
    } catch (_) {
      // Falls back to whatever timezone package defaults to (UTC) —
      // scheduling still works, just won't match local wall-clock time
      // until this succeeds on a later launch.
    }
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      return await androidPlugin.requestNotificationsPermission() ?? false;
    }
    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (iosPlugin != null) {
      return await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  Future<void> scheduleDaily(TimeOfDay time) async {
    // alarmClock mode fires at the exact minute even in Doze, which an
    // inexact alarm does not — Android hands those a batching window that
    // can be many hours wide, which is useless for "remind me at 7:40".
    // If the OS refuses exact scheduling, fall back to inexact so the
    // reminder still arrives (just less punctually) instead of not at all.
    for (final mode in const [
      AndroidScheduleMode.alarmClock,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ]) {
      try {
        await _schedule(time, mode);
        return;
      } catch (_) {
        continue;
      }
    }
  }

  Future<void> _schedule(TimeOfDay time, AndroidScheduleMode mode) =>
      _plugin.zonedSchedule(
        _dailyNudgeId,
        "Rate today's fit",
        "One quick photo — Mirror's ready when you are.",
        _nextInstanceOf(time),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );

  Future<void> cancelDaily() => _plugin.cancel(_dailyNudgeId);

  tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
