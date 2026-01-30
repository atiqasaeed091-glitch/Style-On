import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:myapp/login_screen/login_screen.dart';
import 'package:myapp/splash_screen/splash_goodies.dart';
import 'package:page_transition/page_transition.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/user/user_role_service.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_dashboard_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final UserService _userService = UserService();
  final UserRoleService _userRoleService = UserRoleService();
  final Connectivity _connectivity = Connectivity();

  @override
  void initState() {
    super.initState();
    _checkInternetAndProceed();
  }

  Future<void> _checkInternetAndProceed() async {
    // Wait for splash animation duration
    await Future.delayed(const Duration(milliseconds: 3000));

    if (!mounted) return;

    // Check internet connectivity
    final hasInternet = await _checkInternetConnection();
    
    if (!hasInternet) {
      // Show dialog if no internet
      _showNoInternetDialog();
    } else {
      // Proceed with auth check
      _checkAuthAndNavigate();
    }
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      
      // Check if device has any network connection
      if (connectivityResult.contains(ConnectivityResult.none)) {
        return false;
      }
      
      return true;
    } catch (e) {
      print('❌ Error checking connectivity: $e');
      return false;
    }
  }

  void _showNoInternetDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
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
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                const Text(
                  'No Internet Connection',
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
                const Text(
                  'Please connect to the internet to continue using the app.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Buttons
                Row(
                  children: [
                    // Quit Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          SystemNavigator.pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Quit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Urbanist',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Retry Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          // Re-check internet connection
                          _checkInternetAndProceed();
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
                          'Retry',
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
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _checkAuthAndNavigate() async {
    if (!mounted) return;

    try {
      // Check if user is logged in
      final userId = await _userService.getCurrentUserId();
      
      if (userId != null) {
        print('✅ User is logged in: $userId');
        
        // Check user role to determine which home screen to show
        final isSalonOwner = await _userRoleService.shouldShowSalonOwnerDashboard(userId);
        
        if (!mounted) return;
        
        if (isSalonOwner) {
          print('🏪 Navigating to Salon Owner Dashboard');
          Navigator.of(context).pushReplacement(
            PageTransition(
              type: PageTransitionType.bottomToTop,
              child: const SaloonOwnerDashboardScreen(),
              duration: const Duration(milliseconds: 300),
            ),
          );
        } else {
          print('👤 Navigating to Customer Home Screen');
          // FCM handles background notifications - no need for WebSocket subscription
          Navigator.of(context).pushReplacement(
            PageTransition(
              type: PageTransitionType.bottomToTop,
              child: const BottomNavBar(),
              duration: const Duration(milliseconds: 300),
            ),
          );
        }
      } else {
        print('❌ No user logged in, showing login screen');
        // No user logged in, show login screen
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          PageTransition(
            type: PageTransitionType.bottomToTop,
            child: const LoginScreen(),
            duration: const Duration(milliseconds: 300),
          ),
        );
      }
    } catch (e) {
      print('❌ Error checking auth status: $e');
      // On error, default to login screen
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const LoginScreen(),
          duration: const Duration(milliseconds: 300),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SplashGoodies(),
    );
  }
}
