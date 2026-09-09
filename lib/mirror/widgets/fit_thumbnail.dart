import 'dart:io';

import 'package:flutter/material.dart';

import '../models/archive_item.dart';
import 'mirror_widgets.dart';

/// Renders a saved fit's photo from wherever it actually lives: the
/// Cloudinary URL for fits loaded from Firestore (which have no local
/// file), the on-device file for ones saved this session, and the striped
/// placeholder when there's neither or the image fails to load.
class FitThumbnail extends StatelessWidget {
  final ArchiveItem item;
  final BoxFit fit;

  const FitThumbnail({super.key, required this.item, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (item.hasRemoteImage) {
      return Image.network(
        item.imageUrl!,
        fit: fit,
        errorBuilder: (_, _, _) => _local(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : const StripedPlaceholder(),
      );
    }
    return _local();
  }

  Widget _local() {
    final path = item.outfitImagePath;
    if (path.isEmpty) return const StripedPlaceholder();
    final file = File(path);
    if (!file.existsSync()) return const StripedPlaceholder();
    return Image.file(
      file,
      fit: fit,
      errorBuilder: (_, _, _) => const StripedPlaceholder(),
    );
  }
}
