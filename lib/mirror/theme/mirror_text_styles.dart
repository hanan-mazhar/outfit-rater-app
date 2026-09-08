import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'mirror_colors.dart';

/// Typography exactly matching the design spec: DM Sans for everything
/// human-readable, a monospace face for the small uppercase eyebrow
/// labels (occasion tag, "ONE CHANGE", timestamps) — mirroring the
/// spec's use of `ui-monospace, Menlo, monospace`.
class MirrorText {
  MirrorText._();

  static TextStyle _dm({
    required double size,
    required FontWeight weight,
    double? height,
    double letterSpacing = 0,
    Color color = MirrorColors.ink,
  }) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle _mono({
    required double size,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
    Color color = MirrorColors.ink,
  }) {
    return GoogleFonts.robotoMono(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  // ---- Display / headlines ----
  static TextStyle h1Hero(Color color) =>
      _dm(size: 46, weight: FontWeight.w700, height: 1.02, letterSpacing: -0.5, color: color);
  static TextStyle h1(Color color) =>
      _dm(size: 40, weight: FontWeight.w700, height: 1.05, letterSpacing: -0.4, color: color);
  static TextStyle h2(Color color) =>
      _dm(size: 32, weight: FontWeight.w700, height: 1.1, letterSpacing: -0.4, color: color);
  static TextStyle h2Tight(Color color) =>
      _dm(size: 34, weight: FontWeight.w700, height: 1.08, letterSpacing: -0.4, color: color);
  static TextStyle h2Paywall(Color color) =>
      _dm(size: 42, weight: FontWeight.w700, height: 1.04, color: color);
  static TextStyle sectionTitle(Color color) =>
      _dm(size: 34, weight: FontWeight.w700, height: 1.0, color: color);

  // ---- Scores (the product — always heavy, tight tracking) ----
  static TextStyle scoreHuge(Color color) =>
      _dm(size: 112, weight: FontWeight.w700, height: 0.78, letterSpacing: -3, color: color);
  static TextStyle scoreLarge(Color color) =>
      _dm(size: 92, weight: FontWeight.w700, height: 0.8, letterSpacing: -2.5, color: color);
  static TextStyle scorePhoto(Color color) =>
      _dm(size: 86, weight: FontWeight.w700, height: 0.78, letterSpacing: -2.5, color: color);
  static TextStyle scoreDial(Color color) =>
      _dm(size: 62, weight: FontWeight.w700, height: 0.9, letterSpacing: -2, color: color);
  static TextStyle scoreCompact(Color color) =>
      _dm(size: 56, weight: FontWeight.w700, height: 0.85, letterSpacing: -1.5, color: color);

  // ---- Verdict line (headline judgment) ----
  static TextStyle verdictLarge(Color color) =>
      _dm(size: 27, weight: FontWeight.w700, height: 1.16, letterSpacing: -0.5, color: color);
  static TextStyle verdictMedium(Color color) =>
      _dm(size: 26, weight: FontWeight.w700, height: 1.15, letterSpacing: -0.5, color: color);
  static TextStyle verdictSheet(Color color) =>
      _dm(size: 25, weight: FontWeight.w700, height: 1.18, letterSpacing: -0.5, color: color);
  static TextStyle verdictQuote(Color color) =>
      _dm(size: 21, weight: FontWeight.w500, height: 1.4, color: color);

  // ---- Body ----
  static TextStyle body(Color color) => _dm(size: 15, weight: FontWeight.w400, height: 1.55, color: color);
  static TextStyle bodySmall(Color color) => _dm(size: 13, weight: FontWeight.w400, height: 1.45, color: color);
  static TextStyle bodyMedium(Color color) => _dm(size: 14, weight: FontWeight.w400, height: 1.4, color: color);

  // ---- Buttons / labels ----
  static TextStyle button(Color color) => _dm(size: 16, weight: FontWeight.w500, letterSpacing: 0.15, color: color);
  static TextStyle buttonSmall(Color color) => _dm(size: 15, weight: FontWeight.w500, color: color);
  static TextStyle labelMedium(Color color) => _dm(size: 13, weight: FontWeight.w500, color: color);
  static TextStyle labelSmall(Color color) => _dm(size: 12, weight: FontWeight.w500, color: color);
  static TextStyle chip(Color color) => _dm(size: 14, weight: FontWeight.w500, color: color);
  static TextStyle chipSmall(Color color) => _dm(size: 13, weight: FontWeight.w500, color: color);
  static TextStyle tag(Color color) => _dm(size: 12, weight: FontWeight.w500, color: color);
  static TextStyle valueMedium(Color color) => _dm(size: 15, weight: FontWeight.w500, height: 1.25, color: color);

  // ---- Monospace eyebrows / meta ----
  static TextStyle overline(Color color) =>
      _mono(size: 11, weight: FontWeight.w500, letterSpacing: 1.8, color: color);
  static TextStyle overlineWide(Color color) =>
      _mono(size: 11, weight: FontWeight.w500, letterSpacing: 2.2, color: color);
  static TextStyle metaMono(Color color) => _mono(size: 11, weight: FontWeight.w400, color: color);
  static TextStyle metaMonoSmall(Color color) => _mono(size: 12, weight: FontWeight.w400, color: color);
  static TextStyle unit(Color color) => _mono(size: 13, weight: FontWeight.w400, color: color);
}
