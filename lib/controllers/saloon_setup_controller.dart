import 'package:get/get.dart';
import 'dart:io';

import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/storage/storage_service.dart';
import 'package:myapp/services/salon/salon_services_management_service.dart';
import 'package:myapp/services/user/user_service.dart';

class SaloonSetupController extends GetxController {
  // Services used to persist data to Supabase
  final SalonService _salonService = SalonService();
  final StorageService _storageService = StorageService();
  final SalonServicesManagementService _servicesManagementService = SalonServicesManagementService();
  final UserService _userService = UserService();
  
  // All fields that need to persist across setup screens
  String? salonId;
  String? salonAddress;
  double? salonLatitude;
  double? salonLongitude;
  List<Map<String, dynamic>> selectedServices = [];
  List<Map<String, dynamic>> selectedPackages = [];
  Map<String, dynamic>? workingHours;
  String? profileImagePath;
  String? salonTagline;
  String? salonDescription;
  bool offersHomeService = false;
  int homeServiceRadius = 0;

  /// Check if all required setup steps are completed
  bool get isSetupComplete {
    final hasLocation = salonAddress != null && salonAddress!.isNotEmpty;
    final hasServices = selectedServices.isNotEmpty;
    final hasWorkingHours = workingHours != null && workingHours!.isNotEmpty;
    final hasProfileImage = profileImagePath != null && profileImagePath!.isNotEmpty;
    // Home service is optional but has a default value
    final hasHomeServiceSet = true; // Always true since it has a default
    return hasLocation && hasServices && hasWorkingHours && hasProfileImage && hasHomeServiceSet;
  }

  void setLocation(String address, double? latitude, double? longitude) {
    print('🗺️ [SaloonSetupController] setLocation called');
    print('   Address: $address');
    print('   Latitude: $latitude');
    print('   Longitude: $longitude');
    salonAddress = address;
    salonLatitude = latitude;
    salonLongitude = longitude;
    update();
    print('✅ [SaloonSetupController] Location set');
  }

  void setServices(List<Map<String, dynamic>> services) {
    print('🛠️ [SaloonSetupController] setServices called');
    print('   Services count: ${services.length}');
    for (var i = 0; i < services.length; i++) {
      print('   Service $i: ${services[i]['name']} - ${services[i]['price']}');
    }
    selectedServices = services;
    update();
    print('✅ [SaloonSetupController] Services set');
  }

  void setWorkingHours(Map<String, dynamic> hours) {
    print('⏰ [SaloonSetupController] setWorkingHours called');
    print('   Working hours: $hours');
    workingHours = hours;
    update();
    print('✅ [SaloonSetupController] Working hours set');
  }

  void setProfileImage(String path, String tagline, String description) {
    print('📸 [SaloonSetupController] setProfileImage called');
    print('   Image path: $path');
    print('   Tagline: $tagline');
    print('   Description: $description');
    profileImagePath = path;
    salonTagline = tagline;
    salonDescription = description;
    update();
    print('✅ [SaloonSetupController] Profile image set');
  }

  void setHomeService(bool offers, int radius) {
    print('🏠 [SaloonSetupController] setHomeService called');
    print('   Offers home service: $offers');
    print('   Radius: $radius km');
    offersHomeService = offers;
    homeServiceRadius = radius;
    update();
    print('✅ [SaloonSetupController] Home service settings set');
  }

  @override
  void onInit() {
    super.onInit();
    print('🔄 [SaloonSetupController] Controller initialized - Loading from database');
    loadExistingSalon();
  }

