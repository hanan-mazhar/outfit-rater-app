import 'outfit_analysis.dart';

/// A saved past outfit analysis, shown in Mirror's history screen.
class ArchiveItem {
  final String id;
  final String outfitImagePath;
  final OutfitAnalysis analysis;
  final String occasion;
  final DateTime date;

  ArchiveItem({
    required this.id,
    required this.outfitImagePath,
    required this.analysis,
    required this.occasion,
    required this.date,
  });
}
