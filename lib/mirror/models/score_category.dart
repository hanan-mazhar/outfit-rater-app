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