  /// Load existing salon data from database
  Future<void> loadExistingSalon() async {
    print('\n🔍 [SaloonSetupController] loadExistingSalon called');
    try {
      final userId = _userService.currentUserId;
      print('   User ID: $userId');
      if (userId == null) {
        print('❌ [SaloonSetupController] No user logged in');
        return;
      }

      print('   Fetching salon from database...');
      final salon = await _salonService.getSalonByOwnerId(userId);
      if (salon != null) {
        print('✅ [SaloonSetupController] Salon found in database!');
        print('   Salon ID: ${salon.id}');
        print('   Salon Name: ${salon.name}');
        print('   Address: ${salon.address}');
        print('   Latitude: ${salon.latitude}');
        print('   Longitude: ${salon.longitude}');
        print('   Offers home service: ${salon.offersHomeService}');
        print('   Home service radius: ${salon.homeServiceRadiusKm} km');
        
        salonId = salon.id;
        salonAddress = salon.address;
        salonLatitude = salon.latitude;
        salonLongitude = salon.longitude;
        offersHomeService = salon.offersHomeService;
        homeServiceRadius = salon.homeServiceRadiusKm;
        salonTagline = salon.tagline;
        salonDescription = salon.description;
        profileImagePath = salon.salonImageUrl;
        
        // Load services
        print('   Fetching services from database...');
        final services = await _servicesManagementService.getSalonServices(salon.id);
        print('   Found ${services.length} services');
        
        // Check for duplicates and remove them
        final seenServices = <String, bool>{};
        final uniqueServices = <dynamic>[];
        final duplicateIds = <String>[];
        
        for (var s in services) {
          final serviceKey = '${s.name}_${s.price}';
          if (seenServices.containsKey(serviceKey)) {
            print('   ⚠️ Duplicate found: ${s.name} - ${s.price} (ID: ${s.id})');
            duplicateIds.add(s.id);
          } else {
            seenServices[serviceKey] = true;
            uniqueServices.add(s);
          }
        }
        
        // Delete duplicates from database
        if (duplicateIds.isNotEmpty) {
          print('   🗑️ Deleting ${duplicateIds.length} duplicate services...');
          for (var dupId in duplicateIds) {
            await _servicesManagementService.deleteService(dupId);
          }
          print('   ✅ Duplicates removed');
        }
        
        selectedServices = uniqueServices.map((s) => {
          'name': s.name,
          'price': s.price,
          'duration': s.durationMinutes,
          'categoryId': s.categoryId,
          'description': s.description,
          'imagePath': s.imageUrl, // Load image URL from database
        }).toList();
        
        for (var i = 0; i < selectedServices.length; i++) {
          print('   Service $i: ${selectedServices[i]['name']} - ${selectedServices[i]['price']}');
          print('      Image URL: ${selectedServices[i]['imagePath'] ?? "No image"}');
        }
        
        // Load working hours
        print('   Fetching working hours from database...');
        final hours = await _salonService.getWorkingHours(salon.id);
        if (hours.isNotEmpty) {
          print('   Found ${hours.length} working hour entries');
          
          // Convert database format back to app format
          final dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
          final daysMap = <String, Map<String, dynamic>>{};
          
          for (var hour in hours) {
            final dayOfWeek = hour['day_of_week'] as int;
            final dayName = dayNames[dayOfWeek];
            daysMap[dayName] = {
              'start': hour['opening_time'] ?? '',
              'end': hour['closing_time'] ?? '',
              'isBreak': false,
              'isHoliday': !(hour['is_open'] as bool? ?? true),
            };
          }
          
          workingHours = {
            'timezone': 'GMT +5 (Islamabad)',
            'days': daysMap,
          };
          print('   Working hours loaded successfully');
        } else {
          print('   No working hours found');
        }
        
        // Load packages
        print('   Fetching packages from database...');
        final packages = await _servicesManagementService.getSalonPackages(salon.id);
        print('   Found ${packages.length} packages');
        
        selectedPackages = packages.map((pkg) {
          // Extract service names from the package
          String? service1Name;
          String? service2Name;
          
          if (pkg['package_services'] != null) {
            final pkgServices = pkg['package_services'] as List;
            if (pkgServices.isNotEmpty && pkgServices[0]['services'] != null) {
              service1Name = pkgServices[0]['services']['name'];
            }
            if (pkgServices.length > 1 && pkgServices[1]['services'] != null) {
              service2Name = pkgServices[1]['services']['name'];
            }
          }
          
          print('   Package ${packages.indexOf(pkg)}: ${pkg['name']} - ${pkg['price']} PKR');
          print('      Duration: ${pkg['duration_minutes']} min');
          print('      Image: ${pkg['image_url'] ?? "No image"}');
          print('      Service 1: $service1Name');
          print('      Service 2: $service2Name');
          
          return {
            'id': pkg['id'],
            'name': pkg['name'],
            'price': pkg['price'],
            'duration': pkg['duration_minutes'],
            'imageUrl': pkg['image_url'],
            'service1': service1Name,
            'service2': service2Name,
          };
        }).toList();
        
        update();
        print('✅ [SaloonSetupController] Existing salon data loaded successfully\n');
      } else {
        print('ℹ️ [SaloonSetupController] No existing salon found for user\n');
      }
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error loading existing salon: $e');
      print('   Stack trace: $stackTrace');
    }
  }

