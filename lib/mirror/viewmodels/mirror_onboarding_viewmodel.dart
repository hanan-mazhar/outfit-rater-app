import 'package:flutter/material.dart';

const List<String> kGenderOptions = ['Male', 'Female'];

const List<String> kStylePersonalities = [
  'Casual',
  'Formal',
  'Street',
  'Classic',
  'Minimal',
  'Business',
  'Athletic',
  'Bohemian',
  'Preppy',
  'Edgy',
];

// Matches what Mirror's AI actually scores/discusses per photo (see
// OutfitAnalysis's styleMatch/colorHarmony/fitAndProportion/overallImpact,
// and the layering/accessories/footwear the Gemini prompt already
// evaluates) — occasion is its own picker at capture time, so it isn't
// duplicated here.
const List<String> kAllGoals = [
  'Style consistency',
  'Color coordination',
  'Fit & proportion',
  'Overall polish',
  'Layering',
  'Accessories & footwear',
];

const Map<String, String> kFitNotes = {
  'Relaxed': "Oversize reads as intentional — I'll only flag a fit when the proportion actually falls apart.",
  'Regular': "Standard fit expectations: I'll call out anything noticeably loose or tight.",
  'Tailored': "I'll hold a sharper line on shoulder, waist and hem — close fit is the goal.",
};

/// Drives the 5-step onboarding stepper (promise → gender → goals → fit
/// preference/style personality → summary/handoff). Mirrors the original
/// design's `state` object, extended with the gender/style personality
/// picked here so real Gemini requests can actually be personalized.
class MirrorOnboardingViewModel extends ChangeNotifier {
  int step = 0; // 0..4
  String gender = '';
  final Set<String> goals = {'Overall polish', 'Fit & proportion'};
  String fitPref = 'Relaxed';
  String primaryStyle = 'Casual';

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
    if (step < 4) {
      step++;
      notifyListeners();
    }
  }

  /// Jumps back to an earlier step to edit that choice (used by the
  /// summary screen's "Edit" links). [next] returns here once saved.
  void editStep(int value) {
    if (value < 0 || value > 4) return;
    _editReturnStep = step;
    step = value;
    notifyListeners();
  }

  void setGender(String value) {
    gender = value;
    notifyListeners();
  }

  void setPrimaryStyle(String value) {
    primaryStyle = value;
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
