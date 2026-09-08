import 'dart:async';
import 'package:flutter/material.dart';

enum CapturePhase { framing, analyzing }

const List<String> kOccasions = ['Casual', 'Work', 'Date', 'Event'];

/// Drives the capture screen: which occasion is selected, and the
/// framing → analyzing phase transition triggered by the shutter.
/// Mirrors the original spec's `shoot()` / 1900ms timer.
class CaptureViewModel extends ChangeNotifier {
  CapturePhase phase = CapturePhase.framing;
  String occasion = 'Casual';
  Timer? _timer;

  /// Available lenses/zoom steps, in order. Tapping the zoom control
  /// steps through these — mirrors switching physical lenses on a
  /// multi-camera phone (ultra-wide → wide → tele) rather than a
  /// continuous digital zoom.
  static const List<String> zoomLevels = ['0.5×', '1×', '2×', '3×'];
  int _zoomIndex = 0;
  String get zoomLabel => zoomLevels[_zoomIndex];

  void cycleZoom() {
    _zoomIndex = (_zoomIndex + 1) % zoomLevels.length;
    notifyListeners();
  }

  void selectOccasion(String value) {
    occasion = value;
    notifyListeners();
  }

  /// Starts the analyzing sequence. [onDone] fires once the simulated
  /// read completes, so the view can navigate to the verdict screen.
  void shoot(VoidCallback onDone) {
    phase = CapturePhase.analyzing;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1900), () {
      onDone();
    });
  }

  void reset() {
    _timer?.cancel();
    phase = CapturePhase.framing;
    notifyListeners();
  }

  List<String> get analyzingSteps => [
        'finding the silhouette',
        'reading colour relationships',
        'checking fit against ${occasion.toLowerCase()}',
      ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
