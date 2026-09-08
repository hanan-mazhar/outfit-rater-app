import 'package:flutter/material.dart';

import 'theme/mirror_colors.dart';
import 'views/onboarding/mirror_onboarding_flow.dart';

/// Root widget for the redesigned "Mirror" UI. Self-contained under
/// lib/mirror/ so it can be previewed or swapped in without touching
/// the existing app's screens.
class MirrorApp extends StatelessWidget {
  const MirrorApp({super.key});

  @override
  Widget build(BuildContext context) {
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
  }
}
