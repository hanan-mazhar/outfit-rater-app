import 'package:flutter/material.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      appBar: AppBar(
        backgroundColor: MirrorColors.paper,
        elevation: 0,
        foregroundColor: MirrorColors.ink,
        title: Text('Privacy & photo storage', style: MirrorText.valueMedium(MirrorColors.ink)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Section(
                title: 'Where your photos go',
                body: "The outfit photo you capture or pick is sent directly to Google's Gemini API to be "
                    'analyzed, and is not stored on Mirror\'s own servers — Mirror has no server. Nothing is '
                    'kept unless you tap "Save to closet", which stores the photo only on this device.',
              ),
              _Section(
                title: 'Camera & gallery access',
                body: 'Mirror asks for camera access to take the outfit photo, and gallery access so you can '
                    'either pick an existing photo or see your device\'s latest photo as a quick-pick shortcut. '
                    'Neither is used for anything else.',
              ),
              _Section(
                title: 'What stays on your device',
                body: 'Your onboarding choices (gender, style personality, fit preference, focus areas) and '
                    'every fit you save to your closet are stored locally on this device, not on a remote '
                    'server. Uninstalling the app removes them.',
              ),
              _Section(
                title: 'Account',
                body: 'You can use Mirror for your free ratings without creating an account. If you do sign '
                    'up, only the email you provide is used to identify your session.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: MirrorText.overline(MirrorColors.inkMuted)),
          const SizedBox(height: 8),
          Text(body, style: MirrorText.body(MirrorColors.inkBody)),
        ],
      ),
    );
  }
}
