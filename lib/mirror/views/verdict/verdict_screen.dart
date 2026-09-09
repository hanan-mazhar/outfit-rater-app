import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/outfit_analysis.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/verdict_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';

class VerdictScreen extends StatelessWidget {
  final String occasion;
  final OutfitAnalysis analysis;
  final File? imageFile;

  /// Set when the fit was loaded back from the cloud, where the photo
  /// lives at a Cloudinary URL rather than on this device.
  final String? imageUrl;

  /// Called when the user taps "← Retake". Defaults to a plain pop.
  final VoidCallback? onRetake;

  /// Called when the user taps "Save to closet" — the rating is final,
  /// so this should exit the whole capture flow. Defaults to a plain pop.
  final VoidCallback? onDone;

  const VerdictScreen({
    super.key,
    required this.analysis,
    this.occasion = 'Casual',
    this.imageFile,
    this.imageUrl,
    this.onRetake,
    this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VerdictViewModel(analysis: analysis, occasion: occasion),
      child: _VerdictBody(
        onRetake: onRetake,
        onDone: onDone,
        imageFile: imageFile,
        imageUrl: imageUrl,
      ),
    );
  }
}

class _VerdictBody extends StatelessWidget {
  final VoidCallback? onRetake;
  final VoidCallback? onDone;
  final File? imageFile;
  final String? imageUrl;
  const _VerdictBody({
    this.onRetake,
    this.onDone,
    this.imageFile,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VerdictViewModel>();
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      body: Column(
        children: [
          // Photo area with score overlay.
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageFile != null)
                  Image.file(imageFile!, fit: BoxFit.cover)
                else if (imageUrl != null && imageUrl!.isNotEmpty)
                  Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const StripedPlaceholder(),
                  )
                else
                  const StripedPlaceholder(),
                SafeArea(
                  bottom: false,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 22,
                        right: 22,
                        top: 8,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _DarkGlassPill(
                              text: '← Retake',
                              onTap:
                                  onRetake ?? () => Navigator.of(context).pop(),
                            ),
                            _DarkGlassPill(text: vm.occasion),
                          ],
                        ),
                      ),
                      // Clean centered score ring, replacing the old flat
                      // number — matches the reference's dial treatment.
                      Positioned.fill(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: MirrorColors.paper,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33171400),
                                  blurRadius: 24,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ScoreRing(score: vm.score),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Bottom sheet with tabs.
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              decoration: const BoxDecoration(
                color: MirrorColors.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x29171400),
                    blurRadius: 40,
                    offset: Offset(0, -16),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: MirrorColors.inkBorder,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  MirrorSegmentedControl(
                    options: const ['Verdict', 'Breakdown', 'Fixes'],
                    selected: switch (vm.tab) {
                      VerdictTab.verdict => 'Verdict',
                      VerdictTab.breakdown => 'Breakdown',
                      VerdictTab.fixes => 'Fixes',
                    },
                    onSelect: (v) => vm.selectTab(switch (v) {
                      'Breakdown' => VerdictTab.breakdown,
                      'Fixes' => VerdictTab.fixes,
                      _ => VerdictTab.verdict,
                    }),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(child: _TabContent(vm: vm)),
                  ),
                  const SizedBox(height: 16),
                  MirrorPrimaryButton(
                    label: 'Save to closet',
                    onPressed: onDone ?? () => Navigator.of(context).pop(),
                    height: 54,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabContent extends StatelessWidget {
  final VerdictViewModel vm;
  const _TabContent({required this.vm});

  @override
  Widget build(BuildContext context) {
    switch (vm.tab) {
      case VerdictTab.verdict:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              vm.analysis.ratingLabel,
              style: MirrorText.verdictSheet(MirrorColors.ink),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: MirrorColors.inkFaint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“',
                    style: MirrorText.h2(MirrorColors.terracotta)
                        .copyWith(height: 0.6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      vm.analysis.summary,
                      style: MirrorText.verdictQuote(MirrorColors.inkBody),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case VerdictTab.breakdown:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: MirrorColors.inkAlpha(0.035),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MirrorColors.inkBorder),
          ),
          child: Column(
            children: [
              for (int i = 0; i < vm.categories.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: MirrorColors.inkBorder,
                    ),
                  )
                else
                  const SizedBox(height: 14),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == vm.categories.length - 1 ? 14 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CategoryBarRow(
                        name: vm.categories[i].name,
                        fraction: vm.categories[i].fraction,
                        scoreLabel: vm.categories[i].scoreLabel,
                        barColor: vm.categories[i].barColorLight,
                        labelColor: MirrorColors.inkBody,
                        scoreColor: MirrorColors.ink,
                        trackColor: MirrorColors.inkTrack,
                        labelWidth: 88,
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 88),
                        child: Text(
                          vm.categories[i].note,
                          style: MirrorText.bodySmall(MirrorColors.inkSoft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      case VerdictTab.fixes:
        return Column(
          children: vm.fixes
              .map(
                (f) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: MirrorColors.inkAlpha(0.045),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: MirrorColors.terracottaAlpha(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: MirrorColors.terracotta,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.title,
                              style: MirrorText.labelMedium(MirrorColors.ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              f.note,
                              style: MirrorText.bodySmall(MirrorColors.inkBody),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );
    }
  }
}

class _DarkGlassPill extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const _DarkGlassPill({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        splashColor: MirrorColors.paper.withValues(alpha: 0.18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: MirrorColors.darkBg.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(text, style: MirrorText.labelMedium(MirrorColors.paper)),
        ),
      ),
    );
  }
}
