import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';
import '../paywall/paywall_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(),
      child: Scaffold(
        backgroundColor: MirrorColors.paper,
        body: SafeArea(
          bottom: false,
          child: Consumer<ProfileViewModel>(
            builder: (context, vm, _) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile', style: MirrorText.sectionTitle(MirrorColors.ink)),
                  const SizedBox(height: 20),
                  _AccountRow(vm: vm),
                  const SizedBox(height: 20),
                  _SubscriptionCard(vm: vm),
                  const SizedBox(height: 26),
                  Text('SETTINGS', style: MirrorText.overline(MirrorColors.inkSoft)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        _ToggleRow(
                          label: 'Daily nudge at 7:40am',
                          sub: "One reminder while you're getting dressed.",
                          value: vm.dailyNudge,
                          onChanged: (_) => vm.toggleNudge(),
                        ),
                        _NavRow(label: 'Notifications', onTap: () {}),
                        _NavRow(label: 'Privacy & photo storage', onTap: () {}),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('SUPPORT', style: MirrorText.overline(MirrorColors.inkSoft)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        _NavRow(label: 'Restore purchases', onTap: () {}),
                        _NavRow(label: 'Terms & privacy policy', onTap: () {}),
                        _NavRow(label: 'Help & feedback', onTap: () {}),
                        _NavRow(label: 'Sign out', onTap: () {}, danger: true, showChevron: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text('Mirror · v1.0.0', style: MirrorText.metaMono(MirrorColors.inkAlpha(0.35))),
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

class _AccountRow extends StatelessWidget {
  final ProfileViewModel vm;
  const _AccountRow({required this.vm});

  @override
  Widget build(BuildContext context) {
    final initial = vm.name.isNotEmpty ? vm.name[0].toUpperCase() : '?';
    return Row(
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const StripedPlaceholder(),
                Center(child: Text(initial, style: MirrorText.h2Tight(MirrorColors.inkSoft))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vm.name, style: MirrorText.valueMedium(MirrorColors.ink).copyWith(fontSize: 17)),
              const SizedBox(height: 3),
              Text(vm.email, style: MirrorText.bodySmall(MirrorColors.inkBody)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dark card mirroring the History tab's "average" card — keeps the
/// subscription status visually consistent with the rest of the app
/// instead of introducing a new surface style.
class _SubscriptionCard extends StatelessWidget {
  final ProfileViewModel vm;
  const _SubscriptionCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: MirrorColors.ink, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SUBSCRIPTION', style: MirrorText.overline(MirrorColors.paperAlpha(0.82))),
              if (vm.isPro)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: MirrorColors.terracotta,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text('PRO', style: MirrorText.labelSmall(Colors.white)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            vm.isPro ? 'Mirror Pro · ${vm.plan}' : 'Free plan',
            style: MirrorText.h2Tight(MirrorColors.paper).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            vm.isPro
                ? vm.renewalLabel.isNotEmpty
                    ? vm.renewalLabel
                    : 'Unlimited ratings, every day'
                : '${vm.ratingsUsed} of ${vm.freeRatingsLimit} free ratings used',
            style: MirrorText.bodySmall(MirrorColors.paperAlpha(0.75)),
          ),
          const SizedBox(height: 16),
          if (vm.isPro)
            MirrorPaperButton(label: 'Manage subscription', onPressed: () {})
          else
            MirrorPrimaryButton(
              label: 'Upgrade to Pro',
              height: 48,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              ),
            ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final String sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.sub, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      margin: const EdgeInsets.only(bottom: 1),
      color: MirrorColors.inkFaint,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: MirrorText.valueMedium(MirrorColors.ink)),
                const SizedBox(height: 4),
                Text(sub, style: MirrorText.bodySmall(MirrorColors.inkSoft)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => onChanged(!value),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 46,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? MirrorColors.ink : MirrorColors.inkAlpha(0.2),
                borderRadius: BorderRadius.circular(99),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: MirrorColors.paper, shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final bool showChevron;
  const _NavRow({required this.label, required this.onTap, this.danger = false, this.showChevron = true});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MirrorColors.inkFaint,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          margin: const EdgeInsets.only(bottom: 1),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: MirrorText.valueMedium(danger ? MirrorColors.terracotta : MirrorColors.ink),
                ),
              ),
              if (showChevron)
                Text('›', style: MirrorText.body(MirrorColors.inkAlpha(0.35))),
            ],
          ),
        ),
      ),
    );
  }
}
