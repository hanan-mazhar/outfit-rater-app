import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/style_profile.dart';
import 'fit_repository.dart';

/// Persists the onboarding-defined [StyleProfile] to disk so the capture
/// flow can send it with every real Gemini request, long after the
/// onboarding view model that collected it has been disposed.
class StyleProfileService {
  static const _key = 'mirror_style_profile';

  final FitRepository _repository = FitRepository();

  /// Always written locally (so it works signed out and offline), and
  /// mirrored to Firestore when there's a signed-in user to write under.
  Future<void> save(StyleProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
    try {
      await _repository.saveProfile(profile);
    } catch (_) {
      // Local copy is the source of truth if the cloud write fails.
    }
  }

  /// Prefers the cloud copy when signed in — that's what makes the
  /// profile follow the user onto a new device — and falls back to the
  /// local one otherwise.
  Future<StyleProfile> load() async {
    try {
      final remote = await _repository.loadProfile();
      if (remote != null) return remote;
    } catch (_) {
      // fall through to the local copy
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return StyleProfile();
    try {
      return StyleProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return StyleProfile();
    }
  }
}
