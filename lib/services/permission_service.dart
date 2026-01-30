import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionService {
  /// Checks and requests gallery/photos permission.
  /// Handles different Android versions (Android 13+ vs older).
  static Future<bool> requestGalleryPermission() async {
    if (Platform.isIOS) {
      return await _requestIOSPermission();
    } else if (Platform.isAndroid) {
      return await _requestAndroidPermission();
    }
    return true; // Assume true for other platforms (web, etc.)
  }

  static Future<bool> _requestIOSPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  static Future<bool> _requestAndroidPermission() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = androidInfo.version.sdkInt;

    PermissionStatus status;
    
    if (sdkInt >= 33) {
      // Android 13+ (API 33+)
      // Request photos and videos permission
      status = await Permission.photos.request();
      
      // Also check videos for completeness if needed, but usually photos is enough for ImagePicker
      if (status.isDenied) {
        // Fallback for some devices/configurations
        status = await Permission.storage.request();
      }
    } else {
      // Android 12 and below
      status = await Permission.storage.request();
    }

    return status.isGranted;
  }

  /// Checks if permission is permanently denied.
  static Future<bool> isPermanentlyDenied() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        return await Permission.photos.isPermanentlyDenied;
      }
    }
    return await Permission.photos.isPermanentlyDenied || await Permission.storage.isPermanentlyDenied;
  }
}
