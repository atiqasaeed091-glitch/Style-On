import 'package:get/get.dart';
import 'package:myapp/services/auth/auth_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/models/user_model.dart';

class AuthViewModel extends GetxController {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  // Observables
  final _isLoading = false.obs;
  final _isAuthenticated = false.obs;
  final _currentUser = Rxn<UserModel>();
  final _errorMessage = ''.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  bool get isAuthenticated => _isAuthenticated.value;
  UserModel? get currentUser => _currentUser.value;
  String get errorMessage => _errorMessage.value;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  /// Check if user is authenticated
  Future<void> checkAuthStatus() async {
    try {
      final userId = _userService.currentUserId;
      if (userId != null) {
        final user = await _userService.getUserProfile(userId);
        if (user != null) {
          _currentUser.value = user;
          _isAuthenticated.value = true;
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
      _isAuthenticated.value = false;
    }
  }

  /// Sign up with email
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final result = await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
      );

      if (result['success']) {
        // OTP sent successfully
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = result['message'] ?? 'Sign up failed';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Verify OTP
  Future<bool> verifyOTP({
    required String email,
    required String otp,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final result = await _authService.verifyOTP(
        email: email,
        otp: otp,
      );

      if (result['success']) {
        await checkAuthStatus();
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = result['message'] ?? 'OTP verification failed';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Sign in with email
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final result = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      if (result['success']) {
        await checkAuthStatus();
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = result['message'] ?? 'Sign in failed';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _isLoading.value = true;
      await _authService.signOut();
      _currentUser.value = null;
      _isAuthenticated.value = false;
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final result = await _authService.resetPassword(email);

      if (result['success']) {
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = result['message'] ?? 'Password reset failed';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }
}
