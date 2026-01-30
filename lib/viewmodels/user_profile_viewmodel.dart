import 'dart:io';
import 'package:get/get.dart';
import 'package:myapp/models/user_model.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/storage/storage_service.dart';

class UserProfileViewModel extends GetxController {
  final UserService _userService = UserService();
  final StorageService _storageService = StorageService();

  // Observables
  final _isLoading = false.obs;
  final _errorMessage = ''.obs;
  final _currentUser = Rxn<UserModel>();
  final _profileImage = Rxn<File>();

  // Getters
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  UserModel? get currentUser => _currentUser.value;
  File? get profileImage => _profileImage.value;

  @override
  void onInit() {
    super.onInit();
    loadCurrentUser();
  }

  /// Load current user profile
  Future<void> loadCurrentUser() async {
    try {
      _isLoading.value = true;
      final userId = _userService.currentUserId;
      
      if (userId != null) {
        final user = await _userService.getUserProfile(userId);
        _currentUser.value = user;
      }
      
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading profile: $e';
      _isLoading.value = false;
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? name,
    String? phoneNumber,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final userId = _userService.currentUserId;
      if (userId == null) {
        _errorMessage.value = 'No user logged in';
        _isLoading.value = false;
        return false;
      }

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (address != null) updates['address'] = address;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;

      final success = await _userService.updateUserProfile(userId, updates);

      if (success) {
        await loadCurrentUser();
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to update profile';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Update profile image
  Future<bool> updateProfileImage(File imageFile) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final userId = _userService.currentUserId;
      if (userId == null) {
        _errorMessage.value = 'No user logged in';
        _isLoading.value = false;
        return false;
      }

      // Upload image
      final imageUrl = await _storageService.uploadProfileImage(
        userId: userId,
        imageFile: imageFile,
      );

      if (imageUrl == null) {
        _errorMessage.value = 'Failed to upload image';
        _isLoading.value = false;
        return false;
      }

      // Update user profile with new image URL
      final success = await _userService.updateUserProfile(
        userId,
        {'profile_image_url': imageUrl},
      );

      if (success) {
        await loadCurrentUser();
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to update profile image';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Set local profile image for preview
  void setProfileImage(File image) {
    _profileImage.value = image;
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }
}
