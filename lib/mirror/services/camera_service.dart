import 'package:camera/camera.dart';

/// Wraps the `camera` plugin behind a small API, keeping controller
/// setup/permission handling out of the widget/viewmodel layer.
class CameraService {
  /// Briefly opens and disposes a camera, purely to trigger/resolve the OS
  /// permission dialog early (e.g. from onboarding). Never throws — a
  /// denial here just means it's asked again, properly, on the capture
  /// screen itself.
  Future<void> primePermission() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final controller = CameraController(cameras.first, ResolutionPreset.low, enableAudio: false);
      await controller.initialize();
      await controller.dispose();
    } catch (_) {
      // Ignored — the capture screen surfaces this properly if it recurs.
    }
  }

  Future<CameraController> openBackCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw CameraException('noCamerasAvailable', 'No camera found on this device.');
    }
    final description = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(description, ResolutionPreset.high, enableAudio: false);
    await controller.initialize();
    return controller;
  }
}
