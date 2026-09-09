/// The user's onboarding-defined style identity — persisted to disk and
/// sent as context on every outfit analysis request. Mirrors the shape
/// used by the onboarding flow's tone/occasion/color pickers.
class StyleProfile {
  String gender; // 'Male' | 'Female' | ''
  String primaryStyle; // e.g. 'Classic', 'Minimal', 'Street'
  List<String> preferredColors;
  List<String> preferredOccasions;
  List<String> preferredSilhouettes;
  List<String> focusAreas; // e.g. 'Color coordination', 'Fit & proportion'

  StyleProfile({
    this.gender = '',
    this.primaryStyle = '',
    List<String>? preferredColors,
    List<String>? preferredOccasions,
    List<String>? preferredSilhouettes,
    List<String>? focusAreas,
  })  : preferredColors = preferredColors ?? [],
        preferredOccasions = preferredOccasions ?? [],
        preferredSilhouettes = preferredSilhouettes ?? [],
        focusAreas = focusAreas ?? [];

  factory StyleProfile.fromJson(Map<String, dynamic> json) => StyleProfile(
        gender: json['gender'] as String? ?? '',
        primaryStyle: json['primaryStyle'] as String? ?? '',
        preferredColors: List<String>.from(json['preferredColors'] as List? ?? []),
        preferredOccasions: List<String>.from(json['preferredOccasions'] as List? ?? []),
        preferredSilhouettes: List<String>.from(json['preferredSilhouettes'] as List? ?? []),
        focusAreas: List<String>.from(json['focusAreas'] as List? ?? []),
      );

  /// Onboarding only asks gender + primary style before letting the user
  /// in — colors/occasions/silhouettes can be refined later from profile.
  bool get isComplete => gender.isNotEmpty && primaryStyle.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'primaryStyle': primaryStyle,
        'preferredColors': preferredColors,
        'preferredOccasions': preferredOccasions,
        'preferredSilhouettes': preferredSilhouettes,
        'focusAreas': focusAreas,
      };
}
