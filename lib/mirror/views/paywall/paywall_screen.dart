import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/paywall_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PaywallViewModel(),
      child: Scaffold(
        backgroundColor: MirrorColors.paper,
        body: SafeArea(
          child: Consumer<PaywallViewModel>(
            builder: (context, vm, _) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(color: MirrorColors.inkFaint, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text('×', style: MirrorText.body(MirrorColors.inkSoft)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Scrollable: header + copy + feature list. This is the
                  // part whose length can vary, so it's the part that
                  // should give way (scroll) instead of overflowing —
                  // the plans/CTA/footer below stay fixed and always
                  // visible regardless of screen height or text scale.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MIRROR PRO', style: MirrorText.overlineWide(MirrorColors.terracotta)),
                          const SizedBox(height: 12),
                          Text('Unlimited\nopinions.', style: MirrorText.h2Paywall(MirrorColors.ink)),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: 290,
                            child: Text(
                              "You've used ${AuthGateViewModel.freeRatingsLimit} of ${AuthGateViewModel.freeRatingsLimit} "
                              'free ratings. Pro rates every fit, remembers what works, and tells you what to change.',
                              style: MirrorText.body(MirrorColors.inkSoft),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...kProFeatures.map((f) => Padding(
                                padding: const EdgeInsets.only(bottom: 11),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      margin: const EdgeInsets.only(top: 1),
                                      decoration: BoxDecoration(
                                          color: MirrorColors.terracottaAlpha(0.14), shape: BoxShape.circle),
                                      alignment: Alignment.center,
                                      child: Text('✓', style: MirrorText.labelSmall(MirrorColors.terracotta)),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(child: Text(f, style: MirrorText.bodyMedium(MirrorColors.ink))),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: kPlans.map((p) {
                      final on = vm.plan == p.key;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => vm.selectPlan(p.key),
                          borderRadius: BorderRadius.circular(16),
                          splashColor: MirrorColors.ink.withValues(alpha: 0.08),
                          child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: on ? MirrorColors.inkFaint : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: on ? MirrorColors.ink : MirrorColors.inkBorder, width: on ? 2 : 1),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: on ? MirrorColors.ink : Colors.transparent,
                                  border: Border.all(color: MirrorColors.inkAlpha(0.25), width: 1.5),
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name, style: MirrorText.valueMedium(MirrorColors.ink)),
                                    const SizedBox(height: 4),
                                    Text(p.sub, style: MirrorText.bodySmall(MirrorColors.inkBody)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(p.price, style: MirrorText.valueMedium(MirrorColors.ink)),
                                  if (p.badge.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(p.badge, style: MirrorText.metaMono(MirrorColors.terracotta)),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 4),
                  MirrorPrimaryButton(label: vm.ctaLabel, onPressed: () {}),
                  const SizedBox(height: 12),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Restore', style: MirrorText.bodySmall(MirrorColors.inkAlpha(0.8))),
                        const SizedBox(width: 18),
                        Text('Terms', style: MirrorText.bodySmall(MirrorColors.inkAlpha(0.8))),
                      ],
                    ),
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
