import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/signup_screen/signup_screen.dart';
import 'package:myapp/login_screen/forgot_password_screen.dart';
import 'package:myapp/services/auth/google_auth_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_dashboard_screen.dart';
import 'package:page_transition/page_transition.dart';

class SocialLogin extends StatefulWidget {
  const SocialLogin({super.key});

  @override
  State<SocialLogin> createState() => _SocialLoginState();
}

class _SocialLoginState extends State<SocialLogin> {
  final GoogleAuthService _googleAuthService = GoogleAuthService();
  bool _isGoogleLoading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
    });

    try {
      final result = await _googleAuthService.signInWithGoogle();

      if (!mounted) return;

      if (result['success']) {
        // Show success message
        if (mounted) {
          Get.snackbar(
            'Success',
            'Signed in successfully!',
            backgroundColor: const Color(0xFF8B3A62),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
          );
        }

        // Check user role and navigate to appropriate screen
        await _navigateBasedOnRole(result['userId']);
      } else {
        // Show error message
        if (mounted) {
          Get.snackbar(
            'Error',
            result['message'] ?? 'Failed to sign in',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
        });
      }
    }
  }

  Future<void> _navigateBasedOnRole(String? userId) async {
    if (userId == null) {
      Get.offAll(() => const BottomNavBar());
      return;
    }

    try {
      final userService = UserService();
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: Divider(
                thickness: 1,
                color: Colors.grey[300],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Or continue with',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                thickness: 1,
                color: Colors.grey[300],
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: InkWell(
            onTap: _isGoogleLoading ? null : _handleGoogleSignIn,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isGoogleLoading
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFAD1457),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(
                          'https://www.google.com/images/branding/googleg/1x/googleg_standard_color_128dp.png',
                          height: 24,
                          width: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Login with Google',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Don't have an account?"),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  PageTransition(
                    type: PageTransitionType.rightToLeft,
                    child: const SignUpScreen(),
                    duration: const Duration(milliseconds: 300),
                  ),
                );
              },
              child: const Text(
                'Sign up',
                style: TextStyle(color: Color(0xFFAD1457)),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.rightToLeft,
                child: const ForgotPasswordScreen(),
                duration: const Duration(milliseconds: 300),
              ),
            );
          },
          child: Text(
            'Forget your Password?',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final bool isGoogle;
  final bool isLoading;
  final VoidCallback? onTap;

  const _SocialButton({
    required this.isGoogle,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: onTap == null ? Colors.grey[100] : Colors.white,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFAD1457),
                  ),
                )
              : (isGoogle ? _buildGoogleIcon() : _buildFacebookIcon()),
        ),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return CustomPaint(
      size: const Size(28, 28),
      painter: _GoogleIconPainter(),
    );
  }

  Widget _buildFacebookIcon() {
    return const Icon(
      Icons.facebook,
      size: 32,
      color: Color(0xFF1877F2),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw a gradient background circle
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF4285F4), // Google Blue
          Color(0xFFEA4335), // Google Red
          Color(0xFFFBBC05), // Google Yellow
          Color(0xFF34A853), // Google Green
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    // Draw background
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.15)),
      paint,
    );

    // Draw the "G" letter
    final textStyle = TextStyle(
      fontSize: size.width * 0.65,
      fontWeight: FontWeight.bold,
      foreground: Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white,
    );

    final textSpan = TextSpan(
      text: 'G',
      style: textStyle,
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    final xCenter = (size.width - textPainter.width) / 2;
    final yCenter = (size.height - textPainter.height) / 2;

    textPainter.paint(canvas, Offset(xCenter, yCenter));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
