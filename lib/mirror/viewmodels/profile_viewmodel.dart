import 'package:flutter/material.dart';

/// Drives the Profile tab: account summary, subscription status, and the
/// small set of togglable settings shown there. Kept independent of
/// [PaywallViewModel] — the paywall owns plan *selection*, this just
/// reflects whatever the user currently has.
class ProfileViewModel extends ChangeNotifier {
  final String name;
  final String email;
  final bool isPro;
  final String plan; // e.g. 'Yearly' when isPro
  final String renewalLabel; // e.g. 'Renews Mar 12, 2027'
  final int ratingsUsed;
  final int freeRatingsLimit;

  bool dailyNudge;

  ProfileViewModel({
    this.name = 'Alex Rivera',
    this.email = 'alex.rivera@icloud.com',
    this.isPro = false,
    this.plan = 'Free',
    this.renewalLabel = '',
    this.ratingsUsed = 3,
    this.freeRatingsLimit = 3,
    this.dailyNudge = true,
  });

  void toggleNudge() {
    dailyNudge = !dailyNudge;
    notifyListeners();
  }
}
