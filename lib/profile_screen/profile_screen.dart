import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/login_screen/login_screen.dart';
import 'package:myapp/profile_screen/widgets/profile_header.dart';
import 'package:myapp/profile_screen/widgets/profile_menu_item.dart';
import 'package:myapp/profile_screen/favorites_screen.dart';
import 'package:myapp/providers/cart_provider.dart';
import 'package:myapp/saloon_setup_screen/saloon_setup_screen.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_dashboard_screen.dart';
import 'package:myapp/services/user/user_role_service.dart';
import 'package:myapp/services/auth/auth_service.dart';
import 'package:myapp/services/auth/google_auth_service.dart';
import 'package:myapp/controllers/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserRoleService _userRoleService = UserRoleService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Get.put(AuthController()); // Ensure AuthController is available
  }

  void _showSwitchToSaloonDialog(BuildContext context) async {
    // Check if user is already a salon owner with a salon
    final hasSalon = await _userRoleService.currentUserHasSalonProfile();
    
    if (hasSalon) {
      // User already has a salon, navigate directly to dashboard
      _switchToSalonOwnerMode(context);
      return;
    }
    
    // Show confirmation dialog for first-time setup
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Switch to Saloon',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Are you sure you want to switch to Saloon mode? You will need to complete your saloon profile setup.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context); // Close bottom sheet
                        await _switchToSalonOwnerMode(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB8296D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        'Confirm',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<void> _switchToSalonOwnerMode(BuildContext context) async {
    // Prevent multiple clicks
    if (_isLoading) {
      print('Already loading, ignoring click');
      return;
    }
    
    print('=== SWITCH TO SALON OWNER MODE STARTED ===');
    
    // Show loading using state
    setState(() {
      _isLoading = true;
    });

    try {
      print('Checking if user has salon profile...');
      // Check if user already has a salon
      final hasSalon = await _userRoleService.currentUserHasSalonProfile();
      print('Has salon: $hasSalon');

      // Hide loading
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      if (hasSalon) {
        // User has a salon, switch role and navigate to dashboard
        print('User has salon, switching role...');
        final result = await _userRoleService.switchCurrentUserToSalonOwner();
        
        if (!result['success']) {
          print('Switch failed: ${result['message']}');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to switch role'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
          return;
        }
        
        print('Switch successful, navigating to dashboard...');
        Get.off(() => const SaloonOwnerDashboardScreen());
      } else {
        // User does not have a salon, navigate to setup WITHOUT switching role yet
        // The role switch will happen after setup is complete
        print('User has no salon, navigating to setup...');
        Get.to(() => const SaloonSetupScreen());
      }
    } catch (e, stackTrace) {
      print('=== ERROR IN SWITCH TO SALON OWNER ===');
      print('Error: $e');
      print('Stack trace: $stackTrace');
      
      // Hide loading
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      
      // Show error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'About',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 20),
              _buildAboutItem('Privacy Policy', () {
                Navigator.pop(context);
                authController.showPrivacyPolicyDialog();
              }),
              const Divider(),
              _buildAboutItem('Terms of Services', () {
                Navigator.pop(context);
                authController.showTermsDialog(toggleCheckbox: false);
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildAboutItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Are you sure you want to logout?',
                style: TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        // Logout using AuthService
                        await _authService.signOut();
                        
                        // Clear cart
                        final CartController cartController = Get.find();
                        cartController.cartItems.clear();
                        
                        // Navigate to login and clear all routes
                        if (context.mounted) {
                          Navigator.pop(context); // Close bottom sheet
                          Get.offAll(
                            () => const LoginScreen(),
                            transition: Transition.fadeIn,
                            duration: const Duration(milliseconds: 300),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                
                // Profile Header
                const ProfileHeader(),
                
                const SizedBox(height: 30),

                // Switch to User/Salon owner
                ProfileMenuItem(
                  icon: Icons.compare_arrows,
                  title: 'Switch to User/Salon owner',
                  subtitle: 'Switch services',
                  onTap: () => _showSwitchToSaloonDialog(context),
                ),
                
                const SizedBox(height: 15),

                // Favorites
                ProfileMenuItem(
                  icon: Icons.favorite,
                  title: 'Favorites',
                  subtitle: 'View your favorite salons',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FavoritesScreen(),
                      ),
                    );
                  },
                  showArrow: true,
                  iconColor: Colors.red,
                ),
                
                const SizedBox(height: 15),

                // About
                ProfileMenuItem(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Privacy Policy, Terms of Services',
                  onTap: () => _showAboutDialog(context),
                  showArrow: true,
                ),
                
                const SizedBox(height: 30),

                // Logout
                ProfileMenuItem(
                  icon: Icons.logout,
                  title: 'Logout',
                  onTap: () => _showLogoutDialog(context),
                  showArrow: true,
                  titleColor: Colors.red,
                  iconColor: Colors.red,
                ),
              ],
            ),
          ),
        ),
      ),
        ),
        // Loading overlay
        if (_isLoading)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
