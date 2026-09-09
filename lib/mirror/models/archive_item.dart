import 'outfit_analysis.dart';

/// A saved past outfit analysis, shown in Mirror's history screen.
///
/// The photo can live in two places: [imageUrl] once it's been uploaded to
/// Cloudinary, and [outfitImagePath] for the on-device copy (which is all
/// there is for a signed-out user, or before the upload finishes). The UI
/// prefers the remote URL so a fit still shows its photo on a new device.
class ArchiveItem {
  final String id;
  final String outfitImagePath;
  final String? imageUrl;
  final String? imagePublicId;
  final OutfitAnalysis analysis;
  final String occasion;
  final DateTime date;

  ArchiveItem({
    required this.id,
    required this.outfitImagePath,
    required this.analysis,
    required this.occasion,
    required this.date,
    this.imageUrl,
    this.imagePublicId,
  });

  bool get hasRemoteImage => imageUrl != null && imageUrl!.isNotEmpty;

  ArchiveItem copyWith({String? imageUrl, String? imagePublicId}) =>
      ArchiveItem(
        id: id,
        outfitImagePath: outfitImagePath,
        analysis: analysis,
        occasion: occasion,
        date: date,
        imageUrl: imageUrl ?? this.imageUrl,
        imagePublicId: imagePublicId ?? this.imagePublicId,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'imageUrl': imageUrl,
    'imagePublicId': imagePublicId,
    'occasion': occasion,
    'date': date.toIso8601String(),
    'analysis': analysis.toJson(),
  };

  factory ArchiveItem.fromJson(Map<String, dynamic> json) => ArchiveItem(
    id: (json['id'] ?? '').toString(),
    // Cloud-loaded fits have no local file; the UI falls back to the URL.
    outfitImagePath: (json['outfitImagePath'] ?? '').toString(),
    imageUrl: json['imageUrl'] as String?,
    imagePublicId: json['imagePublicId'] as String?,
    occasion: (json['occasion'] ?? '').toString(),
    date: DateTime.tryParse((json['date'] ?? '').toString()) ?? DateTime.now(),
    analysis: OutfitAnalysis.fromJson(
      Map<String, dynamic>.from(json['analysis'] as Map? ?? const {}),
    ),
  );
}