  /// Create or update salon with basic location info
  Future<Map<String, dynamic>> saveLocation() async {
    print('\n💾 [SaloonSetupController] ========== SAVE LOCATION START ==========');
    try {
      final userId = _userService.currentUserId;
      print('   User ID: $userId');
      if (userId == null) {
        print('❌ [SaloonSetupController] No user logged in');
        return {'success': false, 'message': 'No user logged in'};
      }

      // Check if salon already exists for this user
      if (salonId == null) {
        print('   Checking if salon already exists...');
        final existingSalon = await _salonService.getSalonByOwnerId(userId);
        if (existingSalon != null) {
          salonId = existingSalon.id;
          print('   ✅ Found existing salon with ID: $salonId');
          // Update the existing salon instead of creating new
          final success = await _salonService.updateSalon(salonId!, {
            'address': salonAddress,
            'latitude': salonLatitude,
            'longitude': salonLongitude,
          });
          print('   Update result: $success');
          if (success) {
            print('✅ [SaloonSetupController] Salon location updated successfully');
            print('========== SAVE LOCATION END (SUCCESS) ==========\n');
            return {'success': true, 'salonId': salonId};
          }
          print('❌ [SaloonSetupController] Failed to update salon location');
          print('========== SAVE LOCATION END (FAILED) ==========\n');
          return {'success': false, 'message': 'Failed to update salon location'};
        }
      }

      // Build a salon name from user profile if possible
      print('   Fetching user profile...');
      final profile = await _userService.getUserProfile(userId);
      final salonName = profile?.name != null ? "${profile!.name}'s Salon" : 'My Salon';
      print('   Salon name: $salonName');
      print('   Current salonId: $salonId');
      print('   Address: $salonAddress');
      print('   Latitude: $salonLatitude');
      print('   Longitude: $salonLongitude');

      if (salonId == null) {
        print('   🆕 Creating new salon...');
        final result = await _salonService.createSalon(
          name: salonName,
          address: salonAddress ?? '',
          latitude: salonLatitude,
          longitude: salonLongitude,
          offersHomeService: offersHomeService,
          homeServiceRadiusKm: homeServiceRadius,
        );

        print('   Create salon result: ${result['success']}');
        if (result['success'] == true && result['salon'] != null) {
          salonId = result['salon'].id;
          print('✅ [SaloonSetupController] Salon created with ID: $salonId');
          print('========== SAVE LOCATION END (SUCCESS) ==========\n');
          return {'success': true, 'salonId': salonId};
        }

        print('❌ [SaloonSetupController] Failed to create salon: ${result['message']}');
        print('========== SAVE LOCATION END (FAILED) ==========\n');
        return {'success': false, 'message': result['message'] ?? 'Failed to create salon'};
      } else {
        print('   🔄 Updating existing salon with ID: $salonId');
        final success = await _salonService.updateSalon(salonId!, {
          'address': salonAddress,
          'latitude': salonLatitude,
          'longitude': salonLongitude,
        });

        print('   Update result: $success');
        if (success) {
          print('✅ [SaloonSetupController] Salon location updated successfully');
          print('========== SAVE LOCATION END (SUCCESS) ==========\n');
          return {'success': true, 'salonId': salonId};
        }
        print('❌ [SaloonSetupController] Failed to update salon location');
        print('========== SAVE LOCATION END (FAILED) ==========\n');
        return {'success': false, 'message': 'Failed to update salon location'};
      }
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error saving location: $e');
      print('   Stack trace: $stackTrace');
      print('========== SAVE LOCATION END (ERROR) ==========\n');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Save services list to DB (creates salon first if needed)
  Future<Map<String, dynamic>> saveServices() async {
    print('\n💾 [SaloonSetupController] ========== SAVE SERVICES START ==========');
    try {
      print('   Current salonId: $salonId');
      print('   Services count: ${selectedServices.length}');
      
      // Ensure salon exists
      if (salonId == null) {
        print('   ⚠️ No salonId found, need to create salon first...');
        
        // Check if we have location data
        if (salonAddress != null && salonAddress!.isNotEmpty) {
          print('   Location data available, creating salon with location...');
          final createRes = await saveLocation();
          if (createRes['success'] != true) {
            print('❌ [SaloonSetupController] Failed to create salon first');
            print('========== SAVE SERVICES END (FAILED) ==========\n');
            return createRes;
          }
          print('✅ Salon created with ID: $salonId');
        } else {
          // No location yet, create minimal salon entry
          print('   No location data, creating minimal salon entry...');
          final userId = _userService.currentUserId;
          if (userId == null) {
            print('❌ [SaloonSetupController] No user logged in');
            return {'success': false, 'message': 'No user logged in'};
          }
          
          // Check if salon already exists
          final existingSalon = await _salonService.getSalonByOwnerId(userId);
          if (existingSalon != null) {
            salonId = existingSalon.id;
            print('   ✅ Found existing salon with ID: $salonId');
          } else {
            // Create minimal salon
            final profile = await _userService.getUserProfile(userId);
            final salonName = profile?.name != null ? "${profile!.name}'s Salon" : 'My Salon';
            
            final result = await _salonService.createSalon(
              name: salonName,
              address: 'Location pending',
              latitude: null,
              longitude: null,
              offersHomeService: offersHomeService,
              homeServiceRadiusKm: homeServiceRadius,
            );
            
            if (result['success'] == true && result['salon'] != null) {
              salonId = result['salon'].id;
              print('✅ Minimal salon created with ID: $salonId');
            } else {
              print('❌ Failed to create minimal salon');
              return {'success': false, 'message': result['message'] ?? 'Failed to create salon'};
            }
          }
        }
      }

      if (selectedServices.isEmpty) {
        print('ℹ️ [SaloonSetupController] No services to save');
        print('========== SAVE SERVICES END (SUCCESS - EMPTY) ==========\n');
        return {'success': true};
      }

      // Delete all existing services first to prevent duplication
      print('   Deleting existing services to prevent duplication...');
      final existingServices = await _servicesManagementService.getSalonServices(salonId!);
      for (var existingService in existingServices) {
        await _servicesManagementService.deleteService(existingService.id);
      }
      print('   Deleted ${existingServices.length} existing services');

      print('   Saving ${selectedServices.length} services to database...');
      for (var i = 0; i < selectedServices.length; i++) {
        var service = selectedServices[i];
        print('   [$i] Saving: ${service['name']} - Price: ${service['price']}');
        
        // Upload image if present
        String? imageUrl;
        if (service['imagePath'] != null && service['imagePath'].toString().isNotEmpty) {
          final imagePath = service['imagePath'].toString();
          print('      Uploading service image...');
          
          // Check if it's already a network URL or a local file path
          if (!imagePath.startsWith('http://') && !imagePath.startsWith('https://')) {
            // It's a local file, upload it
            final file = File(imagePath);
            if (file.existsSync()) {
              // We need a service ID first to upload the image
              // For now, we'll create the service without image and update it
              print('      Image file found, will upload after creating service');
            }
          } else {
            // It's already a URL
            imageUrl = imagePath;
            print('      Using existing image URL');
          }
        }
        
        final result = await _servicesManagementService.createService(
          salonId: salonId!,
          name: service['name'] ?? '',
          price: service['price'] ?? 0,
          durationMinutes: service['duration'] ?? 30,
          categoryId: service['categoryId']?.toString(),
          description: service['description']?.toString(),
          imageUrl: imageUrl,
        );
        print('      Result: ${result['success']}');
        
        // Upload image if we have a local file and the service was created
        if (result['success'] == true && 
            service['imagePath'] != null && 
            service['imagePath'].toString().isNotEmpty) {
          final imagePath = service['imagePath'].toString();
          if (!imagePath.startsWith('http://') && !imagePath.startsWith('https://')) {
            final file = File(imagePath);
            if (file.existsSync()) {
              print('      Uploading service image now...');
              final serviceId = result['service'].id;
              final uploadedUrl = await _storageService.uploadServiceImage(
                serviceId: serviceId,
                imageFile: file,
              );
              
              if (uploadedUrl != null) {
                print('      Image uploaded: $uploadedUrl');
                // Update the service with the image URL
                await _servicesManagementService.updateService(serviceId, {
                  'image_url': uploadedUrl,
                });
                print('      Service updated with image URL');
              } else {
                print('      ⚠️ Failed to upload image');
              }
            }
          }
        }
      }

      print('✅ [SaloonSetupController] All services saved successfully');
      print('========== SAVE SERVICES END (SUCCESS) ==========\n');
      return {'success': true};
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error saving services: $e');
      print('   Stack trace: $stackTrace');
      print('========== SAVE SERVICES END (ERROR) ==========\n');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Save working hours to DB
  Future<Map<String, dynamic>> saveAvailability() async {
    print('\n💾 [SaloonSetupController] ========== SAVE AVAILABILITY START ==========');
    try {
      print('   Current salonId: $salonId');
      print('   Working hours: $workingHours');
      
      if (salonId == null) {
        print('   ⚠️ No salonId found, creating salon first...');
        final createRes = await saveLocation();
        if (createRes['success'] != true) {
          print('❌ [SaloonSetupController] Failed to create salon first');
          print('========== SAVE AVAILABILITY END (FAILED) ==========\n');
          return createRes;
        }
        print('✅ Salon created with ID: $salonId');
      }

      if (workingHours == null || workingHours!['days'] == null) {
        print('⚠️ [SaloonSetupController] No working hours to save');
        print('========== SAVE AVAILABILITY END (SUCCESS - EMPTY) ==========\n');
        return {'success': true};
      }

      print('   Saving working hours to salon_working_hours table...');
      
      // Map day names to day_of_week numbers (0=Sunday, 1=Monday, etc.)
      final dayMap = {
        'Sunday': 0,
        'Monday': 1,
        'Tuesday': 2,
        'Wednesday': 3,
        'Thursday': 4,
        'Friday': 5,
        'Saturday': 6,
      };

      final days = workingHours!['days'] as Map<String, dynamic>;
      
      for (var entry in days.entries) {
        final dayName = entry.key;
        final dayData = entry.value as Map<String, dynamic>;
        final dayOfWeek = dayMap[dayName];
        
        if (dayOfWeek == null) continue;
        
        final isOpen = !(dayData['isHoliday'] as bool? ?? false);
        final startTime = dayData['start'] as String?;
        final endTime = dayData['end'] as String?;
        
        // PostgreSQL expects null, not empty strings for time fields
        final openingTime = (startTime == null || startTime.isEmpty) ? null : startTime;
        final closingTime = (endTime == null || endTime.isEmpty) ? null : endTime;
        
        print('   Saving $dayName (day $dayOfWeek): Open=$isOpen, $openingTime-$closingTime');
        
        // Use upsert to insert or update
        await _salonService.upsertWorkingHours(
          salonId: salonId!,
          dayOfWeek: dayOfWeek,
          isOpen: isOpen,
          openingTime: openingTime,
          closingTime: closingTime,
        );
      }

      print('✅ [SaloonSetupController] Availability saved successfully');
      print('========== SAVE AVAILABILITY END (SUCCESS) ==========\n');
      return {'success': true};
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error saving availability: $e');
      print('   Stack trace: $stackTrace');
      print('========== SAVE AVAILABILITY END (ERROR) ==========\n');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Upload profile image and update salon
  Future<Map<String, dynamic>> saveProfileImage() async {
    print('\n💾 [SaloonSetupController] ========== SAVE PROFILE IMAGE START ==========');
    try {
      print('   Current salonId: $salonId');
      print('   Profile image path: $profileImagePath');
      
      if (salonId == null) {
        print('   ⚠️ No salonId found, creating salon first...');
        final createRes = await saveLocation();
        if (createRes['success'] != true) {
          print('❌ [SaloonSetupController] Failed to create salon first');
          print('========== SAVE PROFILE IMAGE END (FAILED) ==========\n');
          return createRes;
        }
        print('✅ Salon created with ID: $salonId');
      }

      if (profileImagePath == null || profileImagePath!.isEmpty) {
      print('❌ [SaloonSetupController] No profile image provided');
      print('========== SAVE PROFILE IMAGE END (FAILED) ==========\n');
      return {'success': false, 'message': 'No profile image provided'};
    }

    // Check if the path is a network URL or a local file path
    final isNetworkUrl = profileImagePath!.startsWith('http://') || 
                        profileImagePath!.startsWith('https://');
    
    String? imageUrl;
    
    if (!isNetworkUrl) {
      // It's a local file, upload it
      print('   Uploading image to storage...');
      final file = File(profileImagePath!);
      print('   File exists: ${file.existsSync()}');
      print('   File size: ${file.existsSync() ? file.lengthSync() : 0} bytes');
      
      imageUrl = await _storageService.uploadSalonProfileImage(
        salonId: salonId!,
        imageFile: file,
      );
      
      print('   Upload result: ${imageUrl != null ? "Success" : "Failed"}');
      if (imageUrl != null) {
        print('   Image URL: $imageUrl');
      }
      
      if (imageUrl == null) {
        print('❌ [SaloonSetupController] Failed to upload image');
        print('========== SAVE PROFILE IMAGE END (FAILED) ==========\n');
        return {'success': false, 'message': 'Failed to upload image'};
      }
    } else {
      // It's already a network URL, use it as-is
      print('   Image is already uploaded (network URL), skipping upload');
      imageUrl = profileImagePath;
    }
    
    // Only update salon image if we uploaded a new one
    if (!isNetworkUrl) {
      print('   Updating salon with image URL...');
      final updated = await _salonService.updateSalonImages(
        salonId: salonId!,
        salonImageUrl: imageUrl,
      );

      if (!updated) {
        print('❌ [SaloonSetupController] Failed to update salon with image');
        print('========== SAVE PROFILE IMAGE END (FAILED) ==========\n');
        return {'success': false, 'message': 'Failed to update salon with image'};
      }
    }
    
    // Also update tagline and description if provided
    if (salonTagline != null || salonDescription != null) {
      print('   Updating salon tagline and description...');
      final updates = <String, dynamic>{};
      if (salonTagline != null) updates['tagline'] = salonTagline;
      if (salonDescription != null) updates['description'] = salonDescription;
      
      final salonUpdated = await _salonService.updateSalon(salonId!, updates);
      
      if (!salonUpdated) {
        print('⚠️ [SaloonSetupController] Failed to update tagline/description');
        // Don't fail the whole operation, image is already saved
      } else {
        print('✅ Tagline and description updated successfully');
      }
    }

    print('✅ [SaloonSetupController] Profile image saved successfully');
    print('========== SAVE PROFILE IMAGE END (SUCCESS) ==========\n');
    return {'success': true, 'imageUrl': imageUrl};
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error saving profile image: $e');
      print('   Stack trace: $stackTrace');
      print('========== SAVE PROFILE IMAGE END (ERROR) ==========\n');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Save home service settings to DB
  Future<Map<String, dynamic>> saveHomeServiceSettings() async {
    print('\n💾 [SaloonSetupController] ========== SAVE HOME SERVICE SETTINGS START ==========');
    try {
      print('   Current salonId: $salonId');
      print('   Offers home service: $offersHomeService');
      print('   Home service radius: $homeServiceRadius km');
      
      if (salonId == null) {
        print('   ⚠️ No salonId found, creating salon first...');
        final createRes = await saveLocation();
        if (createRes['success'] != true) {
          print('❌ [SaloonSetupController] Failed to create salon first');
          print('========== SAVE HOME SERVICE SETTINGS END (FAILED) ==========\n');
          return createRes;
        }
        print('✅ Salon created with ID: $salonId');
      }

      print('   Updating salon with home service settings...');
      final success = await _salonService.updateSalon(salonId!, {
        'offers_home_service': offersHomeService,
        'home_service_radius_km': homeServiceRadius,
      });

      print('   Update result: $success');
      if (success) {
        print('✅ [SaloonSetupController] Home service settings saved successfully');
        print('========== SAVE HOME SERVICE SETTINGS END (SUCCESS) ==========\n');
      } else {
        print('❌ [SaloonSetupController] Failed to save home service settings');
        print('========== SAVE HOME SERVICE SETTINGS END (FAILED) ==========\n');
      }
      return {'success': success};
    } catch (e, stackTrace) {
      print('❌ [SaloonSetupController] Error saving home service settings: $e');
      print('   Stack trace: $stackTrace');
      print('========== SAVE HOME SERVICE SETTINGS END (ERROR) ==========\n');
      return {'success': false, 'message': e.toString()};
    }
  }
}
