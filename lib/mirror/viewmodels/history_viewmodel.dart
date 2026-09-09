import 'dart:io';

import 'package:flutter/material.dart';

import '../models/archive_item.dart';
import '../services/cloudinary_service.dart';
import '../services/fit_repository.dart';

/// Drives the history/trends screen: switchable 7d / 30d / All range,
/// and every stat on it (average, delta, sparkline, strongest/weakest
/// category) computed for real from the fits actually saved via the
/// Verdict screen's "Save to closet" — there is no demo/placeholder data.
class HistoryViewModel extends ChangeNotifier {
  final FitRepository _repository = FitRepository();
  final CloudinaryService _cloudinary = CloudinaryService();

  String period = '30d';

  final List<ArchiveItem> savedItems = [];

  /// Set when a save made it into the list but couldn't reach the cloud —
  /// the fit is still shown locally rather than silently lost.
  String? syncError;

  /// Pulls the signed-in user's fits from Firestore. No-op when signed
  /// out (there's no uid to read under), leaving whatever is in memory.
  Future<void> loadFromCloud() async {
    if (!_repository.isSignedIn) return;
    try {
      final remote = await _repository.loadFits();
      savedItems
        ..clear()
        ..addAll(remote);
      notifyListeners();
    } catch (_) {
      // Offline or rules rejected it — keep showing local state.
    }
  }

  /// Shows the fit immediately, then uploads the photo to Cloudinary and
  /// writes the record to Firestore. The UI never waits on the network:
  /// a failed sync leaves the fit visible locally and sets [syncError].
  Future<void> addItem(ArchiveItem item) async {
    savedItems.insert(0, item);
    syncError = null;
    notifyListeners();

    if (!_repository.isSignedIn) return;

    var stored = item;
    try {
      final file = File(item.outfitImagePath);
      if (await file.exists()) {
        final upload = await _cloudinary.uploadOutfitPhoto(file);
        stored = item.copyWith(
          imageUrl: upload.url,
          imagePublicId: upload.publicId,
        );
        final index = savedItems.indexWhere((i) => i.id == item.id);
        if (index != -1) savedItems[index] = stored;
      }
    } on CloudinaryException catch (e) {
      syncError = e.message;
    } catch (_) {
      syncError = "Couldn't upload the photo.";
    }

    try {
      await _repository.saveFit(stored);
    } catch (_) {
      syncError ??= "Couldn't save this fit to the cloud.";
    }
    notifyListeners();
  }

  void clearSyncError() {
    syncError = null;
  }

  /// Removes a saved fit locally and from Firestore.
  ///
  /// The Cloudinary image is deliberately left in place: deleting a hosted
  /// asset needs a signed request, which would mean shipping the API
  /// secret inside the app where anyone could extract it. The record going
  /// away is what the user actually sees; the orphaned image only costs a
  /// little Cloudinary storage and can be swept up server-side later.
  Future<void> deleteItem(ArchiveItem item) async {
    final index = savedItems.indexWhere((i) => i.id == item.id);
    if (index == -1) return;
    final removed = savedItems.removeAt(index);
    syncError = null;
    notifyListeners();

    if (!_repository.isSignedIn) return;
    try {
      await _repository.deleteFit(removed.id);
    } catch (_) {
      // Put it back so the list keeps matching what's actually stored.
      savedItems.insert(index, removed);
      syncError = "Couldn't delete that fit. Please try again.";
      notifyListeners();
    }
  }

  void setPeriod(String value) {
    period = value;
    notifyListeners();
  }

  int get _periodDays => switch (period) {
    '7d' => 7,
    '30d' => 30,
    _ => 36500, // 'All'
  };

  List<ArchiveItem> get periodItems {
    final cutoff = DateTime.now().subtract(Duration(days: _periodDays));
    return savedItems.where((item) => item.date.isAfter(cutoff)).toList();
  }

  List<ArchiveItem> get _priorPeriodItems {
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: _periodDays));
    final priorCutoff = now.subtract(Duration(days: _periodDays * 2));
    return savedItems
        .where(
          (item) =>
              item.date.isAfter(priorCutoff) && !item.date.isAfter(cutoff),
        )
        .toList();
  }

  double? _avgScore(List<ArchiveItem> items) => items.isEmpty
      ? null
      : items.map((i) => i.analysis.scoreOutOf10).reduce((a, b) => a + b) /
            items.length;

  String get average {
    final avg = _avgScore(periodItems);
    return avg == null ? '—' : avg.toStringAsFixed(1);
  }

  String get delta {
    final current = _avgScore(periodItems);
    final prior = _avgScore(_priorPeriodItems);
    if (current == null || prior == null) return '';
    final diff = current - prior;
    return '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)}';
  }

  /// Up to 7 bars, oldest to newest — one per fit when there are few,
  /// otherwise each bar averages an equal chronological slice.
  List<double> get sparkValues {
    final items = [...periodItems]..sort((a, b) => a.date.compareTo(b.date));
    const buckets = 7;
    if (items.isEmpty) return List.filled(buckets, 0.0);
    if (items.length <= buckets) {
      return items.map((i) => i.analysis.scoreOutOf10).toList();
    }
    return List.generate(buckets, (b) {
      final start = (items.length * b / buckets).floor();
      final end = (items.length * (b + 1) / buckets).floor().clamp(
        start + 1,
        items.length,
      );
      final slice = items.sublist(start, end);
      return slice.map((i) => i.analysis.scoreOutOf10).reduce((a, b) => a + b) /
          slice.length;
    });
  }

  Map<String, double> _categoryAverages(List<ArchiveItem> items) {
    if (items.isEmpty) return {};
    final sums = <String, double>{};
    for (final item in items) {
      for (final category in item.analysis.toScoreCategories()) {
        sums[category.name] = (sums[category.name] ?? 0) + category.score;
      }
    }
    return sums.map((name, sum) => MapEntry(name, sum / items.length));
  }

  (String label, String sub) _categoryExtreme({required bool strongest}) {
    final items = periodItems;
    final averages = _categoryAverages(items);
    if (averages.isEmpty) return ('Not enough data yet', '');
    final entry = averages.entries.reduce(
      (a, b) => (strongest ? a.value >= b.value : a.value <= b.value) ? a : b,
    );
    final count = items.length;
    return (
      entry.key,
      'avg ${entry.value.toStringAsFixed(1)} across $count fit${count == 1 ? '' : 's'}',
    );
  }

  (String label, String sub) get strongestArea =>
      _categoryExtreme(strongest: true);
  (String label, String sub) get weakestArea =>
      _categoryExtreme(strongest: false);
}
