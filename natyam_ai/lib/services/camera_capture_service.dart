import 'dart:io';
import 'package:image_picker/image_picker.dart';

class CameraCaptureService {
  static final CameraCaptureService _instance = CameraCaptureService._internal();
  final ImagePicker _picker = ImagePicker();

  CameraCaptureService._internal();

  factory CameraCaptureService() {
    return _instance;
  }

  /// Capture a photo from the camera
  Future<File?> capturePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
      );

      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      print('Error capturing photo: $e');
      return null;
    }
  }

  /// Capture multiple photos
  Future<List<File>> captureMultiplePhotos(int count) async {
    List<File> photos = [];
    for (int i = 0; i < count; i++) {
      final photo = await capturePhoto();
      if (photo != null) {
        photos.add(photo);
      }
    }
    return photos;
  }
}
