import 'package:flutter/material.dart';

const List<String> kAllGoals = [
  'Look put together',
  'Dress for work',
  'Wear what I own more',
  'Find my colours',
  'Date-night confidence',
  'Fewer bad-outfit days',
];

const Map<String, String> kFitNotes = {
  'Relaxed': "Oversize reads as intentional — I'll only flag a fit when the proportion actually falls apart.",
  'Regular': "Standard fit expectations: I'll call out anything noticeably loose or tight.",
  'Tailored': "I'll hold a sharper line on shoulder, waist and hem — close fit is the goal.",
};

/// Drives the 4-step onboarding stepper (promise → goals → fit preference
/// → summary/handoff). Mirrors the original design's `state` object.
class MirrorOnboardingViewModel extends ChangeNotifier {
  int step = 0; // 0..3
  final Set<String> goals = {'Look put together', 'Wear what I own more'};
  String fitPref = 'Relaxed';
  bool dailyNudge = true;

  /// Step to snap back to once an in-progress edit (launched from the
  /// summary screen's "Edit" links) is saved. Null during the normal
  /// forward-only onboarding flow.
  int? _editReturnStep;
  bool get isEditing => _editReturnStep != null;

  void next() {
    if (_editReturnStep != null) {
      step = _editReturnStep!;
      _editReturnStep = null;
      notifyListeners();
      return;
    }
    if (step < 3) {
      step++;
      notifyListeners();
    }
  }

  void toGoals() {
    step = 1;
    notifyListeners();
  }

  /// Jumps back to an earlier step to edit that choice (used by the
  /// summary screen's "Edit" links). [next] returns here once saved.
  void editStep(int value) {
    if (value < 0 || value > 3) return;
    _editReturnStep = step;
    step = value;
    notifyListeners();
  }

  void toggleGoal(String goal) {
    if (goals.contains(goal)) {
      goals.remove(goal);
    } else {
      goals.add(goal);
    }
    notifyListeners();
  }

  void setFitPref(String value) {
    fitPref = value;
    notifyListeners();
  }

  void toggleNudge() {
    dailyNudge = !dailyNudge;
    notifyListeners();
  }

  String get fitNote => kFitNotes[fitPref] ?? '';

  String get goalPreviewText {
    if (goals.isEmpty) {
      return "No focus set — I'll give you the standard breakdown: fit, colour, occasion, proportion.";
    }
    final list = goals.take(2).map((g) => g.toLowerCase()).join(' and ');
    final extra = goals.length > 2 ? ', plus ${goals.length - 2} more.' : '.';
    return 'Critiques will lead on $list$extra';
  }

  String get goalCtaLabel {
    if (isEditing) return 'Save';
    return goals.isEmpty ? 'Skip for now' : 'Continue with ${goals.length}';
  }

  String get fitPrefCtaLabel => isEditing ? 'Save' : 'Allow camera access';
}
