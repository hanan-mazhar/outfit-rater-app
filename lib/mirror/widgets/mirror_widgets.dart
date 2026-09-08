import 'package:flutter/material.dart';

import '../theme/mirror_colors.dart';
import '../theme/mirror_text_styles.dart';

/// Diagonal-stripe placeholder standing in for a real photo — exactly the
/// `repeating-linear-gradient(135deg, ...)` pattern used throughout the
/// spec for camera feed / outfit photo / history-grid placeholders.
class StripedPlaceholder extends StatelessWidget {
  final bool dark;
  final BorderRadius? borderRadius;
  final Widget? child;

  const StripedPlaceholder({super.key, this.dark = false, this.borderRadius, this.child});

  @override
  Widget build(BuildContext context) {
    final colorA = dark ? MirrorColors.stripeDarkA : MirrorColors.stripeA;
    final colorB = dark ? MirrorColors.stripeDarkB : MirrorColors.stripeB;
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CustomPaint(
        painter: _DiagonalStripePainter(colorA: colorA, colorB: colorB, stripeWidth: 9),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  final Color colorA;
  final Color colorB;
  final double stripeWidth;
  _DiagonalStripePainter({required this.colorA, required this.colorB, required this.stripeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = colorA);
    final paintB = Paint()..color = colorB;
    final diag = size.width + size.height;
    final period = stripeWidth * 2;
    canvas.save();
    canvas.rotate(-0.4636); // ~ -135deg direction adjustment for top-left origin diagonal
    for (double x = -diag; x < diag * 1.5; x += period) {
      canvas.drawRect(Rect.fromLTWH(x, -diag, stripeWidth, diag * 3), paintB);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiagonalStripePainter oldDelegate) =>
      oldDelegate.colorA != colorA || oldDelegate.colorB != colorB;
}

/// Filled terracotta primary button — the one recurring CTA style.
/// Adds a very slight press-down scale so the CTA feels responsive.
class MirrorPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;

  const MirrorPrimaryButton({super.key, required this.label, required this.onPressed, this.height = 56});

  @override
  State<MirrorPrimaryButton> createState() => _MirrorPrimaryButtonState();
}

class _MirrorPrimaryButtonState extends State<MirrorPrimaryButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: widget.onPressed == null ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: SizedBox(
            width: double.infinity,
            height: widget.height,
            child: ElevatedButton(
              onPressed: widget.onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: MirrorColors.terracottaButton,
                foregroundColor: Colors.white,
                disabledBackgroundColor: MirrorColors.terracottaButton.withValues(alpha: 0.4),
                elevation: _pressed ? 3 : 10,
                shadowColor: MirrorColors.terracotta.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(widget.label, style: MirrorText.button(Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paper-on-dark secondary button (used at the bottom of the dark dial verdict).
class MirrorPaperButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const MirrorPaperButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: MirrorColors.paper,
          foregroundColor: MirrorColors.ink,
          elevation: 4,
          shadowColor: MirrorColors.ink.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: Text(label, style: MirrorText.buttonSmall(MirrorColors.ink)),
      ),
    );
  }
}

/// Rounded pill chip — used for goals, occasions, tags. `filled` mirrors
/// the spec's ink-fill selected state; `dark` mirrors the outline-only
/// state used over the camera feed. Lifts with a soft shadow and a slight
/// press-scale, and lifts further (terracotta-tinted) once selected.
class MirrorPill extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool outlineOnDark;

  const MirrorPill({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.outlineOnDark = false,
  });

  @override
  State<MirrorPill> createState() => _MirrorPillState();
}

class _MirrorPillState extends State<MirrorPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    BoxBorder? border;
    if (widget.outlineOnDark) {
      bg = widget.selected ? MirrorColors.terracotta : MirrorColors.darkBg.withValues(alpha: 0.5);
      fg = widget.selected ? Colors.white : MirrorColors.paper.withValues(alpha: 0.85);
      border = Border.all(color: MirrorColors.paper.withValues(alpha: 0.18));
    } else {
      bg = widget.selected ? MirrorColors.ink : MirrorColors.paper;
      fg = widget.selected ? MirrorColors.paper : MirrorColors.inkSoft;
      border = Border.all(color: widget.selected ? MirrorColors.ink : MirrorColors.inkBorder);
    }

