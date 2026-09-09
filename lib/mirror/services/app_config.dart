/// Runtime configuration for the Gemini analysis service.
///
/// SECURITY NOTE: never hardcode a real API key here. Pass it at build/run
/// time with `--dart-define=GEMINI_API_KEY=xxxx` so it isn't committed to
/// source control or shipped inside the compiled app.
class AppConfig {
  AppConfig._();

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  /// Primary model used for outfit analysis.
  static const String geminiModel = 'gemini-3.1-flash-lite';

  /// Tried in order if the primary model is rate-limited (429) or
  /// temporarily unavailable (503). Each model carries its own separate
  /// free-tier daily quota, so falling back genuinely buys more headroom
  /// rather than just retrying into the same wall.
  static const List<String> geminiFallbackModels = [
    'gemini-flash-lite-latest',
    'gemini-3.5-flash-lite',
  ];

  /// Cloudinary account that hosts the outfit photos. Unlike the API key
  /// this is not a secret — it appears in the URL of every image the app
  /// displays — so it's defaulted here rather than required at build time,
  /// which stops a release build from silently shipping with uploads
  /// broken because the define was forgotten. Still overridable with
  /// `--dart-define=CLOUDINARY_CLOUD_NAME=...` to point at another account.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'kabait4b',
  );

  /// Must be configured as an *unsigned* preset in Cloudinary — a signed
  /// one would require shipping the API secret inside the app.
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'mirror-outfit-rater',
  );
}
