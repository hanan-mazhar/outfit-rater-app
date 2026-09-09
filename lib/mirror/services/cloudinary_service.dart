import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'app_config.dart';

/// Thrown when an outfit photo can't be uploaded.
class CloudinaryException implements Exception {
  final String message;
  CloudinaryException(this.message);

  @override
  String toString() => message;
}

/// Uploads outfit photos to Cloudinary using an *unsigned* upload preset.
///
/// Unsigned is deliberate: a signed upload needs the Cloudinary API
/// secret, and anything shipped inside an app binary is readable by
/// anyone who downloads it. The preset itself is what constrains where
/// these land, so it must be configured as "Unsigned" in the Cloudinary
/// dashboard.
class CloudinaryService {
  /// Returns the hosted URL plus the public id (kept so a fit's photo can
  /// be deleted later if the user removes it).
  Future<({String url, String publicId})> uploadOutfitPhoto(File image) async {
    if (AppConfig.cloudinaryCloudName.isEmpty) {
      throw CloudinaryException(
        'Cloudinary cloud name is not configured. '
        'Run with --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name',
      );
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
      '${AppConfig.cloudinaryCloudName}/image/upload',
    );

    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', image.path));

      final response = await http.Response.fromStream(await request.send());
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CloudinaryException(_errorFrom(response));
      }

      final body = jsonDecode(response.body);
      if (body is! Map || body['secure_url'] == null) {
        throw CloudinaryException("Couldn't read the upload response.");
      }
      return (
        url: body['secure_url'].toString(),
        publicId: (body['public_id'] ?? '').toString(),
      );
    } on CloudinaryException {
      rethrow;
    } on SocketException {
      throw CloudinaryException(
        'No internet connection, so the photo could not be uploaded.',
      );
    } catch (_) {
      throw CloudinaryException("Couldn't upload the photo. Please try again.");
    }
  }

  String _errorFrom(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final error = body['error'];
        if (error is Map && error['message'] != null) {
          return error['message'].toString();
        }
      }
    } catch (_) {
      // fall through to the generic message below
    }
    return 'Photo upload failed (HTTP ${response.statusCode}).';
  }
}
