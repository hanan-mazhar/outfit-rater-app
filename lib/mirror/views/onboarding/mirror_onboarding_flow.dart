import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../models/style_profile.dart';
import '../../services/camera_service.dart';
import '../../services/style_profile_service.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/mirror_onboarding_viewmodel.dart';
import '../../viewmodels/notification_prefs_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';
import '../root/root_shell.dart';

/// The full 4-step onboarding sequence (2a → 2d in the design spec):
/// promise → goals → fit preference/camera permission → summary handoff.
class MirrorOnboardingFlow extends StatelessWidget {
  const MirrorOnboardingFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MirrorOnboardingViewModel(),
      child: Scaffold(
        backgroundColor: MirrorColors.paper,
        body: SafeArea(
          child: Consumer<MirrorOnboardingViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  // Persistent header — kept mounted across steps so the
                  // dots genuinely animate as the flow moves, instead of
                  // snapping (a new dots widget per step can't animate).
                  Padding(
                    padding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
                    child: _TopBar(step: vm.step),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(vm.step),
                        child: switch (vm.step) {
                          0 => const _StepPromise(),
                          1 => const _StepGender(),
                          2 => const _StepGoals(),
                          3 => const _StepFitPreference(),
                          _ => const _StepSummary(),
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---- Hero image carousel — before/after swipe, used on step 0 only ----
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel();

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final PageController _controller = PageController();
  int _page = 0;
  Timer? _autoPlayTimer;

  static const List<String> _images = [
    'assets/images/onboarding_hero.png',
    'assets/images/onboarding_hero_before.png',
    'assets/images/onboarding_hero_after.png',
  ];
  static const List<String> _captions = ['getting ready', 'before', 'after'];

  @override
  void initState() {
    super.initState();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final next = (_page + 1) % _images.length;
      _controller.animateToPage(next, duration: const Duration(milliseconds: 420), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: MirrorColors.ink.withValues(alpha: 0.08), width: 1),
        boxShadow: [
          // Tight, dark contact shadow — reads as "lifted" close to the card.
          BoxShadow(
            color: MirrorColors.ink.withValues(alpha: 0.26),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
          // Wide, soft ambient shadow — the actual elevation.
          BoxShadow(
            color: MirrorColors.ink.withValues(alpha: 0.18),
            blurRadius: 44,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _images.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Image.asset(
                _images[i],
                // Source images are pre-composed to the card's 4:5 ratio
                // (subject full-size, blurred fill around it), so cover
                // fills the card edge-to-edge without cropping the person.
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const StripedPlaceholder(borderRadius: BorderRadius.zero),
              ),
            ),
            // Bottom scrim so the card reads as a designed photo frame,
            // and so the caption + dots stay legible over any photo.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 92,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0x6B17140F), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 16,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Container(
                  key: ValueKey(_page),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: MirrorColors.darkBg.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(_captions[_page], style: MirrorText.labelMedium(MirrorColors.paper)),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Center(child: _CarouselDots(index: _page, count: _images.length)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small paper-tinted dots for the hero carousel — separate from
/// [MirrorStepDots] because these sit on a photo, not the paper background,
/// so they need light-on-dark contrast instead of ink-on-paper.
class _CarouselDots extends StatelessWidget {
  final int index;
  final int count;
  const _CarouselDots({required this.index, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? MirrorColors.paper : MirrorColors.paper.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int step;
  const _TopBar({required this.step});

  @override
  Widget build(BuildContext context) {
    final isLastStep = step == 4;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        MirrorStepDots(step: step, count: 5),
        AnimatedOpacity(
          opacity: isLastStep ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: GestureDetector(
            onTap: isLastStep
                ? null
                : () async {
                    final vm = context.read<MirrorOnboardingViewModel>();
                    await StyleProfileService().save(StyleProfile(
                          gender: vm.gender,
                          primaryStyle: vm.primaryStyle,
                          preferredSilhouettes: [vm.fitPref],
                          focusAreas: vm.goals.toList(),
                        ));
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const RootShell(autoOpenCapture: true)),
                    );
                  },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text('Skip', style: MirrorText.labelMedium(MirrorColors.inkAlpha(0.62))),
            ),
          ),
        ),
      ],
    );
  }
}

// ---- 2a — the promise ----
class _StepPromise extends StatelessWidget {
  const _StepPromise();

  @override
  Widget build(BuildContext context) {
    final vm = context.read<MirrorOnboardingViewModel>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MIRROR', style: MirrorText.overlineWide(MirrorColors.terracotta)),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              style: MirrorText.h2Tight(MirrorColors.ink),
              children: [
                const TextSpan(text: 'An honest second opinion, in four seconds.'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 310,
            child: Text(
              'Snap the fit in the mirror. Mirror scores it out of ten, breaks down fit, colour, occasion and '
              'proportion, then names the one thing to change.',
              style: MirrorText.body(MirrorColors.inkSoft),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(child: _HeroCarousel()),
          const SizedBox(height: 20),
          MirrorPrimaryButton(label: 'Get started', onPressed: vm.next),
          const SizedBox(height: 12),
          Center(
            child: Text('3 ratings free · no account needed', style: MirrorText.bodySmall(MirrorColors.inkSoft)),
          ),
        ],
      ),
    );
  }
}

// ---- 2a-2 — gender (drives how Gemini phrases fit/garment feedback) ----
class _StepGender extends StatelessWidget {
  const _StepGender();

  @override
  Widget build(BuildContext context) {
    return Consumer<MirrorOnboardingViewModel>(
      builder: (context, vm, _) => Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Who are we styling?', style: MirrorText.h2(MirrorColors.ink)),
            const SizedBox(height: 12),
            SizedBox(
              width: 300,
              child: Text(
                "Shapes how I phrase fit and garment suggestions. You can change this later.",
                style: MirrorText.body(MirrorColors.inkSoft),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: kGenderOptions
                  .map((g) => MirrorPill(label: g, selected: vm.gender == g, onTap: () => vm.setGender(g)))
                  .toList(),
            ),
            const Spacer(),
            MirrorPrimaryButton(
              label: vm.isEditing ? 'Save' : 'Continue',
              onPressed: vm.next,
            ),
          ],
        ),
      ),
    );
  }
}

// ---- 2b — goals (multi-select) ----
class _StepGoals extends StatelessWidget {
  const _StepGoals();

  @override
  Widget build(BuildContext context) {
    return Consumer<MirrorOnboardingViewModel>(
      builder: (context, vm, _) => Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('What should I be judging you against?', style: MirrorText.h2(MirrorColors.ink)),
            const SizedBox(height: 12),
            SizedBox(
              width: 300,
              child: Text(
                'Pick any that apply. This changes what the critique focuses on, not how hard it scores.',
                style: MirrorText.body(MirrorColors.inkSoft),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: kAllGoals
                  .map((g) => MirrorPill(label: g, selected: vm.goals.contains(g), onTap: () => vm.toggleGoal(g)))
                  .toList(),
            ),
            const SizedBox(height: 26),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: MirrorColors.inkFaint, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WITH YOUR PICKS', style: MirrorText.overline(MirrorColors.inkMuted)),
                  const SizedBox(height: 9),
                  Text(vm.goalPreviewText, style: MirrorText.body(MirrorColors.ink)),
                ],
              ),
            ),
            const Spacer(),
            MirrorPrimaryButton(label: vm.goalCtaLabel, onPressed: vm.next),
          ],
        ),
      ),
    );
  }
}

