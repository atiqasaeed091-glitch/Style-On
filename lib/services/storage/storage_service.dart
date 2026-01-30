import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  // Storage buckets
  static const String profileImagesBucket = 'images';
  static const String salonImagesBucket = 'images';
  static const String serviceImagesBucket = 'images';

  /// Pick image from gallery
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  /// Pick image from camera
  Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  /// Upload image to Supabase Storage
  Future<String?> uploadImage({
    required File imageFile,
    required String bucket,
    required String path,
  }) async {
    try {
      final fileName = path.split('/').last;
      final String fullPath = '$path';

      // Upload to Supabase Storage
      await _supabase.storage.from(bucket).upload(
            fullPath,
            imageFile,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );

      // Get public URL
      final String publicUrl = _supabase.storage.from(bucket).getPublicUrl(fullPath);

      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  /// Upload profile image
  Future<String?> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    final path = 'users/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadImage(
      imageFile: imageFile,
      bucket: profileImagesBucket,
      path: path,
    );
  }

  /// Upload salon profile image
  Future<String?> uploadSalonProfileImage({
    required String salonId,
    required File imageFile,
  }) async {
    final path = 'salons/$salonId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadImage(
      imageFile: imageFile,
      bucket: salonImagesBucket,
      path: path,
    );
  }

  /// Upload salon cover image
  Future<String?> uploadSalonCoverImage({
    required String salonId,
    required File imageFile,
  }) async {
    final path = 'salons/$salonId/cover_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadImage(
      imageFile: imageFile,
      bucket: salonImagesBucket,
      path: path,
    );
  }

  /// Upload service image
  Future<String?> uploadServiceImage({
    required String serviceId,
    required File imageFile,
  }) async {
    final path = 'services/$serviceId/image_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadImage(
      imageFile: imageFile,
      bucket: serviceImagesBucket,
      path: path,
    );
  }

  /// Delete image from storage
  Future<bool> deleteImage({
    required String bucket,
    required String path,
  }) async {
    try {
      await _supabase.storage.from(bucket).remove([path]);
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  /// Get public URL for an existing file
  String getPublicUrl({
    required String bucket,
    required String path,
  }) {
    return _supabase.storage.from(bucket).getPublicUrl(path);
  }

  /// Extract path from public URL
  String? extractPathFromUrl(String publicUrl, String bucket) {
    try {
      final bucketPath = '/storage/v1/object/public/$bucket/';
      if (publicUrl.contains(bucketPath)) {
        return publicUrl.split(bucketPath).last;
      }
      return null;
    } catch (e) {
      print('Error extracting path from URL: $e');
      return null;
    }
  }

  /// Delete image by URL
  Future<bool> deleteImageByUrl({
    required String bucket,
    required String publicUrl,
  }) async {
    final path = extractPathFromUrl(publicUrl, bucket);
    if (path == null) return false;
    return deleteImage(bucket: bucket, path: path);
  }
}
