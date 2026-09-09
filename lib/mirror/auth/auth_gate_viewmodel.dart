import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown for any auth failure worth showing the user. Keeps
/// [FirebaseAuthException] codes out of the widget layer.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

/// App-wide login state + free-rating counter. Provided once at the root
/// (see [MirrorApp]) so Home, Capture, and Profile all read/write the same
/// instance instead of each screen tracking its own copy.
///
/// Backed by real Firebase Auth (email/password). [isLoggedIn]/[userEmail]
/// are hydrated from `authStateChanges`, so a signed-in session survives
/// app restarts without anything extra being persisted here.
class AuthGateViewModel extends ChangeNotifier {
  static const int freeRatingsLimit = 3;

  /// The free-rating count has to outlive the process: without this a
  /// signed-out user gets unlimited ratings just by force-quitting and
  /// reopening the app, which defeats the whole sign-up gate.
  static const String _freeRatingsKey = 'mirror_free_ratings_used';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final StreamSubscription<User?> _authSub;

  bool isLoggedIn = false;
  String? userEmail;
  String? userName;
  int freeRatingsUsed = 0;

  /// Called on every sign-in/sign-out so whoever owns the cached data
  /// (history, profile) can reload it for the new user. Set by [MirrorApp].
  Future<void> Function()? onUserChanged;

  AuthGateViewModel() {
    _applyUser(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_applyUser);
    _restoreFreeRatings();
  }

  Future<void> _restoreFreeRatings() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_freeRatingsKey) ?? 0;
    // Only adopt the stored count if nothing has been recorded since
    // launch, so a rating that finished while this was in flight isn't
    // rolled back.
    if (freeRatingsUsed != 0 || saved == 0) return;
    freeRatingsUsed = saved;
    notifyListeners();
  }

  void _applyUser(User? user) {
    final changed = isLoggedIn != (user != null) || userEmail != user?.email;
    isLoggedIn = user != null;
    userEmail = user?.email;
    userName = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : null;
    notifyListeners();
    if (changed) onUserChanged?.call();
  }

  /// True once a signed-out user has used up all their free ratings —
  /// this is the flag that should redirect "Open camera" to the
  /// create-account screen instead of the capture flow.
  bool get hasReachedFreeLimit =>
      !isLoggedIn && freeRatingsUsed >= freeRatingsLimit;

  bool get canStartRating => !hasReachedFreeLimit;

  int get freeRatingsRemaining =>
      (freeRatingsLimit - freeRatingsUsed).clamp(0, freeRatingsLimit);

  /// Call once a rating has actually completed (verdict produced).
  /// Once the user is logged in this is a no-op — logged-in users are
  /// unlimited for now, matching the "create account to keep rating" ask.
  void recordRatingCompleted() {
    if (isLoggedIn) return;
    freeRatingsUsed += 1;
    notifyListeners();
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setInt(_freeRatingsKey, freeRatingsUsed))
        .catchError((_) => false);
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();
        _applyUser(_auth.currentUser);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    } catch (_) {
      throw AuthException("Couldn't create your account. Please try again.");
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    } catch (_) {
      throw AuthException("Couldn't log you in. Please try again.");
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    } catch (_) {
      throw AuthException("Couldn't send the reset email. Please try again.");
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Firebase's own codes are stable; its raw messages are not written for
  /// end users, so they're mapped to something readable here.
  String _messageFor(FirebaseAuthException e) => switch (e.code) {
    'email-already-in-use' =>
      'That email already has an account. Try logging in instead.',
    'invalid-email' => 'That email address doesn\'t look right.',
    'weak-password' => 'Pick a stronger password — at least 6 characters.',
    'wrong-password' ||
    'invalid-credential' => 'That email and password don\'t match.',
    'user-not-found' => 'No account found for that email. Create one instead?',
    'user-disabled' => 'This account has been disabled.',
    'too-many-requests' => 'Too many attempts. Please wait a moment and retry.',
    'network-request-failed' =>
      'No internet connection. Check your network and try again.',
    'operation-not-allowed' => 'Email sign-in isn\'t enabled for this app yet.',
    _ => 'Something went wrong. Please try again.',
  };

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}
