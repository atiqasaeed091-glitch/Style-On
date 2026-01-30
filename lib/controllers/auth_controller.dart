import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:myapp/services/auth/auth_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:myapp/otp_screen/otp_screen.dart';
import 'package:myapp/username_screen/username_screen.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_dashboard_screen.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  // Observable states
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final termsAccepted = false.obs;
  final rememberMe = false.obs;

  // Text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Store email for OTP verification
  final userEmail = ''.obs;

  // Observable password requirements
  final hasMinLength = false.obs;
  final hasUppercase = false.obs;
  final hasLowercase = false.obs;
  final hasNumber = false.obs;
  final hasSpecialChar = false.obs;

  // Form keys
  final signUpFormKey = GlobalKey<FormState>();
  final loginFormKey = GlobalKey<FormState>();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void toggleTermsAccepted() {
    termsAccepted.value = !termsAccepted.value;
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  // Sign up method
  Future<void> signUp() async {
    if (!signUpFormKey.currentState!.validate()) {
      return;
    }

    if (!termsAccepted.value) {
      _showErrorDialog('Please accept the terms and conditions');
      return;
    }

    isLoading.value = true;

    try {
      final result = await _authService.signUpWithEmail(
        name: '', // Name will be collected after OTP verification
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      isLoading.value = false;

      if (result['success']) {
        // Store email for OTP verification
        userEmail.value = emailController.text.trim();
        
        Get.snackbar(
          'Success',
          result['message'],
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // Navigate to OTP screen for email verification
        Get.to(() => const OtpScreen(), arguments: {
          'email': userEmail.value,
          'fromSignup': true,
        });

        // Clear form
        clearSignUpForm();
      } else {
        // Show themed error dialog for signup errors (including "account already exists")
        _showErrorDialog(result['message']);
      }
    } catch (e) {
      isLoading.value = false;
      _showErrorDialog('An unexpected error occurred');
    }
  }

  // Sign in with email
  Future<void> signIn() async {
    if (!loginFormKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    final result = await _authService.signInWithEmail(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    isLoading.value = false;

    if (result['success']) {
      Get.snackbar(
        'Success',
        result['message'],
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Check user role and navigate to appropriate screen
      await _navigateBasedOnRole();
    } else {
      // Show themed error dialog for incorrect credentials
      _showErrorDialog(result['message']);
    }
  }

  // Show themed error dialog
  void _showErrorDialog(String message) {
    // Determine if this is an "account already exists" error
    final isAccountExists = message.toLowerCase().contains('already') || 
                           message.toLowerCase().contains('exist');
    
    final icon = isAccountExists 
        ? Icons.person_outline_rounded 
        : Icons.error_outline_rounded;
    
    final title = isAccountExists 
        ? 'Account Already Exists' 
        : message.toLowerCase().contains('login') || message.toLowerCase().contains('credential')
            ? 'Login Failed'
            : 'Error';
    
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Message
              Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // OK/Try Again Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back(); // Close dialog
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFF06292),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isAccountExists ? 'OK' : 'Try Again',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Show themed terms and conditions dialog
  void showTermsDialog({bool toggleCheckbox = true}) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.7),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Terms of Services',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Message
              Expanded(
                child: SingleChildScrollView(
                  child: const Text(
                    'Welcome to Style On! By using our platform, you agree to comply with our terms. We provide a marketplace connecting users with salon services. \n\n'
                    '1. Acceptable Use: You agree to use the app for its intended purpose of booking and managing salon services.\n\n'
                    '2. Bookings: All bookings are subject to salon availability and their specific cancellation policies.\n\n'
                    '3. Accounts: You are responsible for maintaining the confidentiality of your account credentials.\n\n'
                    '4. Privacy: Your use of the app is also governed by our Privacy Policy.\n\n'
                    'We reserve the right to update these terms at any time to improve our services and protect our community.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontFamily: 'Urbanist',
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (toggleCheckbox) {
                      termsAccepted.value = true;
                    }
                    Navigator.of(Get.context!, rootNavigator: true).pop(); // Close dialog
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFF06292),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Show themed privacy policy dialog
  void showPrivacyPolicyDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.privacy_tip_outlined,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Privacy Policy',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Urbanist',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Message
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPrivacySection(
                        Icons.location_on_outlined,
                        'Location Access',
                        'We use your location to show you the nearest salons and calculate travel distances for your convenience.',
                      ),
                      _buildPrivacySection(
                        Icons.camera_alt_outlined,
                        'Camera & Gallery',
                        'Access is needed for uploading profile pictures and salon owners to showcase their services and salon environment.',
                      ),
                      _buildPrivacySection(
                        Icons.notifications_active_outlined,
                        'Notifications',
                        'We send notifications to keep you updated on your booking status, new messages, and exclusive offers.',
                      ),
                      _buildPrivacySection(
                        Icons.security_outlined,
                        'Data Security',
                        'Your personal information is stored securely. We do not share your data with third parties without your explicit consent.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(Get.context!, rootNavigator: true).pop(); // Close dialog
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFF06292),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Urbanist',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildPrivacySection(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    fontFamily: 'Urbanist',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Urbanist',
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Navigate to appropriate screen based on user role
  Future<void> _navigateBasedOnRole() async {
    try {
      final userId = _authService.currentUser?.id;
      if (userId == null) {
        Get.offAll(() => const BottomNavBar());
        return;
      }

      // Import required services
      final userService = Get.find<UserService>();
      final userProfile = await userService.getUserProfile(userId);

      if (userProfile?.isSalonOwner ?? false) {
        // Navigate to salon owner dashboard
        Get.offAll(() => const SaloonOwnerDashboardScreen());
      } else {
        // Navigate to customer home screen
        Get.offAll(() => const BottomNavBar());
      }
    } catch (e) {
      print('Error checking user role: $e');
      // Default to customer home screen
      Get.offAll(() => const BottomNavBar());
    }
  }

  // Verify OTP code
  Future<void> verifyOTP(String otp, String email) async {
    isLoading.value = true;

    final result = await _authService.verifyEmailOTP(
      email: email,
      otp: otp,
    );

    isLoading.value = false;

    if (result['success']) {
      Get.snackbar(
        'Success',
        result['message'],
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

            // Navigate to username screen to collect name
      Get.to(() => const UsernameScreen());
    } else {
      Get.snackbar(
        'Error',
        result['message'],
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Resend OTP
  Future<void> resendOTP(String email) async {
    final result = await _authService.resendOTP(email);
    
    Get.snackbar(
      result['success'] ? 'Success' : 'Error',
      result['message'],
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: result['success'] ? Colors.green : Colors.red,
      colorText: Colors.white,
    );
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    if (email.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final result = await _authService.resetPassword(email.trim());

    Get.snackbar(
      result['success'] ? 'Success' : 'Error',
      result['message'],
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: result['success'] ? Colors.green : Colors.red,
      colorText: Colors.white,
    );
  }

  // Show forgot password dialog
  void showForgotPasswordDialog() {
    final resetEmailController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Reset Password'),
        content: TextField(
          controller: resetEmailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'Enter your email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              resetEmailController.dispose();
              Get.back();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              resetPassword(resetEmailController.text);
              resetEmailController.dispose();
              Get.back();
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    Get.offAllNamed('/login');
  }

  // Clear forms
  void clearSignUpForm() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    termsAccepted.value = false;
  }

  void clearLoginForm() {
    emailController.clear();
    passwordController.clear();
    rememberMe.value = false;
  }

  // Observable for password strength
  final passwordStrength = 0.0.obs;
  final passwordStrengthText = ''.obs;
  final passwordStrengthColor = Colors.red.obs;

  // Check password strength
  void checkPasswordStrength(String password) {
    if (password.isEmpty) {
      passwordStrength.value = 0.0;
      passwordStrengthText.value = '';
      passwordStrengthColor.value = Colors.red;
      hasMinLength.value = false;
      hasUppercase.value = false;
      hasLowercase.value = false;
      hasNumber.value = false;
      hasSpecialChar.value = false;
      return;
    }

    int strength = 0;
    
    // Check length
    hasMinLength.value = password.length >= 8;
    if (password.length >= 8) strength++;
    if (password.length >= 12) strength++;
    
    // Check for lowercase
    hasLowercase.value = password.contains(RegExp(r'[a-z]'));
    if (hasLowercase.value) strength++;
    
    // Check for uppercase
    hasUppercase.value = password.contains(RegExp(r'[A-Z]'));
    if (hasUppercase.value) strength++;
    
    // Check for numbers
    hasNumber.value = password.contains(RegExp(r'[0-9]'));
    if (hasNumber.value) strength++;
    
    // Check for special characters
    hasSpecialChar.value = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    if (hasSpecialChar.value) strength++;

    // Calculate strength percentage
    passwordStrength.value = strength / 6;
    
    // Set strength text and color
    if (strength <= 2) {
      passwordStrengthText.value = 'Weak';
      passwordStrengthColor.value = Colors.red;
    } else if (strength <= 4) {
      passwordStrengthText.value = 'Medium';
      passwordStrengthColor.value = Colors.orange;
    } else {
      passwordStrengthText.value = 'Strong';
      passwordStrengthColor.value = Colors.green;
    }
  }

  // Validators
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
}
