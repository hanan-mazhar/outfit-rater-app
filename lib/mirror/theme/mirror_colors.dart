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

  static Color inkAlpha(double opacity) => ink.withOpacity(opacity);
  static Color paperAlpha(double opacity) => paper.withOpacity(opacity);
  static Color terracottaAlpha(double opacity) => terracotta.withOpacity(opacity);

  // Common pre-mixed values seen repeatedly in the spec.
  static Color get inkFaint => ink.withOpacity(0.05);
  static Color get inkMuted => ink.withOpacity(0.62);
  static Color get inkBody => ink.withOpacity(0.72);
  static Color get inkSoft => ink.withOpacity(0.75);
  static Color get inkBorder => ink.withOpacity(0.16);
  static Color get inkTrack => ink.withOpacity(0.09);
  static Color get paperMuted => paper.withOpacity(0.82);
  static Color get paperSoft => paper.withOpacity(0.85);
}
