import 'package:flutter/material.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      appBar: AppBar(
        backgroundColor: MirrorColors.paper,
        elevation: 0,
        foregroundColor: MirrorColors.ink,
        title: Text('Help & feedback', style: MirrorText.valueMedium(MirrorColors.ink)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Faq(
                q: 'Why does Mirror need camera and gallery access?',
                a: 'Camera access lets you take the outfit photo directly in the app; gallery access lets you '
                    "pick an existing photo instead, and shows your device's latest photo as a quick-pick "
                    'shortcut. Neither is used for anything else.',
              ),
              const _Faq(
                q: 'How is my fit scored?',
                a: "Each photo is sent to Google's Gemini AI along with the occasion you picked and your "
                    'style profile from onboarding, and scored on style, colour, fit/proportion and overall '
                    'impact.',
              ),
              const _Faq(
                q: 'What happens after my free ratings run out?',
                a: "You'll be asked to create a free account to keep rating — no payment required for that.",
              ),
              const _Faq(
                q: 'Can I change my style profile after onboarding?',
                a: "Not yet from the Profile tab — for now, reinstalling the app lets you go through "
                    'onboarding again with new choices.',
              ),
              const SizedBox(height: 8),
              Text('STILL NEED HELP?', style: MirrorText.overline(MirrorColors.inkMuted)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: MirrorColors.inkFaint, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Email us and we\'ll get back to you.', style: MirrorText.body(MirrorColors.inkBody)),
                    const SizedBox(height: 8),
                    SelectableText(
                      'support@mirror-app.example.com',
                      style: MirrorText.valueMedium(MirrorColors.terracotta),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  final String q;
  final String a;
  const _Faq({required this.q, required this.a});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: MirrorText.valueMedium(MirrorColors.ink)),
          const SizedBox(height: 6),
          Text(a, style: MirrorText.body(MirrorColors.inkBody)),
        ],
      ),
    );
  }
}
