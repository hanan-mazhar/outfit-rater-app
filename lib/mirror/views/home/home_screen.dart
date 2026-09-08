import 'package:flutter/material.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';
import '../capture/capture_screen.dart';

/// Tab 1 — the app's landing screen on every open after onboarding.
/// Its one job is getting the user into the capture flow; everything
/// else here (last score, streak) is just enough context to make that
/// CTA feel earned rather than a bare button on an empty page.
class HomeScreen extends StatelessWidget {
  /// Optional — lets the CTA card's "See your fits" link jump straight
  /// to the History tab instead of pushing a new route on top.
  final VoidCallback? onViewHistory;

  const HomeScreen({super.key, this.onViewHistory});

  @override
  Widget build(BuildContext context) {
    final last = kDemoHistory.first;
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning', style: MirrorText.overline(MirrorColors.inkSoft)),
              const SizedBox(height: 6),
              Text('Ready for today\u2019s fit?', style: MirrorText.sectionTitle(MirrorColors.ink)),
              const SizedBox(height: 22),
              const _CaptureCta(),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('LAST RATED', style: MirrorText.overline(MirrorColors.inkSoft)),
                  GestureDetector(
                    onTap: onViewHistory,
                    child: Text('See all', style: MirrorText.buttonSmall(MirrorColors.terracotta)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _LastFitCard(entry: last, onTap: onViewHistory),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptureCta extends StatelessWidget {
  const _CaptureCta();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: MirrorColors.ink, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: MirrorColors.terracotta, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rate today\u2019s fit',
                        style: MirrorText.valueMedium(MirrorColors.paper).copyWith(fontSize: 17)),
                    const SizedBox(height: 3),
                    Text('Full body, good light \u00b7 takes 15 seconds',
                        style: MirrorText.bodySmall(MirrorColors.paperAlpha(0.72))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          MirrorPaperButton(
            label: 'Open camera',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CaptureScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _LastFitCard extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback? onTap;
  const _LastFitCard({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: MirrorColors.inkFaint, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: StripedPlaceholder(borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${entry.score} out of 10', style: MirrorText.valueMedium(MirrorColors.ink)),
                    const SizedBox(height: 3),
                    Text(entry.day, style: MirrorText.bodySmall(MirrorColors.inkSoft)),
                  ],
                ),
              ),
              Text('\u203a', style: MirrorText.body(MirrorColors.inkAlpha(0.35))),
            ],
          ),
        ),
      ),
    );
  }
}
