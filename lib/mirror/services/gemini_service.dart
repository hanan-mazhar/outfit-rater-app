import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/outfit_analysis.dart';
import '../models/style_profile.dart';
import 'app_config.dart';

/// Thrown for any recoverable failure in the analysis pipeline
/// (network issues, malformed AI output, missing API key, etc).
class GeminiServiceException implements Exception {
  final String message;
  GeminiServiceException(this.message);

  @override
  String toString() => message;
}

/// Dedicated service responsible for all communication with the Gemini API.
///
/// Responsibilities:
///  - builds the styling-analysis prompt from the user's Style Profile
///  - sends the outfit photo
///  - requests a strict JSON response (never free-form text parsing)
///  - validates / parses the response into [OutfitAnalysis]
///  - falls back to another model when one is rate-limited or overloaded
///  - surfaces network / API / parsing errors as [GeminiServiceException]
///
/// No UI or state-management code lives here — the capture viewmodel calls
/// this service and translates results into UI state.
class GeminiService {
  GenerativeModel _buildModel(String modelName) => GenerativeModel(
    model: modelName,
    apiKey: AppConfig.geminiApiKey,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      temperature: 0.4,
    ),
  );

  Future<OutfitAnalysis> analyzeOutfit({
    required File outfitImage,
    File? userImage,
    required StyleProfile profile,
  }) async {
    if (AppConfig.geminiApiKey.isEmpty) {
      throw GeminiServiceException(
        'Missing Gemini API key. Run with --dart-define=GEMINI_API_KEY=your_key',
      );
    }

    final Uint8List outfitBytes = await outfitImage.readAsBytes();
    final Uint8List? userBytes = userImage != null
        ? await userImage.readAsBytes()
        : null;
    final promptText = _buildPrompt(profile, hasUserPhoto: userBytes != null);
    final parts = <Part>[
      TextPart(promptText),
      DataPart('image/jpeg', outfitBytes),
      if (userBytes != null) DataPart('image/jpeg', userBytes),
    ];

    // A model can be out of daily quota (429) or momentarily overloaded
    // (503) while another is fine, so try each in turn instead of failing
    // the whole rating on the first one that's unavailable.
    final models = [AppConfig.geminiModel, ...AppConfig.geminiFallbackModels];
    GeminiServiceException? lastRetryable;

    for (final modelName in models) {
      try {
        final response = await _buildModel(modelName)
            .generateContent([Content.multi(parts)]);
        final raw = response.text;
        if (raw == null || raw.trim().isEmpty) {
          throw GeminiServiceException(
            'The stylist returned an empty response.',
          );
        }
        return OutfitAnalysis.fromJson(_safeDecode(raw));
      } on GeminiServiceException {
        rethrow;
      } on SocketException {
        throw GeminiServiceException(
          'No internet connection. Please check your network and try again.',
        );
      } on GenerativeAIException catch (e) {
        final failure = _describeApiFailure(e);
        if (failure.retryOnNextModel) {
          lastRetryable = GeminiServiceException(failure.message);
          continue; // try the next model
        }
        throw GeminiServiceException(failure.message);
      } catch (_) {
        throw GeminiServiceException(
          'Something went wrong while analyzing your look. Please try again.',
        );
      }
    }

    throw lastRetryable ??
        GeminiServiceException(
          'Something went wrong while analyzing your look. Please try again.',
        );
  }

  /// Maps a raw Gemini API error onto a message worth showing a user, and
  /// says whether another model is worth trying. Matched on the message
  /// text because the SDK collapses HTTP status codes into one exception.
  ({String message, bool retryOnNextModel}) _describeApiFailure(
    GenerativeAIException e,
  ) {
    final text = e.message.toLowerCase();
    if (e is InvalidApiKey || text.contains('api key')) {
      return (
        message: "This app's AI key isn't valid. Please check the setup and try again.",
        retryOnNextModel: false,
      );
    }
    if (text.contains('quota') ||
        text.contains('rate limit') ||
        text.contains('resource_exhausted')) {
      return (
        message:
            "You've reached today's AI rating limit. Please try again later.",
        retryOnNextModel: true,
      );
    }
    if (text.contains('overloaded') ||
        text.contains('high demand') ||
        text.contains('unavailable') ||
        text.contains('try again later')) {
      return (
        message: 'The stylist is busy right now. Please try again in a moment.',
        retryOnNextModel: true,
      );
    }
    if (e is UnsupportedUserLocation) {
      return (
        message: "Mirror's AI isn't available in your region yet.",
        retryOnNextModel: false,
      );
    }
    return (
      message:
          'Something went wrong while analyzing your look. Please try again.',
      retryOnNextModel: true,
    );
  }

  Map<String, dynamic> _safeDecode(String raw) {
    try {
      // Strip accidental markdown code fences, just in case.
      final cleaned = raw
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final decoded = jsonDecode(cleaned);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('Unexpected JSON shape');
    } catch (_) {
      throw GeminiServiceException(
        "We couldn't read the styling result. Please try analyzing again.",
      );
    }
  }

  String _buildPrompt(StyleProfile profile, {required bool hasUserPhoto}) {
    // Only list the context the user actually gave us — a blank
    // "Preferred colors: " line does nothing but dilute the ones that
    // matter, and the model tends to hedge more when fed empty fields.
    final contextLines = <String>[
      if (profile.gender.isNotEmpty) 'Gender styled for: ${profile.gender}',
      if (profile.primaryStyle.isNotEmpty)
        'Style personality: ${profile.primaryStyle}',
      if (profile.preferredColors.isNotEmpty)
        'Preferred colors: ${profile.preferredColors.join(', ')}',
      if (profile.preferredOccasions.isNotEmpty)
        'Occasion for this look: ${profile.preferredOccasions.join(', ')}',
      if (profile.preferredSilhouettes.isNotEmpty)
        'Preferred fit/silhouette: ${profile.preferredSilhouettes.join(', ')}',
      if (profile.focusAreas.isNotEmpty)
        'User especially wants feedback on: ${profile.focusAreas.join(', ')}',
    ];

    return '''
You are Mirror, an expert AI personal stylist. You evaluate OUTFITS, not people.
Never comment on body shape, attractiveness, or make any personal/physical judgment.

CONTEXT
${contextLines.isEmpty ? 'No style profile given — judge by general, widely-applicable styling standards.' : contextLines.join('\n')}
A personal reference photo ${hasUserPhoto ? 'IS' : 'is NOT'} attached. ${hasUserPhoto ? 'Use it only to make styling suggestions more personalized (e.g. layering, fit on the body silhouette in general terms). Do not evaluate appearance.' : ''}

HOW TO USE THE CONTEXT ABOVE — this is a hard constraint, not a suggestion:
- Every score and every improvement must be judged AGAINST the stated style
  personality and occasion, never against generic or unrelated norms. A
  "Street" personality should not be marked down for lacking business-formal
  polish, and a "Business"/"Formal" personality should not be praised for
  being casually relaxed, unless the stated occasion specifically calls for
  that crossover.
- If an occasion is given, treat suitability for THAT occasion as one of the
  biggest drivers of "overallScore" and "overallImpact" — an outfit that's
  well-made but wrong for the stated occasion should score noticeably lower
  on those two, and the improvements should say why.
- If a gender is given, phrase fit/proportion/silhouette feedback and any
  garment suggestions (necklines, tailoring, footwear, etc.) appropriately
  for that context.
- If a fit/silhouette preference is given, use it exactly as the "how do you
  usually wear things" baseline: don't flag intentional looseness/tightness
  that matches the stated preference as a flaw.
- Never ignore part of the context, and never invent context that wasn't
  given (e.g. don't assume an occasion if none was stated).
- If "User especially wants feedback on" is given, still score and mention
  every category (style/color/fit/impact), but make the "summary" and
  "improvements" lean noticeably toward those named areas — they're what
  the user is actually here for.

TASK
Analyze the attached outfit image for: color coordination, style consistency,
outfit composition, proportion, layering, accessories, footwear, and occasion
suitability, applying the constraints above throughout.

For "summary": write ONE concise paragraph (2-4 sentences) that (a) briefly
says what already works about the outfit — specifically in relation to the
stated style personality and occasion, not in general — and (b) clearly
recommends what specific change would make the outfit better for that same
context ("Swapping X for Y would make this look more polished for a
[occasion]", "Adding a darker belt would sharpen the silhouette", etc). This
paragraph is the main actionable takeaway the user reads, so it must give a
real, specific styling recommendation grounded in the stated context, not
vague or generic praise.

Respond ONLY with strict JSON in exactly this shape, no markdown, no commentary:
{
  "overallScore": <0-100 integer>,
  "styleMatch": <0-100 integer>,
  "colorHarmony": <0-100 integer>,
  "fitAndProportion": <0-100 integer>,
  "overallImpact": <0-100 integer>,
  "ratingLabel": "<short label such as 'Strong Match', 'Good Match', 'Needs Refinement'>",
  "summary": "<one concise, specific, actionable paragraph as described above>",
  "improvements": [
    {"title": "<short title>", "detail": "<one concise actionable sentence>"},
    {"title": "<short title>", "detail": "<one concise actionable sentence>"},
    {"title": "<short title>", "detail": "<one concise actionable sentence>"}
  ]
}
''';
  }
}
