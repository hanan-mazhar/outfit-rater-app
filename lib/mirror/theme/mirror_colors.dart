import 'package:flutter/material.dart';

/// Exact palette from the "Mirror" design spec.
/// One paper ground, one ink, one terracotta accent — deliberately narrow.
class MirrorColors {
  MirrorColors._();

  static const Color paper = Color(0xFFFBF8F3);
  static const Color ink = Color(0xFF17140F);
  static const Color darkBg = Color(0xFF0D0C0A);

  /// Accent used on score digits, tags, dial ring, "one change" callouts.
  static const Color terracotta = Color(0xFFA8391B);

  /// Slightly brighter terracotta used specifically for primary buttons.
  static const Color terracottaButton = Color(0xFFC1421C);

  /// Placeholder "photo" stripes (diagonal repeating pattern).
  static const Color stripeA = Color(0xFFEAE3D6);
  static const Color stripeB = Color(0xFFF3EEE4);
  static const Color stripeDarkA = Color(0xFF232019);
  static const Color stripeDarkB = Color(0xFF1A1813);

  static Color inkAlpha(double opacity) => ink.withValues(alpha: opacity);
  static Color paperAlpha(double opacity) => paper.withValues(alpha: opacity);
  static Color terracottaAlpha(double opacity) => terracotta.withValues(alpha: opacity);

  // Common pre-mixed values seen repeatedly in the spec.
  static Color get inkFaint => ink.withValues(alpha: 0.05);
  static Color get inkMuted => ink.withValues(alpha: 0.62);
  static Color get inkBody => ink.withValues(alpha: 0.72);
  static Color get inkSoft => ink.withValues(alpha: 0.75);
  static Color get inkBorder => ink.withValues(alpha: 0.16);
  static Color get inkTrack => ink.withValues(alpha: 0.09);
  static Color get paperMuted => paper.withValues(alpha: 0.82);
  static Color get paperSoft => paper.withValues(alpha: 0.85);
}
