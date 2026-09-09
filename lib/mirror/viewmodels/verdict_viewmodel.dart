import 'package:flutter/material.dart';

import '../models/outfit_analysis.dart';
import '../models/score_category.dart';

enum VerdictTab { verdict, breakdown, fixes }

class FixSuggestion {
  final String title;
  final String note;
  const FixSuggestion({required this.title, required this.note});
}

/// Drives the tabbed result sheet (Verdict / Breakdown / Fixes), backed by
/// a real [OutfitAnalysis] returned from the Gemini analysis call.
class VerdictViewModel extends ChangeNotifier {
  final OutfitAnalysis analysis;
  final String occasion;
  VerdictTab tab = VerdictTab.verdict;

  VerdictViewModel({required this.analysis, this.occasion = 'Casual'});

  double get score => analysis.scoreOutOf10;
  String get scoreLabel => score.toStringAsFixed(1);

  List<ScoreCategory> get categories => analysis.toScoreCategories();

  List<FixSuggestion> get fixes => analysis.improvements
      .map((imp) => FixSuggestion(title: imp.title, note: imp.detail))
      .toList();

  void selectTab(VerdictTab value) {
    tab = value;
    notifyListeners();
  }
}
