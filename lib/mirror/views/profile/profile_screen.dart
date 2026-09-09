import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';
import '../auth/auth_screen.dart';
import '../paywall/paywall_screen.dart';
import 'help_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_screen.dart';
import 'terms_screen.dart';

void _comingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Coming soon.')));
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthGateViewModel>();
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
                  Text(
                    'Profile',
                    style: MirrorText.sectionTitle(MirrorColors.ink),
                  ),
                  const SizedBox(height: 20),
                  _AccountRow(auth: auth),
                  const SizedBox(height: 20),
                  _SubscriptionCard(vm: vm, auth: auth),
                  const SizedBox(height: 26),
                  Text(
                    'SETTINGS',
                    style: MirrorText.overline(MirrorColors.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        _NavRow(
                          label: 'Notifications',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NotificationSettingsScreen(),
                            ),
                          ),
                        ),
                        _NavRow(
                          label: 'Privacy & photo storage',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PrivacyScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'SUPPORT',
                    style: MirrorText.overline(MirrorColors.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        _NavRow(
                          label: 'Restore purchases',
                          onTap: () => _comingSoon(context),
                        ),
                        _NavRow(
                          label: 'Terms & privacy policy',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TermsScreen(),
                            ),
                          ),
                        ),
                        _NavRow(
                          label: 'Help & feedback',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const HelpScreen(),
                            ),
                          ),
                        ),
                        if (auth.isLoggedIn)
                          _NavRow(
                            label: 'Sign out',
                            danger: true,
                            showChevron: false,
                            onTap: () async {
                              await auth.logout();
                              if (!context.mounted) return;
                              Navigator.of(context).popUntil((r) => r.isFirst);
                            },
                          )
                        else
                          _NavRow(
                            label: 'Log in',
                            showChevron: false,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AuthScreen(
                                  initialMode: AuthMode.logIn,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Mirror · v1.0.0',
                      style: MirrorText.metaMono(MirrorColors.inkAlpha(0.35)),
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

class _AccountRow extends StatelessWidget {
  final AuthGateViewModel auth;
  const _AccountRow({required this.auth});

  @override
  Widget build(BuildContext context) {
    final email = auth.userEmail;
    // Real display name when sign-up captured one; otherwise fall back to
    // the email's local part, then to Guest when signed out.
    final name =
        auth.userName ??
        (email != null && email.isNotEmpty ? email.split('@').first : 'Guest');
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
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
                Center(
                  child: Text(
                    initial,
                    style: MirrorText.h2Tight(MirrorColors.inkSoft),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: MirrorText.valueMedium(MirrorColors.ink)
                    .copyWith(fontSize: 17),
              ),
              const SizedBox(height: 3),
              Text(
                email ?? 'Not signed in yet',
                style: MirrorText.bodySmall(MirrorColors.inkBody),
              ),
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
  final AuthGateViewModel auth;
  const _SubscriptionCard({required this.vm, required this.auth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MirrorColors.ink,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SUBSCRIPTION',
                style: MirrorText.overline(MirrorColors.paperAlpha(0.82)),
              ),
              if (vm.isPro)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: MirrorColors.terracotta,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'PRO',
                    style: MirrorText.labelSmall(Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            vm.isPro ? 'Mirror Pro · ${vm.plan}' : 'Free plan',
            style: MirrorText.h2Tight(MirrorColors.paper)
                .copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            vm.isPro
                ? vm.renewalLabel.isNotEmpty
                      ? vm.renewalLabel
                      : 'Unlimited ratings, every day'
                : auth.isLoggedIn
                ? '${auth.freeRatingsUsed} ratings so far · unlimited as a member'
                : '${auth.freeRatingsUsed} of ${AuthGateViewModel.freeRatingsLimit} free ratings used',
            style: MirrorText.bodySmall(MirrorColors.paperAlpha(0.75)),
          ),
          const SizedBox(height: 16),
          if (vm.isPro)
            MirrorPaperButton(
              label: 'Manage subscription',
              onPressed: () => _comingSoon(context),
            )
          else
            MirrorPrimaryButton(
              label: 'Upgrade to Pro',
              height: 48,
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PaywallScreen())),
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
  const _NavRow({
    required this.label,
    required this.onTap,
    this.danger = false,
    this.showChevron = true,
  });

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
                  style: MirrorText.valueMedium(
                    danger ? MirrorColors.terracotta : MirrorColors.ink,
                  ),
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
