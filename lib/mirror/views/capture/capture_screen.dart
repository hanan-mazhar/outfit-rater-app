import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../models/archive_item.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/capture_viewmodel.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/mirror_widgets.dart';
import '../verdict/verdict_screen.dart';

/// Screen 1b — camera framing guide, occasion picker, shutter, and the
/// "Reading your fit…" analyzing overlay. On completion it pushes the
/// tabbed Verdict screen (1e), per the design's own suggested next step.
///
/// Restyled to a light, iOS 26 "Liquid Glass" treatment: every control
/// sits on a frosted, translucent surface (blur + soft border + gentle
/// shadow) instead of the old flat dark scrim.
///
/// A `StatefulWidget` (rather than the original `StatelessWidget`) so the
/// live camera feed can be opened once in [initState] and properly paused
/// on `didChangeAppLifecycleState` — a backgrounded app holding an open
/// `CameraController` throws on resume otherwise.
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> with WidgetsBindingObserver {
  final CaptureViewModel _vm = CaptureViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vm.initCamera();
    _vm.loadStyleProfile();
    _vm.loadLatestGalleryThumbnail();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        _vm.disposeCamera();
      case AppLifecycleState.resumed:
        _vm.initCamera();
        _vm.loadLatestGalleryThumbnail();
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: MirrorColors.paper,
        body: Consumer<CaptureViewModel>(
          builder: (context, vm, _) {
            if (vm.error != null) {
              final message = vm.error!;
              vm.clearError();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
              });
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                // Backdrop — the live camera feed shown sharp inside the
                // frame, blurred out and stretched full-bleed, instead of
                // a flat paper fill. Visible continuously, whether or not
                // a shot has been taken yet.
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                  child: vm.cameraReady
                      ? _CameraFeedCover(controller: vm.cameraController!)
                      : const StripedPlaceholder(dark: false),
                ),
                // Light wash so the glass controls on top stay legible.
                Container(color: MirrorColors.paper.withValues(alpha: 0.35)),
                if (vm.phase == CapturePhase.framing)
                  _FramingOverlay(
                    vm: vm,
                    // Bound to this Consumer's own context, which stays
                    // mounted for the whole screen — not the framing
                    // overlay's context, which unmounts the instant
                    // capture flips the phase to `analyzing`.
                    onCaptured: () {
                      // The analysis just finished — this is the moment a
                      // "rating" actually happened, so it's what counts
                      // against the free limit (not opening the camera,
                      // not saving to the closet afterwards).
                      context.read<AuthGateViewModel>().recordRatingCompleted();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VerdictScreen(
                            occasion: vm.occasion,
                            analysis: vm.analysis!,
                            imageFile: vm.outfitImage,
                            // Retake: back to this same capture session,
                            // reset so the framing overlay shows again.
                            onRetake: () {
                              Navigator.of(context).pop();
                              vm.reset();
                            },
                            // Save to closet: the rating is done — record
                            // it in history (so it shows up in "Your Fits")
                            // then exit the capture flow back to whichever
                            // tab launched it.
                            onDone: () {
                              context.read<HistoryViewModel>().addItem(ArchiveItem(
                                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                                    outfitImagePath: vm.outfitImage!.path,
                                    analysis: vm.analysis!,
                                    occasion: vm.occasion,
                                    date: DateTime.now(),
                                  ));
                              Navigator.of(context).popUntil((r) => r.isFirst);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                if (vm.phase == CapturePhase.analyzing) _AnalyzingOverlay(vm: vm),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Cover-fits a live [CameraController]'s feed into whatever space it's
/// given — `previewSize` comes back in the sensor's native (landscape)
/// orientation, so width/height are swapped before the `BoxFit.cover`.
/// The same controller can safely back more than one of these at once
/// (e.g. a blurred backdrop copy and a sharp framed copy) since each is
/// just a texture read, not a second camera session.
class _CameraFeedCover extends StatelessWidget {
  final CameraController controller;
  const _CameraFeedCover({required this.controller});

  @override
  Widget build(BuildContext context) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) return const StripedPlaceholder(dark: false);
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(controller),
      ),
    );
  }
}

/// A frosted "Liquid Glass" surface: blurred backdrop, translucent paper
/// fill, a hairline highlight border, and a soft ambient shadow. This is
/// the one recurring material every control on this screen is built from.
class _Glass extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double blur;
  final double opacity;

  const _Glass({
    required this.child,
    required this.borderRadius,
    this.blur = 26,
    this.opacity = 0.62,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: MirrorColors.paper.withValues(alpha: opacity),
            borderRadius: borderRadius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2),
            boxShadow: [
              BoxShadow(color: MirrorColors.ink.withValues(alpha: 0.10), blurRadius: 22, offset: const Offset(0, 10)),
              BoxShadow(color: Colors.white.withValues(alpha: 0.65), blurRadius: 1, offset: const Offset(0, 1)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _FramingOverlay extends StatelessWidget {
  final CaptureViewModel vm;
  final VoidCallback onCaptured;
  const _FramingOverlay({required this.vm, required this.onCaptured});

  @override
  Widget build(BuildContext context) {
    // Laid out as clearly separated sections, top to bottom, rather than
    // free-floating overlaps: guidance label, then the capture frame
    // (pushed up, given the most room), then the occasion picker on its
    // own, then the bottom control row — each with real breathing room
    // between it and its neighbours.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          children: [
            // 1. Guidance label — its own row, separate from the frame.
            _Glass(
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text('Full body · light from the front', style: MirrorText.bodyMedium(MirrorColors.inkBody)),
              ),
            ),
            const SizedBox(height: 14),
            // 2. Capture frame — pushed toward the top, this is where the
            // phone camera actually reads the shot. The live feed (photo)
            // renders inside this frame, not full-bleed behind everything.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.4),
                      boxShadow: [
                        BoxShadow(color: MirrorColors.ink.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (vm.cameraReady)
                          _CameraFeedCover(controller: vm.cameraController!)
                        else
                          const StripedPlaceholder(dark: false),
                        if (vm.cameraError != null)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                vm.cameraError!,
                                textAlign: TextAlign.center,
                                style: MirrorText.bodyMedium(MirrorColors.inkBody),
                              ),
                            ),
                          )
                        else if (!vm.cameraReady)
                          Center(
                            child: Text('camera feed', style: MirrorText.metaMono(MirrorColors.inkAlpha(0.42))),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 3. Occasion picker — its own separate glass bar, well below
            // the capture frame.
            _Glass(
              borderRadius: BorderRadius.circular(99),
              blur: 20,
              opacity: 0.5,
              child: Padding(
                padding: const EdgeInsets.all(6),
                // Scrollable rather than wrapping — there are enough
                // occasions now that a multi-row Wrap would balloon the
                // bar's height and crowd the frame above it.
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kOccasions.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, i) {
                      final o = kOccasions[i];
                      return MirrorPill(
                        label: o,
                        selected: vm.occasion == o,
                        onTap: () => vm.selectOccasion(o),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // 4. Bottom control row — gallery pick, shutter, zoom.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Glass(
                  borderRadius: BorderRadius.circular(14),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => vm.captureFromGallery(onCaptured),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: MirrorColors.ink.withValues(alpha: 0.22), width: 1.2),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.all(Radius.circular(13)),
                            child: vm.latestGalleryThumbnail != null
                                ? Image.file(vm.latestGalleryThumbnail!, fit: BoxFit.cover)
                                : const StripedPlaceholder(dark: false, child: SizedBox.expand()),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _ShutterButton(
                  onTap: () => vm.captureFromCamera(onCaptured),
                ),
                _ZoomButton(vm: vm),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Zoom control — tapping cycles through the phone's lenses/zoom steps
/// (0.5× ultra-wide → 1× → 2× → 3×), same as swiping the zoom dial in a
/// native camera app. Border matches the gallery thumbnail's light-black
/// outline so the two secondary controls read as a pair.
class _ZoomButton extends StatelessWidget {
  final CaptureViewModel vm;
  const _ZoomButton({required this.vm});

  @override
  Widget build(BuildContext context) {
    return _Glass(
      borderRadius: BorderRadius.circular(99),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: vm.cycleZoom,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: MirrorColors.ink.withValues(alpha: 0.22), width: 1.2),
            ),
            child: Center(
              child: Text(vm.zoomLabel, style: MirrorText.metaMono(MirrorColors.inkBody)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shutter — a glass ring around a solid terracotta core, with the same
/// slight press-down feedback the original had.
class _ShutterButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ShutterButton({required this.onTap});

  @override
  State<_ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<_ShutterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        splashColor: MirrorColors.terracotta.withValues(alpha: 0.18),
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: MirrorColors.paper.withValues(alpha: 0.55),
              border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 4),
              boxShadow: [
                BoxShadow(color: MirrorColors.ink.withValues(alpha: 0.14), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MirrorColors.terracottaButton,
                  boxShadow: [
                    BoxShadow(color: MirrorColors.terracotta.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 4)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyzingOverlay extends StatelessWidget {
  final CaptureViewModel vm;
  const _AnalyzingOverlay({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-bleed light glass scrim over the frame.
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(color: MirrorColors.paper.withValues(alpha: 0.45)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _Glass(
              borderRadius: BorderRadius.circular(24),
              blur: 30,
              opacity: 0.72,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Reading your fit…', style: MirrorText.h2Tight(MirrorColors.ink)),
                    const SizedBox(height: 20),
                    ...vm.analyzingSteps.map((label) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: MirrorText.bodyMedium(MirrorColors.inkMuted)),
                              const SizedBox(height: 7),
                              const _AnimatedLoadBar(),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedLoadBar extends StatefulWidget {
  const _AnimatedLoadBar();

  @override
  State<_AnimatedLoadBar> createState() => _AnimatedLoadBarState();
}

class _AnimatedLoadBarState extends State<_AnimatedLoadBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 3,
        color: MirrorColors.inkAlpha(0.10),
        alignment: Alignment.centerLeft,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => FractionallySizedBox(
            widthFactor: _controller.value,
            child: Container(height: 3, color: MirrorColors.terracotta),
          ),
        ),
      ),
    );
  }
}
