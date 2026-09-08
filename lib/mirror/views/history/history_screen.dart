import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HistoryViewModel(),
      child: Scaffold(
        backgroundColor: MirrorColors.paper,
        body: SafeArea(
          child: Consumer<HistoryViewModel>(
            builder: (context, vm, _) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Your fits', style: MirrorText.sectionTitle(MirrorColors.ink)),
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
                    decoration: BoxDecoration(color: MirrorColors.ink, borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AVERAGE · ${vm.period}', style: MirrorText.overline(MirrorColors.paperAlpha(0.82))),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(vm.average, style: MirrorText.scoreCompact(MirrorColors.paper)),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8, left: 8),
                                  child: Text(vm.delta, style: MirrorText.labelMedium(MirrorColors.paperAlpha(0.85))),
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
                                .map((v) => Padding(
                                      padding: const EdgeInsets.only(left: 5),
                                      child: Container(
                                        width: 10,
                                        height: (v / 10) * 64,
                                        decoration: BoxDecoration(
                                          color: v >= 8.4 ? MirrorColors.paper : MirrorColors.paperAlpha(0.34),
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                      ),
                                    ))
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
                          label: 'BEST COLOR',
                          labelColor: MirrorColors.inkMuted,
                          value: 'Olive & ecru',
                          sub: 'avg 8.9 across 6 fits',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'WEAK SPOT',
                          labelColor: MirrorColors.terracotta,
                          value: 'Hem length',
                          sub: 'flagged in 4 of 12',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text('RECENT', style: MirrorText.overline(MirrorColors.inkSoft)),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: kDemoHistory.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 3 / 4,
                    ),
                    itemBuilder: (context, i) {
                      final h = kDemoHistory[i];
                      return StripedPlaceholder(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            Positioned(
                              left: 6,
                              bottom: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                decoration: BoxDecoration(
                                  color: MirrorColors.ink.withValues(alpha: 0.86),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(h.score, style: MirrorText.labelSmall(MirrorColors.paper)),
                              ),
                            ),
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Text(h.day, style: MirrorText.metaMono(MirrorColors.inkSoft)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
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
  const _StatCard({required this.label, required this.labelColor, required this.value, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: MirrorColors.inkFaint, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: MirrorText.overline(labelColor)),
          const SizedBox(height: 7),
          Text(value, style: MirrorText.valueMedium(MirrorColors.ink)),
          const SizedBox(height: 4),
          Text(sub, style: MirrorText.bodySmall(MirrorColors.inkBody)),
        ],
      ),
    );
  }
}
