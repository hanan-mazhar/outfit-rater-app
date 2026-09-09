import 'package:flutter/material.dart';

import '../services/fit_repository.dart';
import '../services/notification_prefs_service.dart';
import '../services/notification_service.dart';

/// Shared daily-nudge preference — one instance provided at the app root
/// so onboarding's summary step and the Profile tab's Notification
/// settings both read/write the same enabled flag and time, and it
/// survives restarts via [NotificationPrefsService]. Also owns actually
/// scheduling/cancelling the real local notification via
/// [NotificationService].
class NotificationPrefsViewModel extends ChangeNotifier {
  final NotificationPrefsService _service = NotificationPrefsService();
  final NotificationService _notifications = NotificationService();
  final FitRepository _repository = FitRepository();

  bool enabled = true;
  TimeOfDay time = const TimeOfDay(hour: 7, minute: 40);

  Future<void> load() async {
    var (loadedEnabled, hour, minute) = await _service.load();
    try {
      final remote = await _repository.loadNudgePrefs();
      if (remote != null) {
        loadedEnabled = remote.enabled;
        hour = remote.hour;
        minute = remote.minute;
      }
    } catch (_) {
      // stick with the local copy
    }
    enabled = loadedEnabled;
    time = TimeOfDay(hour: hour, minute: minute);
    notifyListeners();

    await _notifications.init();
    // Re-scheduling on every launch is also the practical fallback for
    // surviving a device reboot, since there's no dedicated boot-receiver
    // here — this runs whenever the app opens anyway.
    if (enabled) await _notifications.scheduleDaily(time);
  }

  Future<void> toggle() async {
    final turningOn = !enabled;
    if (turningOn) {
      await _notifications.init();
      final granted = await _notifications.requestPermission();
      if (!granted) return; // stays off — never claim to be on if it can't fire
      enabled = true;
      notifyListeners();
      _save();
      await _notifications.scheduleDaily(time);
    } else {
      enabled = false;
      notifyListeners();
      _save();
      await _notifications.cancelDaily();
    }
  }

  Future<void> setTime(TimeOfDay value) async {
    time = value;
    notifyListeners();
    _save();
    if (enabled) await _notifications.scheduleDaily(time);
  }

  /// Writes locally and, when signed in, mirrors to Firestore.
  void _save() {
    _service.save(enabled: enabled, hour: time.hour, minute: time.minute);
    _repository
        .saveNudgePrefs(enabled: enabled, hour: time.hour, minute: time.minute)
        .catchError((_) {});
  }

  /// e.g. "7:40 AM" — [TimeOfDay] has no built-in formatter that doesn't
  /// need a BuildContext, so this is done by hand to keep call sites simple.
  String get timeLabel {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }
}
