import 'package:flutter/material.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      appBar: AppBar(
        backgroundColor: MirrorColors.paper,
        elevation: 0,
        foregroundColor: MirrorColors.ink,
        title: Text('Terms & privacy policy', style: MirrorText.valueMedium(MirrorColors.ink)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Section(
                title: 'Using Mirror',
                body: 'Mirror gives you an AI-generated styling opinion on a photo you provide. Scores and '
                    'suggestions are generated automatically and are not professional styling, medical, or '
                    'legal advice — use your own judgment.',
              ),
              _Section(
                title: 'Your content',
                body: 'You own the photos you take or pick. By using Mirror to analyze a photo, you\'re '
                    'sending it to Google\'s Gemini API for that single analysis, subject to Google\'s own API '
                    'terms. Mirror does not claim ownership of your photos.',
              ),
              _Section(
                title: 'Free ratings & subscriptions',
                body: "Every account starts with a limited number of free ratings. Mirror Pro's paid features, "
                    'if purchased, are billed and managed through your app store account.',
              ),
              _Section(
                title: 'No warranty',
                body: 'Mirror is provided as-is. We don\'t guarantee the AI\'s scores or suggestions will be '
                    'accurate, complete, or suited to any particular purpose.',
              ),
              _Section(
                title: 'Changes',
                body: 'These terms may be updated as the app changes. Continuing to use Mirror after an '
                    'update means you accept the current terms.',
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
