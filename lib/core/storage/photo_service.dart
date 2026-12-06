import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickPhoto() async {
    final photo = await _picker.pickImage(
      source: ImageSource.gallery,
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
