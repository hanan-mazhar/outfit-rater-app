import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/archive_item.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/fit_thumbnail.dart';
import '../../widgets/mirror_widgets.dart';
import '../verdict/verdict_screen.dart';

const List<String> _kWeekdayAbbrev = [
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
  'SUN',
];

/// Long-pressing a fit deletes it — confirmed first, since a rating can't
/// be recovered once the record is gone.
Future<void> _confirmDelete(
  BuildContext context,
  HistoryViewModel vm,
  ArchiveItem item,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: MirrorColors.paper,
      title: Text(
        'Delete this fit?',
        style: MirrorText.h2Tight(MirrorColors.ink),
      ),
      content: Text(
        'Its score and notes will be removed from your closet. This cannot be undone.',
        style: MirrorText.bodySmall(MirrorColors.inkBody),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Cancel',
            style: MirrorText.buttonSmall(MirrorColors.inkBody),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Delete',
            style: MirrorText.buttonSmall(MirrorColors.terracotta),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await vm.deleteItem(item);
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // HistoryViewModel is provided once at the app root (see mirror_app.dart)
    // rather than created here, so a fit saved from the pushed Verdict
    // screen shows up here immediately — this screen and Verdict both read
    // the same instance instead of each tracking its own copy.
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      body: SafeArea(
        child: Consumer<HistoryViewModel>(
          builder: (context, vm, _) {
            // A cloud save/delete that failed leaves the fit correct
            // locally, but the user should still hear about it.
            if (vm.syncError != null) {
              final message = vm.syncError!;
              vm.clearSyncError();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(message)));
              });
            }
            final strongest = vm.strongestArea;
            final weakest = vm.weakestArea;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Your fits',
                        style: MirrorText.sectionTitle(MirrorColors.ink),
                      ),
                      SizedBox(
                        width: 150,
                        child: MirrorSegmentedControl(
                          options: const ['7d', '30d', 'All'],
                          selected: vm.period,
                          onSelect: vm.setPeriod,
                          compact: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: MirrorColors.ink,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AVERAGE · ${vm.period}',
                              style: MirrorText.overline(
                                MirrorColors.paperAlpha(0.82),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  vm.average,
                                  style: MirrorText.scoreCompact(
                                    MirrorColors.paper,
                                  ),
                                ),
                                if (vm.delta.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 8,
                                      left: 8,
                                    ),
                                    child: Text(
                                      vm.delta,
                                      style: MirrorText.labelMedium(
                                        MirrorColors.paperAlpha(0.85),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 64,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: vm.sparkValues
                                .map(
                                  (v) => Padding(
                                    padding: const EdgeInsets.only(left: 5),
                                    child: Container(
                                      width: 10,
                                      height: (v / 10) * 64,
                                      decoration: BoxDecoration(
                                        color: v >= 8.4
                                            ? MirrorColors.paper
                                            : MirrorColors.paperAlpha(0.34),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'STRONGEST AREA',
                          labelColor: MirrorColors.inkMuted,
                          value: strongest.$1,
                          sub: strongest.$2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'WEAK SPOT',
                          labelColor: MirrorColors.terracotta,
                          value: weakest.$1,
                          sub: weakest.$2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'RECENT',
                        style: MirrorText.overline(MirrorColors.inkSoft),
                      ),
                      if (vm.savedItems.isNotEmpty)
                        Text(
                          'hold to delete',
                          style: MirrorText.bodySmall(
                            MirrorColors.inkAlpha(0.45),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (vm.savedItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      decoration: BoxDecoration(
                        color: MirrorColors.inkFaint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          'No fits saved yet — rate one to see it here.',
                          style: MirrorText.bodySmall(MirrorColors.inkSoft),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: vm.savedItems.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 3 / 4,
                          ),
                      itemBuilder: (context, i) {
                        final item = vm.savedItems[i];
                        final score = item.analysis.scoreOutOf10
                            .toStringAsFixed(1);
                        final day = _kWeekdayAbbrev[item.date.weekday - 1];
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onLongPress: () =>
                                _confirmDelete(context, vm, item),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => VerdictScreen(
                                  analysis: item.analysis,
                                  imageFile: item.outfitImagePath.isEmpty
                                      ? null
                                      : File(item.outfitImagePath),
                                  imageUrl: item.imageUrl,
                                  occasion: item.occasion,
                                  // Already saved — reopening it should just
                                  // return here, never save a duplicate.
                                  onDone: () => Navigator.of(context).pop(),
                                ),
                              ),
                            ),
                            child: StripedPlaceholder(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  FitThumbnail(item: item),
                                  Positioned(
                                    left: 6,
                                    bottom: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: MirrorColors.ink.withValues(
                                          alpha: 0.86,
                                        ),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        score,
                                        style: MirrorText.labelSmall(
                                          MirrorColors.paper,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 6,
                                    top: 6,
                                    child: Text(
                                      day,
                                      style: MirrorText.metaMono(
                                        MirrorColors.inkSoft,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final Color labelColor;
  final String value;
  final String sub;
  const _StatCard({
    required this.label,
    required this.labelColor,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MirrorColors.inkFaint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: MirrorText.overline(labelColor)),
          const SizedBox(height: 7),
          Text(value, style: MirrorText.valueMedium(MirrorColors.ink)),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(sub, style: MirrorText.bodySmall(MirrorColors.inkBody)),
          ],
        ],
      ),
    );
  }
}
