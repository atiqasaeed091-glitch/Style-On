import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_profile_header.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_profile_menu_item.dart';
import 'package:myapp/saloon_owner_dashboard/update_profile_screen.dart';
import 'package:myapp/saloon_owner_dashboard/update_phone_number_screen.dart';
import 'package:myapp/saloon_owner_dashboard/reviews_screen.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';
import 'package:myapp/services/auth/auth_service.dart';
import 'package:myapp/controllers/auth_controller.dart';
import 'package:myapp/login_screen/login_screen.dart';

class SaloonOwnerProfileScreen extends StatefulWidget {
  const SaloonOwnerProfileScreen({super.key});

  @override
  State<SaloonOwnerProfileScreen> createState() => _SaloonOwnerProfileScreenState();
}

class _SaloonOwnerProfileScreenState extends State<SaloonOwnerProfileScreen> {
  late final SaloonSetupController _setupController;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    print('\n📱 [SaloonOwnerProfileScreen] ========== SCREEN INIT START ==========');
    // Initialize or get existing controller
    _setupController = Get.put(SaloonSetupController());
    Get.put(AuthController()); // Ensure AuthController is available
    print('   Controller initialized: ${_setupController.salonId != null ? "Has salon ID" : "No salon ID"}');
    print('========== SCREEN INIT END ==========\n');
  }

  void _showSwitchToUserDialog(BuildContext context) {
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
                'Switch to User',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Are you sure you want to switch to User mode? You will be able to browse and book salon services.',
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
                      onPressed: () {
                        Navigator.pop(context); // Close bottom sheet
                        // Navigate back to user mode and remove all salon owner routes
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BottomNavBar(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B3A62),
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
    return Scaffold(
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
                const OwnerProfileHeader(),
                
                const SizedBox(height: 30),

                // Switch to User
                OwnerProfileMenuItem(
                  icon: Icons.compare_arrows,
                  title: 'Switch to User/Salon owner',
                  subtitle: 'Switch services',
                  onTap: () => _showSwitchToUserDialog(context),
                ),
                
                const SizedBox(height: 15),

                // Profile
                OwnerProfileMenuItem(
                  icon: Icons.edit_outlined,
                  title: 'Profile',
                  subtitle: 'Update Profile',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpdateProfileScreen(),
                      ),
                    );
                  },
                  showArrow: true,
                ),
                
                const SizedBox(height: 15),

                // Phone Number
                OwnerProfileMenuItem(
                  icon: Icons.phone_outlined,
                  title: 'Phone Number',
                  subtitle: 'Add or Update Phone Number',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpdatePhoneNumberScreen(),
                      ),
                    );
                  },
                  showArrow: true,
                ),
                
                const SizedBox(height: 15),

                // Reviews
                OwnerProfileMenuItem(
                  icon: Icons.star_rate,
                  title: 'Reviews',
                  subtitle: 'View and Reply to Customer Reviews',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReviewsScreen(),
                      ),
                    );
                  },
                  showArrow: true,
                ),
                
                const SizedBox(height: 15),

                // About
                OwnerProfileMenuItem(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Privacy Policy, Terms of Services',
                  onTap: () => _showAboutDialog(context),
                  showArrow: true,
                ),
                
                const SizedBox(height: 30),

                // Logout
                OwnerProfileMenuItem(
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
    );
  }
}
