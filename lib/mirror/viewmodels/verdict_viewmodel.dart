import 'package:flutter/material.dart';

import '../models/score_category.dart';
import '../models/verdict_tone.dart';

enum VerdictTab { verdict, breakdown, fixes }

class FixSuggestion {
  final String title;
  final String note;
  final String gain;
  const FixSuggestion({required this.title, required this.note, required this.gain});
}

const List<FixSuggestion> kDemoFixes = [
  FixSuggestion(title: 'Cuff the trouser once', note: 'Removes the double hem break', gain: '0.6'),
  FixSuggestion(title: 'Swap sneaker for a suede loafer', note: 'Lifts the occasion score', gain: '0.4'),
  FixSuggestion(title: 'Push the sleeves to mid-forearm', note: 'Adds intent to the top block', gain: '0.2'),
];

/// Drives the tabbed result sheet (Verdict / Breakdown / Fixes) plus the
/// tone and score that feed it. Score/categories are demo-fixed for now —
/// swapping in a real Gemini response later only means replacing
/// [categories]/[score]/[tone] with the parsed result.
class VerdictViewModel extends ChangeNotifier {
  StylistTone tone = StylistTone.warmStylist;
  VerdictTab tab = VerdictTab.verdict;
  double score = 8.4;
  String occasion;
  List<ScoreCategory> categories = kDemoCategories;
  List<FixSuggestion> fixes = kDemoFixes;

  VerdictViewModel({this.occasion = 'Casual'});

  ToneCopy get copy => kToneCopy[tone]!;

  void selectTab(VerdictTab value) {
    tab = value;
    notifyListeners();
  }

  void setTone(StylistTone value) {
    tone = value;
    notifyListeners();
  }

  String get scoreLabel => score.toStringAsFixed(1);
}
