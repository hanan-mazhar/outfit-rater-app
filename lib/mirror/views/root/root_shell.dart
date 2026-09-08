import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../capture/capture_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

/// The app's main 3-tab shell: Your Fits / Home / Profile.
/// Home sits in the middle bump and is the default selected tab.
///
/// Home is a dashboard whose only real job is launching the capture
/// flow — the camera itself is no longer a persistent tab, it's pushed
/// on top and pops back to whichever tab launched it.
///
/// [autoOpenCapture] is for the hand-off straight out of onboarding:
/// the user just tapped "Rate my first fit" / "Skip", so the very first
/// frame they see should still be the camera, exactly as before — the
/// only difference is that Home now sits mounted underneath it, so once
/// that first rating is done they land on the dashboard instead of a
/// dead end. On every later app open this stays false and they simply
/// see Home.
class RootShell extends StatefulWidget {
  final bool autoOpenCapture;
  const RootShell({super.key, this.autoOpenCapture = false});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 1; // Home now lives in the middle bump slot, still selected by default.

  static const _tabs = [
    _TabItem(label: 'Your Fits', icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded),
    _TabItem(label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    _TabItem(label: 'Profile', icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.autoOpenCapture) {
      // Scheduled for after the first frame so RootShell (and Home
      // beneath it) is actually mounted before we push on top of it —
      // pushing during initState/build has no Navigator to push onto yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CaptureScreen()),
        );
      });
    }
  }

  void _goToTab(int i) {
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          const HistoryScreen(),
          HomeScreen(onViewHistory: () => _goToTab(0)),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _index,
        height: 58,
        backgroundColor: Colors.transparent,
        color: MirrorColors.ink,
        buttonBackgroundColor: MirrorColors.terracotta,
        animationDuration: const Duration(milliseconds: 300),
        animationCurve: Curves.easeOutCubic,
        items: _tabs
            .asMap()
            .entries
            .map((e) => _navItem(tab: e.value, selected: e.key == _index))
            .toList(),
        onTap: _goToTab,
      ),
    );
  }

  Widget _navItem({required _TabItem tab, required bool selected}) {
    return _AnimatedNavIcon(tab: tab, selected: selected);
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _TabItem({required this.label, required this.icon, required this.activeIcon});
}

/// Icon + label for one nav slot. Reacts to [selected] flipping with a
/// small bounce on the icon and a fade/slide on the label, instead of
/// the old plain instant swap.
class _AnimatedNavIcon extends StatelessWidget {
  final _TabItem tab;
  final bool selected;
  const _AnimatedNavIcon({required this.tab, required this.selected});

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final color = selected ? MirrorColors.paper : MirrorColors.paperAlpha(0.55);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(selected),
          tween: Tween(begin: selected ? 0.7 : 1.0, end: 1.0),
          duration: _duration,
          curve: Curves.elasticOut,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: AnimatedSwitcher(
            duration: _duration,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: Icon(
              selected ? tab.activeIcon : tab.icon,
              key: ValueKey(selected),
              size: 24,
              color: color,
            ),
          ),
        ),
        AnimatedSize(
          duration: _duration,
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            duration: _duration,
            opacity: selected ? 0 : 1,
            child: selected
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(tab.label, style: MirrorText.labelSmall(color)),
                  ),
          ),
        ),
      ],
    );
  }
}
