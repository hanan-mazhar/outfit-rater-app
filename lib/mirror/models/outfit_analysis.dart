import 'score_category.dart';

/// Result of a single AI outfit analysis. Scores come back from the model
/// as 0-100 ints (matches the strict JSON prompt); [scoreOutOf10] converts
/// the overall score for Mirror's existing ScoreRing/dial, which expects
/// a 0-10 double.
class OutfitAnalysis {
  final int overallScore;
  final int styleMatch;
  final int colorHarmony;
  final int fitAndProportion;
  final int overallImpact;
  final String ratingLabel;
  final String summary;
  final List<Improvement> improvements;

  OutfitAnalysis({
    required this.overallScore,
    required this.styleMatch,
    required this.colorHarmony,
    required this.fitAndProportion,
    required this.overallImpact,
    required this.ratingLabel,
    required this.summary,
    required this.improvements,
  });

  factory OutfitAnalysis.fromJson(Map<String, dynamic> json) {
    return OutfitAnalysis(
      overallScore: _asInt(json['overallScore']),
      styleMatch: _asInt(json['styleMatch']),
      colorHarmony: _asInt(json['colorHarmony']),
      fitAndProportion: _asInt(json['fitAndProportion']),
      overallImpact: _asInt(json['overallImpact']),
      ratingLabel: (json['ratingLabel'] ?? 'Style Match').toString(),
      summary: (json['summary'] ?? '').toString(),
      improvements: (json['improvements'] as List? ?? [])
          .map((e) => Improvement.fromDynamic(e))
          .toList(),
    );
  }

  static int _asInt(dynamic v) {
    if (v is int) return v.clamp(0, 100);
    if (v is double) return v.round().clamp(0, 100);
    if (v is String) return int.tryParse(v)?.clamp(0, 100) ?? 0;
    return 0;
  }

  /// Overall score rescaled to Mirror's 0-10 dial (e.g. 84 -> 8.4).
  double get scoreOutOf10 => overallScore / 10;

  /// Maps the four 0-100 sub-scores onto Mirror's existing breakdown
  /// widget, which expects a 0-10 [ScoreCategory] list with a short note.
  List<ScoreCategory> toScoreCategories() => [
        ScoreCategory(name: 'Style', score: styleMatch / 10, note: _noteFor('Style', styleMatch)),
        ScoreCategory(name: 'Color', score: colorHarmony / 10, note: _noteFor('Color', colorHarmony)),
        ScoreCategory(name: 'Fit', score: fitAndProportion / 10, note: _noteFor('Fit', fitAndProportion)),
        ScoreCategory(name: 'Impact', score: overallImpact / 10, note: _noteFor('Impact', overallImpact)),
      ];

  String _noteFor(String label, int score) {
    if (score >= 85) return '$label is a strong point of this look.';
    if (score >= 70) return '$label works, with minor room to sharpen it.';
    return '$label is the weakest part of this look — see fixes below.';
  }

  Map<String, dynamic> toJson() => {
        'overallScore': overallScore,
        'styleMatch': styleMatch,
        'colorHarmony': colorHarmony,
        'fitAndProportion': fitAndProportion,
        'overallImpact': overallImpact,
        'ratingLabel': ratingLabel,
        'summary': summary,
        'improvements': improvements.map((e) => e.toJson()).toList(),
      };
}

/// One actionable fix suggestion — feeds Mirror's "Fixes" tab.
class Improvement {
  final String title;
  final String detail;

  Improvement({required this.title, required this.detail});

  factory Improvement.fromDynamic(dynamic e) {
    if (e is Map) {
      return Improvement(
        title: (e['title'] ?? '').toString(),
        detail: (e['detail'] ?? e['description'] ?? '').toString(),
      );
    }
    // Fallback if the model ever returns plain strings instead of objects.
    return Improvement(title: 'Suggestion', detail: e.toString());
  }

  Map<String, dynamic> toJson() => {'title': title, 'detail': detail};
}