    final shadowColor = widget.selected ? MirrorColors.terracotta : MirrorColors.ink;
    final List<BoxShadow> shadows = widget.selected
        ? [
            BoxShadow(color: shadowColor.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3)),
          ]
        : [
            BoxShadow(color: shadowColor.withValues(alpha: 0.10), blurRadius: 8, offset: const Offset(0, 3)),
          ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (v) {
          if (widget.onTap == null) return;
          setState(() => _pressed = v);
        },
        borderRadius: BorderRadius.circular(99),
        splashColor: (widget.outlineOnDark ? MirrorColors.paper : MirrorColors.ink).withValues(alpha: 0.12),
        highlightColor: (widget.outlineOnDark ? MirrorColors.paper : MirrorColors.ink).withValues(alpha: 0.06),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(99),
              border: border,
              boxShadow: shadows,
            ),
            child: Text(widget.label, style: MirrorText.chip(fg)),
          ),
        ),
      ),
    );
  }
}

/// Segmented control — ink-filled active segment on a faint ink track.
/// Used for fit preference, tabs, and history period.
class MirrorSegmentedControl extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final bool compact;

  const MirrorSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: MirrorColors.inkAlpha(0.06), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: options.map((o) {
          final active = o == selected;
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelect(o),
                borderRadius: BorderRadius.circular(9),
                splashColor: MirrorColors.ink.withValues(alpha: 0.1),
                highlightColor: MirrorColors.ink.withValues(alpha: 0.05),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: EdgeInsets.symmetric(vertical: compact ? 9 : 11),
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: active ? MirrorColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    o,
                    style: MirrorText.chipSmall(active ? MirrorColors.paper : MirrorColors.inkAlpha(0.6)),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Onboarding progress dots — one long active pill, rest small dots.
/// Each dot animates its width/colour smoothly whenever [step] changes.
class MirrorStepDots extends StatelessWidget {
  final int step; // 0-indexed
  final int count;
  const MirrorStepDots({super.key, required this.step, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == step;
        final done = i < step;
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            width: active ? 22 : 5,
            height: 5,
            decoration: BoxDecoration(
              color: active
                  ? MirrorColors.terracotta
                  : (done ? MirrorColors.inkAlpha(0.4) : MirrorColors.inkAlpha(0.16)),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        );
      }),
    );
  }
}

/// Circular score ring — the clean centered "X.X OUT OF TEN" badge used
/// on the verdict screen instead of a flat number over the photo.
/// Track is a faint ink ring; progress arc is terracotta.
class ScoreRing extends StatelessWidget {
  final double score; // 0-10
  final double size;
  final Color trackColor;
  final Color progressColor;
  final Color textColor;
  final Color? subTextColor;

  const ScoreRing({
    super.key,
    required this.score,
    this.size = 148,
    this.trackColor = const Color(0x1A17140F),
    this.progressColor = MirrorColors.terracotta,
    this.textColor = MirrorColors.ink,
    this.subTextColor, // defaults to MirrorColors.inkSoft in build() — inkSoft is a getter, not const
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              fraction: (score / 10).clamp(0, 1),
              trackColor: trackColor,
              progressColor: progressColor,
              strokeWidth: size * 0.06,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(score.toStringAsFixed(1), style: MirrorText.scoreDial(textColor).copyWith(fontSize: size * 0.34)),
              const SizedBox(height: 2),
              Text('OUT OF TEN', style: MirrorText.overline(subTextColor ?? MirrorColors.inkSoft)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _RingPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const startAngle = -3.14159265 / 2; // 12 o'clock
    final sweep = 2 * 3.14159265 * fraction;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

/// A single category row with label, progress bar, and trailing score —
/// used identically in the capture-scored sheet, Verdict A, and dial view.
class CategoryBarRow extends StatelessWidget {
  final String name;
  final double fraction;
  final String scoreLabel;
  final Color barColor;
  final Color labelColor;
  final Color scoreColor;
  final Color trackColor;
  final double labelWidth;

  const CategoryBarRow({
    super.key,
    required this.name,
    required this.fraction,
    required this.scoreLabel,
    required this.barColor,
    required this.labelColor,
    required this.scoreColor,
    required this.trackColor,
    this.labelWidth = 78,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: labelWidth, child: Text(name, style: MirrorText.bodyMedium(labelColor))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 6,
              color: trackColor,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0, 1),
                child: Container(height: 6, color: barColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 28,
          child: Text(scoreLabel, textAlign: TextAlign.right, style: MirrorText.labelMedium(scoreColor)),
        ),
      ],
    );
  }
}