// ---- 2c — fit preference + camera permission ----
class _StepFitPreference extends StatelessWidget {
  const _StepFitPreference();

  @override
  Widget build(BuildContext context) {
    return Consumer<MirrorOnboardingViewModel>(
      builder: (context, vm, _) => Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text("Two things and I'm accurate.", style: MirrorText.h2(MirrorColors.ink)),
            const SizedBox(height: 20),
            // Scrollable — the fit + style personality sections together
            // are taller than one screen on smaller phones.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 170,
                    child: StripedPlaceholder(
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(color: MirrorColors.ink, width: 1.5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                            // Full-body silhouette centered top-to-bottom in
                            // the frame — illustrates "head to shoes".
                            const Positioned.fill(
                              child: Center(
                                child: Icon(
                                  Icons.accessibility_new_rounded,
                                  size: 70,
                                  color: MirrorColors.ink,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: _DarkPill(text: 'head to shoes', small: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 170,
                    child: StripedPlaceholder(
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Stack(
                          children: [
                            // Sun-with-slash — the "not backlit" cue —
                            // paired with a full-bleed frame corner marks
                            // ("not cropped").
                            const Positioned.fill(
                              child: Center(
                                child: Icon(
                                  Icons.wb_sunny_rounded,
                                  size: 46,
                                  color: MirrorColors.terracotta,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Center(
                                child: Transform.rotate(
                                  angle: -0.78,
                                  child: Container(
                                    width: 58,
                                    height: 2.4,
                                    color: MirrorColors.ink.withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: CustomPaint(painter: _CornerMarksPainter()),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: _PaperPill(text: 'not cropped, not backlit'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('HOW DO YOU USUALLY WEAR THINGS?', style: MirrorText.overline(MirrorColors.inkMuted)),
            const SizedBox(height: 10),
            MirrorSegmentedControl(
              options: const ['Relaxed', 'Regular', 'Tailored'],
              selected: vm.fitPref,
              onSelect: vm.setFitPref,
            ),
            const SizedBox(height: 10),
            Text(vm.fitNote, style: MirrorText.bodySmall(MirrorColors.inkSoft)),
            const SizedBox(height: 22),
            Text("WHAT'S YOUR STYLE?", style: MirrorText.overline(MirrorColors.inkMuted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kStylePersonalities
                  .map((s) => MirrorPill(
                        label: s,
                        selected: vm.primaryStyle == s,
                        onTap: () => vm.setPrimaryStyle(s),
                      ))
                  .toList(),
            ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            MirrorPrimaryButton(
              label: vm.fitPrefCtaLabel,
              onPressed: () async {
                // Primed here so the OS permission dialog is already
                // resolved by the time the capture screen opens its own
                // live feed — never blocks onboarding on the outcome.
                await CameraService().primePermission();
                vm.next();
              },
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Photos stay on your device unless you save them',
                style: MirrorText.bodySmall(MirrorColors.inkSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- 2d — summary + handoff ----
class _StepSummary extends StatelessWidget {
  const _StepSummary();

  @override
  Widget build(BuildContext context) {
    return Consumer<MirrorOnboardingViewModel>(
      builder: (context, vm, _) {
        final rows = [
          ('GENDER', vm.gender.isEmpty ? 'Not specified' : vm.gender, () => vm.editStep(1)),
          (
            'FOCUS',
            vm.goals.isNotEmpty ? vm.goals.join(', ') : 'Standard breakdown',
            () => vm.editStep(2),
          ),
          ('USUAL FIT', vm.fitPref, () => vm.editStep(3)),
          ('STYLE', vm.primaryStyle, () => vm.editStep(3)),
          (
            'FREE RATINGS',
            '${AuthGateViewModel.freeRatingsLimit} of ${AuthGateViewModel.freeRatingsLimit} remaining',
            null,
          ),
        ];
        final nudge = context.watch<NotificationPrefsViewModel>();
        return Padding(
          padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text("You're set. Go stand in front of a mirror.", style: MirrorText.h2Tight(MirrorColors.ink)),
              const SizedBox(height: 22),
              // Scrollable — five summary rows plus the nudge card no
              // longer reliably fit above the button on shorter screens.
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: rows
                      .map((r) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                            margin: const EdgeInsets.only(bottom: 1),
                            color: MirrorColors.inkFaint,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.$1, style: MirrorText.overline(MirrorColors.inkMuted)),
                                      const SizedBox(height: 6),
                                      Text(r.$2, style: MirrorText.valueMedium(MirrorColors.ink)),
                                    ],
                                  ),
                                ),
                                if (r.$3 != null)
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: r.$3,
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                        child: Text('Edit', style: MirrorText.buttonSmall(MirrorColors.terracotta)),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: BoxDecoration(
                  color: MirrorColors.terracottaAlpha(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () async {
                            final picked = await showTimePicker(context: context, initialTime: nudge.time);
                            if (picked != null) nudge.setTime(picked);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Daily nudge at ${nudge.timeLabel}', style: MirrorText.valueMedium(MirrorColors.ink)),
                              const SizedBox(height: 5),
                              Text(
                                "One reminder while you're getting dressed. Tap to change the time.",
                                style: MirrorText.bodySmall(MirrorColors.inkSoft),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: nudge.toggle,
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        width: 50,
                        height: 30,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: nudge.enabled ? MirrorColors.ink : MirrorColors.inkAlpha(0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        alignment: nudge.enabled ? Alignment.centerRight : Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(color: MirrorColors.paper, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text('3 FREE RATINGS READY', style: MirrorText.overline(MirrorColors.inkMuted)),
              ),
              const SizedBox(height: 12),
              MirrorPrimaryButton(
                label: 'Rate my first fit',
                onPressed: () async {
                  await StyleProfileService().save(StyleProfile(
                        gender: vm.gender,
                        primaryStyle: vm.primaryStyle,
                        preferredSilhouettes: [vm.fitPref],
                        focusAreas: vm.goals.toList(),
                      ));
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const RootShell(autoOpenCapture: true)),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DarkPill extends StatelessWidget {
  final String text;
  final bool small;
  const _DarkPill({required this.text, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 11, vertical: small ? 5 : 7),
      decoration: BoxDecoration(color: MirrorColors.ink, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: MirrorText.labelSmall(MirrorColors.paper)),
    );
  }
}

class _PaperPill extends StatelessWidget {
  final String text;
  const _PaperPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: MirrorColors.paperAlpha(0.9), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: MirrorText.labelSmall(MirrorColors.inkSoft)),
    );
  }
}

/// Four corner viewfinder marks — reinforces "not cropped" (the whole
/// frame is kept, like a camera guide) on the fit-preference reference card.
class _CornerMarksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const len = 14.0;
    final paint = Paint()
      ..color = MirrorColors.ink.withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // top-left
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    // top-right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    // bottom-left
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), paint);
    // bottom-right
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - len, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - len), paint);
  }

  @override
  bool shouldRepaint(covariant _CornerMarksPainter oldDelegate) => false;
}
