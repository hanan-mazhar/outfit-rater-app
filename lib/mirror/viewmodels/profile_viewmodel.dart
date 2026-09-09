import 'package:flutter/material.dart';

/// Drives the Profile tab's subscription card. Login state and free-ratings
/// usage come from the shared [AuthGateViewModel] instead (there's only one
/// real source of truth for those); this only tracks purchase status, which
/// has no real backend yet (RevenueCat wiring is a separate, later task).
class ProfileViewModel extends ChangeNotifier {
  final bool isPro;
  final String plan; // e.g. 'Yearly' when isPro
  final String renewalLabel; // e.g. 'Renews Mar 12, 2027'

  ProfileViewModel({
    this.isPro = false,
    this.plan = 'Free',
    this.renewalLabel = '',
  });
}
