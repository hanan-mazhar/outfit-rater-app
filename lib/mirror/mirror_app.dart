import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth/auth_gate_viewmodel.dart';
import 'theme/mirror_colors.dart';
import 'viewmodels/history_viewmodel.dart';
import 'viewmodels/notification_prefs_viewmodel.dart';
import 'views/onboarding/mirror_onboarding_flow.dart';

/// Root widget for the redesigned "Mirror" UI. Self-contained under
/// lib/mirror/ so it can be previewed or swapped in without touching
/// the existing app's screens.
class MirrorApp extends StatelessWidget {
  const MirrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provided once, above the whole app, so Home/Capture/Profile/the
        // auth screens all read and write the same login + free-ratings
        // state instead of each screen tracking its own copy.
        ChangeNotifierProvider(create: (_) => AuthGateViewModel()),
        // Same reasoning: the Verdict screen's "Save to closet" and the
        // "Your Fits" tab need to share one instance, since Capture/Verdict
        // are pushed on top of the root shell rather than living inside it.
        // Not lazy either: it hydrates the signed-in user's fits from
        // Firestore on startup, which Home reads immediately.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => HistoryViewModel()..loadFromCloud(),
        ),
        // Onboarding's summary step and Profile's Notification settings
        // both need to read/write the same daily-nudge enabled+time.
        // Not lazy: this must construct at startup so the notification
        // channel is created and the daily nudge is re-scheduled on every
        // launch (the recovery path after a reboot clears alarms), even if
        // no screen has read it yet.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => NotificationPrefsViewModel()..load(),
        ),
      ],
      // Signing in/out swaps whose data we're showing, so the cached
      // history is re-pulled for the new user (and cleared on sign-out).
      child: Builder(
        builder: (context) {
          final auth = context.read<AuthGateViewModel>();
          final history = context.read<HistoryViewModel>();
          auth.onUserChanged = () async {
            history.savedItems.clear();
            await history.loadFromCloud();
          };
          return MaterialApp(
            title: 'Mirror',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              scaffoldBackgroundColor: MirrorColors.paper,
              colorScheme: ColorScheme.fromSeed(
                seedColor: MirrorColors.terracotta,
                surface: MirrorColors.paper,
              ),
              useMaterial3: true,
            ),
            home: const MirrorOnboardingFlow(),
          );
        },
      ),
    );
  }
}
