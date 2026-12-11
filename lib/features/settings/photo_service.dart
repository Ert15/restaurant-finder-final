import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:restaurant_finder/features/settings/photo_outcome.dart';

/// Asks for the camera permission at the tap, takes a photo and copies it to
/// the documents folder (NOT temporary - temporary can be wiped) (R31, R32).
class PhotoService {
  PhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<(PhotoOutcome, String?)> takePhoto() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      return (PhotoOutcome.permanentlyDenied, null);
    }
    if (!status.isGranted) return (PhotoOutcome.denied, null);

    final XFile? shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
    );
    if (shot == null) {
      return (PhotoOutcome.cancelled, null); // user pressed Cancel
    }

    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = File('${dir.path}/profile_$stamp.jpg');
    await File(shot.path).copy(target.path);
    return (PhotoOutcome.saved, target.path);
  }
}
