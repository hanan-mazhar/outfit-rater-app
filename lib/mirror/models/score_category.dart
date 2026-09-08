import 'package:flutter/material.dart';
import '../theme/mirror_colors.dart';

/// One scored category (Fit, Color, Occasion, Proportion) with the note
/// shown in the Breakdown tab. Colour flips from ink to terracotta below
/// the 7.5 threshold, exactly like the design spec's `cat()` helper.
class ScoreCategory {
  final String name;
  final double score;
  final String note;

  const ScoreCategory({required this.name, required this.score, required this.note});

  double get fraction => score / 10;

  Color get barColorLight => score >= 7.5 ? MirrorColors.ink : MirrorColors.terracotta;
  Color get barColorDark => score >= 7.5 ? MirrorColors.paper : const Color(0xFFFF9377);

  String get scoreLabel => score.toStringAsFixed(1);
}

/// The fixed four-category breakdown used throughout (matches the spec's
/// hardcoded demo values for the sample olive/ecru outfit).
const List<ScoreCategory> kDemoCategories = [
  ScoreCategory(name: 'Fit', score: 9.0, note: 'Shoulder seam lands true; top block reads intentional.'),
  ScoreCategory(name: 'Color', score: 8.6, note: 'Olive and ecru sit two steps apart — quiet harmony.'),
  ScoreCategory(name: 'Occasion', score: 7.4, note: 'Slightly under-dressed if this is a client day.'),
  ScoreCategory(name: 'Proportion', score: 6.9, note: 'Hem break is eating about an inch of leg.'),
];
