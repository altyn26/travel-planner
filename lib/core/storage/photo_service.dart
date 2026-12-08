import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<PermissionStatus> requestCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted || status.isPermanentlyDenied || status.isRestricted) {
      return status;
    }

    return Permission.camera.request();
  }

  Future<bool> openSettings() {
    return openAppSettings();
  }

  Future<String?> pickPhoto({ImageSource source = ImageSource.gallery}) async {
    final photo = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (photo == null) return null;

    final directory = await getApplicationDocumentsDirectory();

    final extension = photo.name.split('.').last;

    final savedPhoto = await File(photo.path).copy(
      '${directory.path}/profile_photo_'
      '${DateTime.now().millisecondsSinceEpoch}.$extension',
    );

    return savedPhoto.path;
  }
}
