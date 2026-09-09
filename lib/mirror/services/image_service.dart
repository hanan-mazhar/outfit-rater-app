import 'dart:io';

import 'package:image_picker/image_picker.dart';

/// Wraps all image selection logic behind a single API, keeping the
/// picker dependency out of the widget/viewmodel layer.
class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    return file == null ? null : File(file.path);
  }

  Future<File?> pickFromCamera() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1600,
      preferredCameraDevice: CameraDevice.rear,
    );
    return file == null ? null : File(file.path);
  }
}
