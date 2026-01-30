import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';
import 'package:myapp/saloon_setup_screen/add_location_screen.dart';
import 'package:myapp/saloon_setup_screen/add_services_screen.dart';
import 'package:myapp/saloon_setup_screen/availability_screen.dart';
import 'package:myapp/saloon_setup_screen/add_profile_image_screen.dart';
import 'package:myapp/saloon_setup_screen/home_service_availability_screen.dart';
import 'package:myapp/saloon_owner_dashboard/update_phone_number_screen.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/user/user_service.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  late final SaloonSetupController _setupController;
  final List<bool> _completedItems = List.generate(6, (index) => false);
  bool _isLoading = true;

  final List<String> _itemTitles = [
    'Update Your Location',
    'Update Your Services',
    'Manage Your Availability',
    'Update Your Profile Image',
    'Update Phone Number',
    'Home Service Availability',
  ];

  final List<IconData> _itemIcons = [
    Icons.location_on_outlined,
    Icons.content_cut_outlined,
    Icons.calendar_today_outlined,
    Icons.person_outline,
    Icons.phone_outlined,
    Icons.home_outlined,
  ];

  @override
  void initState() {
    super.initState();
    print('\n📝 [UpdateProfileScreen] ========== SCREEN INIT START ==========');
    // Try to get existing controller, or create one if it doesn't exist
    try {
      _setupController = Get.find<SaloonSetupController>();
      print('   Controller instance found');
    } catch (e) {
      print('   Controller not found, creating new instance');
      _setupController = Get.put(SaloonSetupController());
    }
    print('   Salon ID: ${_setupController.salonId ?? "None"}');
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    print('\n🔄 [UpdateProfileScreen] ========== LOADING EXISTING DATA START ==========');
    try {
      // Get salon data to check phone number
      final salonService = SalonService();
      final userService = UserService();
      final userId = userService.currentUserId;
      final salon = userId != null ? await salonService.getSalonByOwnerId(userId) : null;
      
      setState(() {
        // Check which items are completed based on controller data
        _completedItems[0] = _setupController.salonAddress != null && _setupController.salonAddress!.isNotEmpty;
        _completedItems[1] = _setupController.selectedServices.isNotEmpty;
        _completedItems[2] = _setupController.workingHours != null;
        _completedItems[3] = _setupController.profileImagePath != null && _setupController.profileImagePath!.isNotEmpty;
        _completedItems[4] = salon != null && salon.phoneNumber != null && salon.phoneNumber!.isNotEmpty;
        _completedItems[5] = true; // Home service is always available
        
        _isLoading = false;
      });

      print('   Completion status:');
      print('   - Location: ${_completedItems[0]}');
      print('   - Services: ${_completedItems[1]} (${_setupController.selectedServices.length} services)');
      print('   - Availability: ${_completedItems[2]}');
      print('   - Profile Image: ${_completedItems[3]}');
      print('   - Phone Number: ${_completedItems[4]}');
      print('   - Home Service: ${_completedItems[5]}');
      print('✅ [UpdateProfileScreen] Data loaded successfully');
      print('========== LOADING EXISTING DATA END ==========\n');
    } catch (e, stackTrace) {
      print('❌ [UpdateProfileScreen] Error loading data: $e');
      print('   Stack trace: $stackTrace');
      print('========== LOADING EXISTING DATA END (ERROR) ==========\n');
      
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleItemTap(int index) async {
    print('\n🔘 [UpdateProfileScreen] Item tapped: ${_itemTitles[index]} (index: $index)');
    bool? result;
    
    switch (index) {
      case 0:
        // Navigate to location screen
        print('   Navigating to Add Location Screen...');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddLocationScreen(
              onLocationAdded: (locationData) async {
                print('\n💾 [UpdateProfileScreen] Location added callback triggered');
                print('   Location Data: $locationData');
                
                // Update controller with new location data
                _setupController.setLocation(
                  locationData['address'],
                  locationData['latitude'],
                  locationData['longitude'],
                );
                
                // Now save to database
                final saveResult = await _setupController.saveLocation();
                if (saveResult['success'] == true) {
                  print('✅ [UpdateProfileScreen] Location saved to database');
                  setState(() {
                    _completedItems[0] = true;
                  });
                } else {
                  print('❌ [UpdateProfileScreen] Failed to save location: ${saveResult['message']}');
                }
              },
            ),
          ),
        );
        break;
      case 1:
        // Navigate to services screen
        print('   Navigating to Add Services Screen...');
        print('   Current services count: ${_setupController.selectedServices.length}');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddServicesScreen(
              initialServices: _setupController.selectedServices,
              onServicesAdded: (services) {
                print('\n💾 [UpdateProfileScreen] Services added callback triggered');
                print('   Services count: ${services.length}');
                // Services are already saved by AddServicesScreen.saveServices()
                // Just update the UI
                print('✅ [UpdateProfileScreen] Services saved by AddServicesScreen');
                setState(() {
                  _completedItems[1] = true;
                });
              },
            ),
          ),
        );
        break;
      case 2:
        // Navigate to availability screen
        print('   Navigating to Availability Screen...');
        print('   Has working hours: ${_setupController.workingHours != null}');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AvailabilityScreen(
              initialAvailability: _setupController.workingHours,
              onAvailabilitySet: (availability) async {
                print('\n💾 [UpdateProfileScreen] Availability set callback triggered');
                print('   Working hours data: ${availability.keys.length} days');
                // Controller.setWorkingHours is already called by the screen
                // Now save to database
                final saveResult = await _setupController.saveAvailability();
                if (saveResult['success'] == true) {
                  print('✅ [UpdateProfileScreen] Availability saved to database');
                  setState(() {
                    _completedItems[2] = true;
                  });
                } else {
                  print('❌ [UpdateProfileScreen] Failed to save availability: ${saveResult['message']}');
                }
              },
            ),
          ),
        );
        break;
      case 3:
        // Navigate to profile image screen
        print('   Navigating to Add Profile Image Screen...');
        print('   Current image path: ${_setupController.profileImagePath ?? "None"}');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddProfileImageScreen(
              initialImagePath: _setupController.profileImagePath,
              initialTagline: _setupController.salonTagline,
              initialDescription: _setupController.salonDescription,
              onImageAdded: (imagePath, tagline, description) async {
                print('\n💾 [UpdateProfileScreen] Profile image added callback triggered');
                print('   Image path: $imagePath');
                print('   Tagline: $tagline');
                // Controller.setProfileImage is already called by the screen
                // Now save to database
                final saveResult = await _setupController.saveProfileImage();
                if (saveResult['success'] == true) {
                  print('✅ [UpdateProfileScreen] Profile image saved to database');
                  setState(() {
                    _completedItems[3] = true;
                  });
                } else {
                  print('❌ [UpdateProfileScreen] Failed to save profile image: ${saveResult['message']}');
                }
              },
            ),
          ),
        );
        break;
      case 4:
        // Navigate to phone number screen
        print('   Navigating to Update Phone Number Screen...');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const UpdatePhoneNumberScreen(),
          ),
        );
        if (result == true) {
          setState(() {
            _completedItems[4] = true;
          });
        }
        break;
      case 5:
        // Navigate to home service screen
        print('   Navigating to Home Service Availability Screen...');
        print('   Current offers home service: ${_setupController.offersHomeService}');
        print('   Current radius: ${_setupController.homeServiceRadius} km');
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomeServiceAvailabilityScreen(
              initialOffersHomeService: _setupController.offersHomeService,
              initialRadiusKm: _setupController.homeServiceRadius,
              onHomeServiceSet: (offersHomeService, radiusKm) async {
                print('\n💾 [UpdateProfileScreen] Home service set callback triggered');
                print('   Offers home service: $offersHomeService');
                print('   Radius: $radiusKm km');
                // Controller.setHomeService is already called by the screen
                // Now save to database
                final saveResult = await _setupController.saveHomeServiceSettings();
                if (saveResult['success'] == true) {
                  print('✅ [UpdateProfileScreen] Home service settings saved to database');
                  setState(() {
                    _completedItems[5] = true;
                  });
                } else {
                  print('❌ [UpdateProfileScreen] Failed to save home service settings: ${saveResult['message']}');
                }
              },
            ),
          ),
        );
        break;
    }

    if (result == true) {
      print('✅ [UpdateProfileScreen] Navigation returned success for: ${_itemTitles[index]}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Color(0xFF8B3A62),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      print('ℹ️ [UpdateProfileScreen] Navigation returned without success for: ${_itemTitles[index]}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            print('🔙 [UpdateProfileScreen] Back button pressed');
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Update Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    
                    const Text(
                      'Update Your Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    const Text(
                      'Update any of your profile information',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Update Items List
                    Expanded(
                      child: ListView.separated(
                        itemCount: _itemTitles.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildUpdateItem(
                            title: _itemTitles[index],
                            icon: _itemIcons[index],
                            isCompleted: _completedItems[index],
                            onTap: () => _handleItemTap(index),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildUpdateItem({
    required String title,
    required IconData icon,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B3A62).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF8B3A62),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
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
            if (isCompleted)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}

