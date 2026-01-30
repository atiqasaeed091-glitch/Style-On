import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:myapp/saloon_setup_screen/add_location_screen.dart';
import 'package:myapp/saloon_setup_screen/add_services_screen.dart';
import 'package:myapp/saloon_setup_screen/availability_screen.dart';
import 'package:myapp/saloon_setup_screen/add_profile_image_screen.dart';
import 'package:myapp/saloon_setup_screen/home_service_availability_screen.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_dashboard_screen.dart';
import 'package:myapp/saloon_owner_dashboard/update_phone_number_screen.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/salon/salon_service.dart';

class SaloonSetupScreen extends StatefulWidget {
  const SaloonSetupScreen({super.key});

  @override
  State<SaloonSetupScreen> createState() => _SaloonSetupScreenState();
}

class _SaloonSetupScreenState extends State<SaloonSetupScreen> {
  final List<bool> _todoItems = List.generate(6, (index) => false);
  int _completedItems = 0;

  final List<String> _todoTitles = [
    'Add Your location',
    'Add your top services',
    'Manage your availability',
    'Add your profile image',
    'Update Phone Number',
    'Home Service Availability',
  ];

  final SaloonSetupController _setupController = Get.put(SaloonSetupController());

  @override
  void initState() {
    super.initState();
    _completedItems = _todoItems.where((item) => item).length;
    _loadExistingSalonData();
  }

  Future<void> _loadExistingSalonData() async {
    await _setupController.loadExistingSalon();
    
    // Check phone number from database
    final salonService = SalonService();
    final userService = UserService();
    final userId = userService.currentUserId;
    final salon = userId != null ? await salonService.getSalonByOwnerId(userId) : null;
    
    setState(() {
      _todoItems[0] = _setupController.salonAddress != null && _setupController.salonAddress!.isNotEmpty;
      _todoItems[1] = _setupController.selectedServices.isNotEmpty;
      _todoItems[2] = _setupController.workingHours != null;
      _todoItems[3] = _setupController.profileImagePath != null && _setupController.profileImagePath!.isNotEmpty;
      _todoItems[4] = salon != null && salon.phoneNumber != null && salon.phoneNumber!.isNotEmpty;
      _todoItems[5] = true;
    });
    _updateProgress();
  }

  void _updateProgress() {
    setState(() {
      _completedItems = _todoItems.where((item) => item).length;
    });
  }
  
  void _completeSalonSetup() async {
    print('=== COMPLETING SALON SETUP ===');
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFFB8296D))),
    );
    
    final userService = UserService();
    final userId = userService.currentUserId;
    
    if (userId != null) {
      final updated = await userService.switchToSalonOwner(userId);
      
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
      }
      
      if (updated) {
        print('✅ User updated to salon owner');
        
        Get.snackbar(
          'Success!',
          'Your salon has been set up successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.off(() => const SaloonOwnerDashboardScreen());
      } else {
        print('⚠️ Failed to update user to salon owner');
        Get.snackbar(
          'Error',
          'Failed to complete setup. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
      }
      
      Get.snackbar(
        'Error',
        'User not found. Please login again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _handleTodoTap(int index) async {
    bool? result;

    switch (index) {
      case 0:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddLocationScreen(
              onLocationAdded: (locationData) {
                _setupController.setLocation(
                  locationData['address'],
                  locationData['latitude'],
                  locationData['longitude'],
                );
              },
            ),
          ),
        );
        
        if (result == true) {
          Get.showSnackbar(const GetSnackBar(
            message: 'Saving location...',
            duration: Duration(seconds: 1),
            showProgressIndicator: true,
          ));
          await _setupController.saveLocation();
        }
        break;
        
      case 1:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddServicesScreen(
              initialServices: _setupController.selectedServices,
              onServicesAdded: (services) {
                _setupController.setServices(services);
              },
            ),
          ),
        );
        
        if (result == true) {
          Get.showSnackbar(const GetSnackBar(
            message: 'Saving services...',
            duration: Duration(seconds: 1),
            showProgressIndicator: true,
          ));
          await _setupController.saveServices();
        }
        break;
        
      case 2:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AvailabilityScreen(
              initialAvailability: _setupController.workingHours,
              onAvailabilitySet: (availability) {
                _setupController.setWorkingHours(availability);
              },
            ),
          ),
        );
        
        if (result == true) {
          Get.showSnackbar(const GetSnackBar(
            message: 'Saving availability...',
            duration: Duration(seconds: 1),
            showProgressIndicator: true,
          ));
          await _setupController.saveAvailability();
        }
        break;
        
      case 3:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddProfileImageScreen(
              initialImagePath: _setupController.profileImagePath,
              initialTagline: _setupController.salonTagline,
              initialDescription: _setupController.salonDescription,
              onImageAdded: (imagePath, tagline, description) {
                _setupController.setProfileImage(imagePath, tagline, description);
              },
            ),
          ),
        );
        
        if (result == true) {
          Get.showSnackbar(const GetSnackBar(
            message: 'Saving profile...',
            duration: Duration(seconds: 1),
            showProgressIndicator: true,
          ));
          await _setupController.saveProfileImage();
        }
        break;
        
      case 4:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const UpdatePhoneNumberScreen(),
          ),
        );
        break;
        
      case 5:
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomeServiceAvailabilityScreen(
              initialOffersHomeService: _setupController.offersHomeService,
              initialRadiusKm: _setupController.homeServiceRadius,
              onHomeServiceSet: (offersHomeService, radiusKm) {
                _setupController.setHomeService(offersHomeService, radiusKm);
              },
            ),
          ),
        );
        
        if (result == true) {
          Get.showSnackbar(const GetSnackBar(
            message: 'Saving settings...',
            duration: Duration(seconds: 1),
            showProgressIndicator: true,
          ));
          await _setupController.saveHomeServiceSettings();
        }
        break;
    }

    if (result == true) {
      setState(() {
        _todoItems[index] = true;
      });
      _updateProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar color to match gradient
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFFB8296D),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: Stack(
        children: [
          // Gradient Header Section
          Column(
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB8296D), Color(0xFF8B3A62)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: MediaQuery.of(context).padding.top + 40),
                    
                    // Tagline
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Feel Beautiful, Be Confident\nUnleashes Your Inner Glow',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ],
          ),
            
            // Content Card
            Positioned(
              top: MediaQuery.of(context).padding.top + 130,
              left: 16,
              right: 16,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Section
                    Text(
                      'Setup your Profile',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _completedItems / 6,
                              minHeight: 6,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFB8296D),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$_completedItems/6',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // TO DO Section
                    const Text(
                      'TO DO',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.black87,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // TODO Items
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: _todoTitles.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildTodoItem(
                              _todoTitles[index],
                              _todoItems[index],
                              () => _handleTodoTap(index),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Bottom Navigation
                    Row(
                      children: [
                        // Back Button
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.grey,
                            size: 26,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        const Spacer(),
                        
                        // Next Button
                        ElevatedButton(
                          onPressed: _setupController.isSetupComplete
                              ? () => _completeSalonSetup()
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B3A62),
                            disabledBackgroundColor: Colors.grey.shade300,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildTodoItem(String title, bool isCompleted, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            // Checkmark
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted ? const Color(0xFFB8296D) : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            
            // Title
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
