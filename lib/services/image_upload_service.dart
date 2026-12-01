import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';

/// A picked image that is not uploaded yet.
class PickedImage {
  const PickedImage({required this.bytes, required this.name});
  final List<int> bytes;
  final String name;
}

/// Picks an image from the gallery and uploads it to Cloudinary
/// (unsigned upload, like the professor's slides).
class ImageUploadService {
  static const _cloudName = 'dtc3jr6gg';
  static const _uploadPreset = 'confession_preset';

  final CloudinaryPublic _cloudinary =
      CloudinaryPublic(_cloudName, _uploadPreset, cache: false);
  final ImagePicker _picker = ImagePicker();

  /// Opens the gallery. Returns null if the user cancels.
  Future<PickedImage?> pick() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (file == null) return null;
    return PickedImage(bytes: await file.readAsBytes(), name: file.name);
  }

  /// Uploads to Cloudinary and returns the secure URL.
  Future<String> upload(PickedImage image) async {
    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromBytesData(
        image.bytes,
        identifier: image.name,
        resourceType: CloudinaryResourceType.Image,
      ),
    );
    return response.secureUrl;
  }
}