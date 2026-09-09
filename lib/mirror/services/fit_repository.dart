import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/archive_item.dart';
import '../models/style_profile.dart';

/// Firestore-backed storage for a signed-in user's saved fits and style
/// profile. Everything lives under `users/{uid}/...`, which is exactly
/// what the deployed security rules allow — a user can only ever touch
/// their own subtree.
///
/// Signed out there is no uid to write under, so every method here is a
/// no-op and the app keeps using its local copies instead.
class FitRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;
  bool get isSignedIn => _uid != null;

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _uid;
    return uid == null ? null : _db.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>>? get _fits =>
      _userDoc?.collection('fits');

  /// Newest first, matching how the history grid and home card read it.
  Future<List<ArchiveItem>> loadFits() async {
    final fits = _fits;
    if (fits == null) return [];
    final snapshot = await fits.orderBy('date', descending: true).get();
    return snapshot.docs.map((d) => ArchiveItem.fromJson(d.data())).toList();
  }

  Future<void> saveFit(ArchiveItem item) async {
    final fits = _fits;
    if (fits == null) return;
    await fits.doc(item.id).set(item.toJson());
  }

  Future<void> deleteFit(String id) async {
    final fits = _fits;
    if (fits == null) return;
    await fits.doc(id).delete();
  }

  /// Stored as a single document rather than a collection — there's only
  /// ever one profile per user.
  Future<void> saveProfile(StyleProfile profile) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.set({'profile': profile.toJson()}, SetOptions(merge: true));
  }

  Future<StyleProfile?> loadProfile() async {
    final doc = _userDoc;
    if (doc == null) return null;
    final snapshot = await doc.get();
    final raw = snapshot.data()?['profile'];
    if (raw is! Map) return null;
    return StyleProfile.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveNudgePrefs({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.set({
      'nudge': {'enabled': enabled, 'hour': hour, 'minute': minute},
    }, SetOptions(merge: true));
  }

  Future<({bool enabled, int hour, int minute})?> loadNudgePrefs() async {
    final doc = _userDoc;
    if (doc == null) return null;
    final snapshot = await doc.get();
    final raw = snapshot.data()?['nudge'];
    if (raw is! Map) return null;
    return (
      enabled: raw['enabled'] as bool? ?? true,
      hour: (raw['hour'] as num?)?.toInt() ?? 7,
      minute: (raw['minute'] as num?)?.toInt() ?? 40,
    );
  }
}
