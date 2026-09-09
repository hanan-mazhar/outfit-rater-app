import 'package:shared_preferences/shared_preferences.dart';

/// Persists the daily-nudge on/off + chosen time. Only the preference
/// itself — actually scheduling/firing an OS notification at that time is
/// a separate, not-yet-implemented concern.
class NotificationPrefsService {
  static const _enabledKey = 'mirror_nudge_enabled';
  static const _hourKey = 'mirror_nudge_hour';
  static const _minuteKey = 'mirror_nudge_minute';

  Future<void> save({required bool enabled, required int hour, required int minute}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    await prefs.setInt(_hourKey, hour);
    await prefs.setInt(_minuteKey, minute);
  }

  Future<(bool enabled, int hour, int minute)> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      prefs.getBool(_enabledKey) ?? true,
      prefs.getInt(_hourKey) ?? 7,
      prefs.getInt(_minuteKey) ?? 40,
    );
  }
}
