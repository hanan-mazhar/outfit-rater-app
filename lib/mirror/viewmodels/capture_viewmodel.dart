import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/outfit_analysis.dart';
import '../models/style_profile.dart';
import '../services/camera_service.dart';
import '../services/gemini_service.dart';
import '../services/image_service.dart';
import '../services/style_profile_service.dart';

enum CapturePhase { framing, analyzing }

const List<String> kOccasions = [
  'Casual',
  'Work',
  'Formal',
  'Date Night',
  'Event',
  'Interview',
  'Party',
  'Wedding',
  'Travel',
  'Gym',
];

/// Drives the capture screen: which occasion is selected, the live camera
/// feed shown inside the framing frame, the framing → analyzing phase
/// transition triggered by the shutter/gallery pick, and the real Gemini
/// analysis of the captured/picked photo.
class CaptureViewModel extends ChangeNotifier {
  final CameraService _cameraService = CameraService();
  final ImageService _imageService = ImageService();
  final GeminiService _geminiService = GeminiService();
  final StyleProfileService _styleProfileService = StyleProfileService();

  StyleProfile _baseProfile = StyleProfile();

  CapturePhase phase = CapturePhase.framing;
  String occasion = 'Casual';

  File? outfitImage;
  OutfitAnalysis? analysis;
  String? error;

  CameraController? cameraController;
  bool cameraReady = false;
  String? cameraError;

  File? latestGalleryThumbnail;

  double _minZoom = 1.0;
  double _maxZoom = 1.0;

  /// Available lenses/zoom steps, in order. Tapping the zoom control
  /// steps through these — mirrors switching physical lenses on a
  /// multi-camera phone (ultra-wide → wide → tele) rather than a
  /// continuous digital zoom.
  static const List<String> zoomLevels = ['0.5×', '1×', '2×', '3×'];
  static const List<double> _zoomValues = [0.5, 1.0, 2.0, 3.0];
  int _zoomIndex = 0;
  String get zoomLabel => zoomLevels[_zoomIndex];

  Future<void> cycleZoom() async {
    _zoomIndex = (_zoomIndex + 1) % zoomLevels.length;
    notifyListeners();
    final controller = cameraController;
    if (controller == null) return;
    // Clamped — not every device's hardware actually covers 0.5×-3×
    // (e.g. no ultra-wide lens), so this applies the closest real zoom
    // instead of throwing.
    final target = _zoomValues[_zoomIndex].clamp(_minZoom, _maxZoom);
    await controller.setZoomLevel(target);
  }

  void selectOccasion(String value) {
    occasion = value;
    notifyListeners();
  }

  /// Loads the onboarding-defined gender/style/fit-preference so every
  /// real Gemini request is actually personalized instead of blank.
  Future<void> loadStyleProfile() async {
    _baseProfile = await _styleProfileService.load();
  }

  /// Opens the live camera feed shown inside the framing frame. Safe to
  /// call again after [disposeCamera] (e.g. on app resume).
  Future<void> initCamera() async {
    try {
      final controller = await _cameraService.openBackCamera();
      cameraController = controller;
      _minZoom = await controller.getMinZoomLevel();
      _maxZoom = await controller.getMaxZoomLevel();
      cameraReady = true;
      cameraError = null;
    } catch (_) {
      cameraReady = false;
      cameraError = 'Camera access needed — enable it in Settings, or pick a photo from your gallery instead.';
    }
    notifyListeners();
  }

  /// Loads a thumbnail of the device's most recent gallery photo for the
  /// gallery-pick button. Fails silently (button just keeps showing its
  /// placeholder) if the photo-library permission isn't granted.
  Future<void> loadLatestGalleryThumbnail() async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.hasAccess) return;
    final albums = await PhotoManager.getAssetPathList(type: RequestType.image, onlyAll: true);
    if (albums.isEmpty) return;
    final recent = await albums.first.getAssetListRange(start: 0, end: 1);
    if (recent.isEmpty) return;
    final file = await recent.first.file;
    if (file == null) return;
    latestGalleryThumbnail = file;
    notifyListeners();
  }

  Future<void> disposeCamera() async {
    final controller = cameraController;
    cameraController = null;
    cameraReady = false;
    await controller?.dispose();
  }

  /// Guards both capture entry points against a second tap. Shuttering
  /// and the gallery picker are both slow enough that another tap lands
  /// before the first finishes, and `takePicture` throws
  /// "Previous capture has not returned yet" rather than queueing — which
  /// used to escape as an unhandled exception.
  bool _capturing = false;

  /// Takes a photo from the live camera feed, then runs the real analysis.
  /// [onDone] fires once a photo was analyzed successfully, so the view can
  /// navigate to the verdict screen.
  Future<void> captureFromCamera(VoidCallback onDone) async {
    if (_capturing || !cameraReady || cameraController == null) return;
    _capturing = true;
    // Shown before the shutter, not after: on a real device `takePicture`
    // can take a second or more, and without this the button looks dead.
    phase = CapturePhase.analyzing;
    error = null;
    notifyListeners();
    try {
      final XFile shot = await cameraController!.takePicture();
      await _analyze(File(shot.path), onDone);
    } on CameraException catch (e) {
      _failCapture(
        e.description == null || e.description!.isEmpty
            ? "Couldn't take the photo. Try again, or pick one from your gallery."
            : "Couldn't take the photo — ${e.description}",
      );
    } catch (_) {
      _failCapture(
        "Couldn't take the photo. Try again, or pick one from your gallery.",
      );
    } finally {
      _capturing = false;
    }
  }

  /// Same as [captureFromCamera], but picks the photo from the gallery.
  Future<void> captureFromGallery(VoidCallback onDone) async {
    if (_capturing) return;
    _capturing = true;
    try {
      final File? file = await _imageService.pickFromGallery();
      if (file == null) return; // user cancelled the picker
      await _analyze(file, onDone);
    } catch (_) {
      _failCapture("Couldn't open that photo. Try a different one.");
    } finally {
      _capturing = false;
    }
  }

  /// Puts the screen back in a usable state after a failed capture, so the
  /// user can retry instead of facing a frozen overlay.
  void _failCapture(String message) {
    error = message;
    outfitImage = null;
    phase = CapturePhase.framing;
    notifyListeners();
  }

  Future<void> _analyze(File file, VoidCallback onDone) async {
    outfitImage = file;
    phase = CapturePhase.analyzing;
    error = null;
    notifyListeners();

    try {
      analysis = await _geminiService.analyzeOutfit(
        outfitImage: file,
        profile: StyleProfile(
          gender: _baseProfile.gender,
          primaryStyle: _baseProfile.primaryStyle,
          preferredSilhouettes: _baseProfile.preferredSilhouettes,
          preferredOccasions: [occasion],
          focusAreas: _baseProfile.focusAreas,
        ),
      );
      onDone();
    } catch (e) {
      error = e is GeminiServiceException
          ? e.message
          : 'Something went wrong. Please try again.';
      phase = CapturePhase.framing;
      notifyListeners();
    }
  }

  void clearError() {
    error = null;
  }

  void reset() {
    phase = CapturePhase.framing;
    outfitImage = null;
    analysis = null;
    error = null;
    notifyListeners();
  }

  List<String> get analyzingSteps => [
        'finding the silhouette',
        'reading colour relationships',
        'checking fit against ${occasion.toLowerCase()}',
      ];

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }
}
