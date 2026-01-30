import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';
import 'package:myapp/services/salon/salon_services_management_service.dart';
import 'package:myapp/services/permission_service.dart';


class AddServicesScreen extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onServicesAdded;
  final List<Map<String, dynamic>>? initialServices;

  const AddServicesScreen({
    super.key,
    required this.onServicesAdded,
    this.initialServices,
  });

  @override
  State<AddServicesScreen> createState() => _AddServicesScreenState();
}

class _AddServicesScreenState extends State<AddServicesScreen> 
    with SingleTickerProviderStateMixin {
  final List<ServiceItem> _services = [];
  final List<PackageItem> _packages = [];
  final ImagePicker _picker = ImagePicker();
  bool _isSaving = false;
  late TabController _tabController;
  bool _isEditMode = false;
  int? _editingServiceIndex; // Track which service is being edited
  
  @override
  void initState() {
    super.initState();
    
    // Initialize TabController
    _tabController = TabController(length: 2, vsync: this);
    
    print('\n📝 [AddServicesScreen] ========== SCREEN INIT START ==========');
    
    // Initialize controller
    SaloonSetupController? controller;
    try {
      controller = Get.find<SaloonSetupController>();
      print('   Controller found: ${controller.salonId}');
    } catch (e) {
      print('⚠️ [AddServicesScreen] Controller not found during init');
    }
    
    // Load initial services if provided
    if (widget.initialServices != null && widget.initialServices!.isNotEmpty) {
      print('   Loading ${widget.initialServices!.length} initial services...');
      for (var i = 0; i < widget.initialServices!.length; i++) {
        var serviceData = widget.initialServices![i];
        print('   Service $i: ${serviceData['name']} - ${serviceData['price']}');
        print('      Image path: ${serviceData['imagePath'] ?? "No image"}');
        
        final service = ServiceItem();
        service.nameController.text = serviceData['name'] ?? '';
        service.priceController.text = serviceData['price']?.toString() ?? '';
        service.durationController.text = serviceData['duration']?.toString() ?? '30';
        service.imagePath = serviceData['imagePath'];
        _services.add(service);
      }
      print('✅ [AddServicesScreen] ${_services.length} services loaded');
    } else {
      print('ℹ️ [AddServicesScreen] No initial services to load');
    }
    
    // Load packages from controller if available
    if (controller != null && controller.selectedPackages.isNotEmpty) {
      print('   Loading ${controller.selectedPackages.length} packages from controller...');
      for (var i = 0; i < controller.selectedPackages.length; i++) {
        var packageData = controller.selectedPackages[i];
        print('   Package $i: ${packageData['name']} - ${packageData['price']}');
        print('      Duration: ${packageData['duration']} mins');
        print('      Service 1: ${packageData['service1']}');
        print('      Service 2: ${packageData['service2']}');
        print('      Image: ${packageData['imageUrl'] ?? "No image"}');
        
        final package = PackageItem();
        package.priceController.text = packageData['price']?.toString() ?? '';
        package.totalDuration = packageData['duration'] ?? 0;
        package.packageImage = packageData['imageUrl'];
        
        // Set service names (selectedServiceXId actually stores the service name)
        final service1Name = packageData['service1'];
        final service2Name = packageData['service2'];
        
        if (service1Name != null) {
          // Verify this service exists in the services list
          final hasService1 = _services.any((s) => s.nameController.text == service1Name);
          if (hasService1) {
            package.selectedService1Id = service1Name;
            print('      ✓ Service 1 matched: $service1Name');
          } else {
            print('      ⚠️ Service 1 not found in services list: $service1Name');
          }
        }
        
        if (service2Name != null) {
          // Verify this service exists in the services list
          final hasService2 = _services.any((s) => s.nameController.text == service2Name);
          if (hasService2) {
            package.selectedService2Id = service2Name;
            print('      ✓ Service 2 matched: $service2Name');
          } else {
            print('      ⚠️ Service 2 not found in services list: $service2Name');
          }
        }
        
        _packages.add(package);
      }
      print('✅ [AddServicesScreen] ${_packages.length} packages loaded');
    } else {
      print('ℹ️ [AddServicesScreen] No packages to load from controller');
    }
    
    print('========== SCREEN INIT END ==========\n'); 
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Validate service name - must contain letters, not just numbers
  bool _isValidServiceName(String name) {
    // Check if name contains at least one letter and is at least 3 characters
    if (name.length < 3) {
      return false;
    }
    // Must contain letters, not just numbers or special characters
    return RegExp(r'[a-zA-Z]{2,}').hasMatch(name);
  }

  // Comprehensive validation for services and packages
  String? _validateServicesAndPackages() {
    // Validate services
    for (var i = 0; i < _services.length; i++) {
      final service = _services[i];
      final serviceName = service.nameController.text.trim();
      
      // Check if name is empty
      if (serviceName.isEmpty) {
        return 'Service name cannot be empty (Service ${i + 1})';
      }
      
      // Check minimum length
      if (serviceName.length < 3) {
        return 'Service name must be at least 3 characters.\nInvalid name: "$serviceName" (Service ${i + 1})';
      }
      
      // Check if name is valid (contains meaningful letters)
      if (!_isValidServiceName(serviceName)) {
        return 'Please enter a proper service name with at least 2 letters.\nInvalid name: "$serviceName" (Service ${i + 1})';
      }
      
      // Check price
      final price = int.tryParse(service.priceController.text) ?? 0;
      if (price < 50) {
        return 'Service price must be at least 50 for "$serviceName".\nCurrent price: $price';
      }
      
      // Check duration - minimum 15 minutes
      final duration = int.tryParse(service.durationController.text) ?? 0;
      if (duration < 15) {
        return 'Service duration must be at least 15 minutes for "$serviceName".\nCurrent duration: $duration minutes';
      }
    }

    // Validate packages
    for (var i = 0; i < _packages.length; i++) {
      final package = _packages[i];
      
      // Check if both services are selected
      if (package.selectedService1Id == null || package.selectedService2Id == null) {
        return 'Please select both services for Package ${i + 1}';
      }
      
      // Check price
      final price = int.tryParse(package.priceController.text) ?? 0;
      if (price < 50) {
        return 'Package price must be at least 50 (Package ${i + 1}).\nCurrent price: $price';
      }
    }
    
    return null; // No errors
  }

  // Show themed validation dialog
  void _showValidationDialog(BuildContext context, String message) {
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
                    Icons.content_cut_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                const Text(
                  'Validation Error',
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
                
                // OK Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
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
        );
      },
    );
  }
  
  Future<void> _pickImageForService(ServiceItem service) async {
    try {
      print('Checking gallery permissions...');
      final bool granted = await PermissionService.requestGalleryPermission();
      
      if (!granted) {
        final bool permanentlyDenied = await PermissionService.isPermanentlyDenied();
        if (permanentlyDenied) {
          _showPermissionDialog();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Gallery permission is required to select images'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
        return;
      }

      print('Picking image for service...');
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      print('Image picked: ${image?.path}');

      if (image != null) {
        setState(() {
          service.imagePath = image.path;
        });
        print('Service image set successfully');
      } else {
        print('No image selected');
      }
    } catch (e) {
      print('Error picking service image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  

  
  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Please grant gallery permission from app settings to select images.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
  
  void _showImageSourceOptions(ServiceItem service) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Choose Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF8B3A62)),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageForService(service);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF8B3A62)),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera(service);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  
  Future<void> _pickImageFromCamera(ServiceItem service) async {
    try {
      print('Picking image from camera for service...');
      
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      print('Camera image picked: ${image?.path}');

      if (image != null) {
        setState(() {
          service.imagePath = image.path;
        });
        print('Service image captured successfully');
      } else {
        print('No image captured');
      }
    } catch (e) {
      print('Error capturing service image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasExistingServices = widget.initialServices != null && widget.initialServices!.isNotEmpty;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Services',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          // Save button
          TextButton(
                  onPressed: (_services.isNotEmpty || _packages.isNotEmpty) && !_isSaving
                ? () async {
                    // Comprehensive validation
                    String? validationError = _validateServicesAndPackages();
                    
                    if (validationError != null) {
                      _showValidationDialog(context, validationError);
                      return;
                    }

                    setState(() {
                      _isSaving = true;
                    });
                    
                    try {
                      // Get controller
                      SaloonSetupController controller;
                      try {
                        controller = Get.find<SaloonSetupController>();
                      } catch (e) {
                        controller = Get.put(SaloonSetupController());
                      }
                      
                      // Convert services to map format
                      final servicesData = _services.map((service) => {
                        'name': service.nameController.text.trim(),
                        'price': int.tryParse(service.priceController.text) ?? 0,
                        'imagePath': service.imagePath,
                        'duration': int.tryParse(service.durationController.text) ?? 30,
                      }).toList();
                      
                      // Save services to controller and database
                      controller.setServices(servicesData);
                      final res = await controller.saveServices();
                      
                      if (res['success'] != true) {
                        if (mounted) {
                          setState(() {
                            _isSaving = false;
                          });
                          _showValidationDialog(context, res['message'] ?? 'Failed to save services');
                        }
                        return;
                      }
                      
                      // Save packages if any
                      if (_packages.isNotEmpty && controller.salonId != null) {
                        print('Saving ${_packages.length} packages...');
                        
                        // Create service management instance
                        final servicesService = SalonServicesManagementService();
                        
                        // Get saved services to match IDs
                        final savedServices = await servicesService.getSalonServices(controller.salonId!);
                        
                        for (var package in _packages) {
                          if (package.selectedService1Id != null && 
                              package.selectedService2Id != null &&
                              package.priceController.text.isNotEmpty) {
                            
                            // Find service IDs by name
                            final service1 = savedServices.firstWhere(
                              (s) => s.name == package.selectedService1Id,
                              orElse: () => throw Exception('Service 1 not found'),
                            );
                            final service2 = savedServices.firstWhere(
                              (s) => s.name == package.selectedService2Id,
                              orElse: () => throw Exception('Service 2 not found'),
                            );
                            
                            final packageResult = await servicesService.createPackage(
                              salonId: controller.salonId!,
                              name: '${package.selectedService1Id} + ${package.selectedService2Id}',
                              price: int.tryParse(package.priceController.text) ?? 0,
                              serviceIds: [service1.id, service2.id],
                              totalDuration: package.totalDuration,
                              imageUrl: package.packageImage,
                              description: 'Package including ${package.selectedService1Id} and ${package.selectedService2Id}',
                            );
                            
                            if (packageResult['success'] != true) {
                              final errorMsg = packageResult['message'] ?? 'Unknown error';
                              print('Failed to save package: $errorMsg');
                              
                              // Check if it's a database schema error
                              if (errorMsg.contains('duration_minutes') || errorMsg.contains('PGRST204')) {
                                if (mounted) {
                                  Get.snackbar(
                                    'Database Migration Required',
                                    'Please run: ALTER TABLE service_packages ADD COLUMN duration_minutes INTEGER; ADD COLUMN image_url TEXT;',
                                    duration: const Duration(seconds: 8),
                                    backgroundColor: Colors.orange,
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.TOP,
                                  );
                                }
                              } else if (errorMsg.contains('row-level security') || errorMsg.contains('42501')) {
                                if (mounted) {
                                  Get.snackbar(
                                    'Database Policy Required',
                                    'RLS policies missing for service_packages. Check database_migrations/add_service_packages_rls_policies.sql',
                                    duration: const Duration(seconds: 8),
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.TOP,
                                  );
                                }
                              }
                            } else {
                              print('Package saved successfully: ${packageResult['package_id']}');
                            }
                          }
                        }
                      }
                      
                      // Success - navigate back
                      if (mounted) {
                        widget.onServicesAdded(servicesData);
                        Navigator.pop(context, true);
                      }
                    } catch (e) {
                      print('Error saving services/packages: $e');
                      if (mounted) {
                        setState(() {
                          _isSaving = false;
                        });
                        _showValidationDialog(context, 'An error occurred: $e');
                      }
                    }
                  }
                : null,
            child: _isSaving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
                    ),
                  )
                : Text(
                    'Save',
                    style: TextStyle(
                      color: _services.isNotEmpty || _packages.isNotEmpty
                          ? const Color(0xFF8B3A62)
                          : Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_tabController.index == 0) {
            // Services tab - show add service dialog
            _showAddServiceDialog();
          } else {
            // Packages tab - show add package dialog
            _showAddPackageDialog();
          }
        },
        backgroundColor: const Color(0xFF8B3A62),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Custom Pill-Style Tabs
          Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                _buildPillTab('Services', 0),
                _buildPillTab('Packages', 1),
              ],
            ),
          ),
          
          // Tab Content
          Expanded(
            child: _tabController.index == 0 ? _buildServicesTab() : _buildPackagesTab(),
          ),
        ],
      ),
    );
  }

  // Build pill-style tab
  Widget _buildPillTab(String title, int index) {
    final isSelected = _tabController.index == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tabController.animateTo(index);
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF8B3A62) : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // Build Services Tab Content
  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'What Services you provide?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Let Clients Know your services',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Create your own service section
          const Text(
            'Create your own service',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Service Form
          _buildServiceForm(),
        ],
      ),
    );
  }

  // Build Packages Tab Content
  Widget _buildPackagesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Create Service Packages',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Combine services for special offers',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Create a Package section
          const Text(
            'Create a Package',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Package Form
          _buildPackageForm(),
        ],
      ),
    );
  }

  Widget _buildServiceForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service items list
        ..._services.asMap().entries.map((entry) {
          final index = entry.key;
          final service = entry.value;
          final isEditing = _editingServiceIndex == index;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _ServiceFormWidget(
              service: service,
              isEditing: isEditing,
              onEdit: () {
                setState(() {
                  _editingServiceIndex = isEditing ? null : index;
                });
              },
              onDelete: () {
                setState(() {
                  _services.removeAt(index);
                  if (_editingServiceIndex == index) {
                    _editingServiceIndex = null;
                  }
                });
              },
              onPickImage: () => _showImageSourceOptions(service),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPackageForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Package items list
        ..._packages.asMap().entries.map((entry) {
          final index = entry.key;
          final package = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _PackageFormWidget(
              package: package,
              availableServices: _services,
              onDelete: () {
                setState(() {
                  _packages.removeAt(index);
                });
              },
              onServicesSelected: (updatedPackage) {
                setState(() {
                  _packages[index] = updatedPackage;
                });
              },
            ),
          );
        }),
      ],
    );
  }

  // Show add service dialog with full form
  void _showAddServiceDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final durationController = TextEditingController();
    String? selectedImagePath;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 600),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.content_cut_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Add New Service',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D2D2D),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Service Name
                      const Text(
                        'Service Name',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFFAFAFA),
                          hintText: 'e.g., Haircut, Manicure',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Price and Duration
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Price (PKR)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: const Color(0xFFFAFAFA),
                                    hintText: 'Min 50',
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    prefixIcon: const Icon(Icons.attach_money_rounded, color: Color(0xFFF06292), size: 20),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Duration (min)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: durationController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: const Color(0xFFFAFAFA),
                                    hintText: 'Min 15',
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    prefixIcon: const Icon(Icons.access_time_rounded, color: Color(0xFFF06292), size: 20),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Upload Image
                      const Text(
                        'Service Image',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      if (selectedImagePath != null)
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: selectedImagePath!.startsWith('http')
                                  ? Image.network(selectedImagePath!, height: 150, width: double.infinity, fit: BoxFit.cover)
                                  : Image.file(File(selectedImagePath!), height: 150, width: double.infinity, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () async {
                                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                                  if (image != null) {
                                    setDialogState(() {
                                      selectedImagePath = image.path;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
                                  ),
                                  child: const Icon(Icons.edit, color: Color(0xFFF06292), size: 18),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        InkWell(
                          onTap: () async {
                            final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              setDialogState(() {
                                selectedImagePath = image.path;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFF8BBD0), width: 2),
                              borderRadius: BorderRadius.circular(12),
                              color: const Color(0xFFFFF4F9),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFFF8BBD0), Color(0xFFF06292)]),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Upload Image',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF06292)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Add Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Validate
                            if (nameController.text.trim().isEmpty) {
                              _showValidationDialog(context, 'Please enter a service name');
                              return;
                            }
                            if (nameController.text.trim().length < 3) {
                              _showValidationDialog(context, 'Service name must be at least 3 characters');
                              return;
                            }
                            if (!_isValidServiceName(nameController.text.trim())) {
                              _showValidationDialog(context, 'Please enter a proper service name with at least 2 letters');
                              return;
                            }
                            final price = int.tryParse(priceController.text) ?? 0;
                            if (price < 50) {
                              _showValidationDialog(context, 'Service price must be at least 50 PKR');
                              return;
                            }
                            final duration = int.tryParse(durationController.text) ?? 0;
                            if (duration < 15) {
                              _showValidationDialog(context, 'Service duration must be at least 15 minutes');
                              return;
                            }
                            
                            // Add service
                            Navigator.of(context).pop();
                            setState(() {
                              final newService = ServiceItem();
                              newService.nameController.text = nameController.text.trim();
                              newService.priceController.text = priceController.text;
                              newService.durationController.text = durationController.text;
                              newService.imagePath = selectedImagePath;
                              _services.add(newService);
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B3A62),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Add Service', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Show add package dialog with full form
  void _showAddPackageDialog() {
    final priceController = TextEditingController();
    String? selectedService1Id;
    String? selectedService2Id;
    String? selectedImagePath;
    int totalDuration = 0;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // Calculate total duration when services are selected
            void calculateDuration() {
              totalDuration = 0;
              if (selectedService1Id != null) {
                final service1 = _services.firstWhere((s) => s.nameController.text == selectedService1Id);
                totalDuration += int.tryParse(service1.durationController.text) ?? 0;
              }
              if (selectedService2Id != null) {
                final service2 = _services.firstWhere((s) => s.nameController.text == selectedService2Id);
                totalDuration += int.tryParse(service2.durationController.text) ?? 0;
              }
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 600),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.card_giftcard_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Add New Package',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D2D2D),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Service 1 Selection
                      const Text(
                        'Select First Service',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedService1Id,
                            hint: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('Choose service', style: TextStyle(color: Colors.grey.shade400)),
                            ),
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(12),
                            items: _services
                                .where((service) => service.nameController.text != selectedService2Id)
                                .map((service) {
                              return DropdownMenuItem<String>(
                                value: service.nameController.text,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(service.nameController.text),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedService1Id = value;
                                calculateDuration();
                              });
                            },
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Service 2 Selection
                      const Text(
                        'Select Second Service',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedService2Id,
                            hint: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('Choose service', style: TextStyle(color: Colors.grey.shade400)),
                            ),
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(12),
                            items: _services
                                .where((service) => service.nameController.text != selectedService1Id)
                                .map((service) {
                              return DropdownMenuItem<String>(
                                value: service.nameController.text,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(service.nameController.text),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedService2Id = value;
                                calculateDuration();
                              });
                            },
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Total Duration Display
                      if (totalDuration > 0)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFF8BBD0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_rounded, color: Color(0xFFF06292), size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Total Duration: $totalDuration minutes',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 16),
                      
                      // Package Price
                      const Text(
                        'Package Price (PKR)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFFAFAFA),
                          hintText: 'Min 50',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          prefixIcon: const Icon(Icons.attach_money_rounded, color: Color(0xFFF06292), size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Upload Image
                      const Text(
                        'Package Image (Optional)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      if (selectedImagePath != null)
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: selectedImagePath!.startsWith('http')
                                  ? Image.network(selectedImagePath!, height: 150, width: double.infinity, fit: BoxFit.cover)
                                  : Image.file(File(selectedImagePath!), height: 150, width: double.infinity, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () async {
                                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                                  if (image != null) {
                                    setDialogState(() {
                                      selectedImagePath = image.path;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
                                  ),
                                  child: const Icon(Icons.edit, color: Color(0xFFF06292), size: 18),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        InkWell(
                          onTap: () async {
                            final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              setDialogState(() {
                                selectedImagePath = image.path;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFF8BBD0), width: 2),
                              borderRadius: BorderRadius.circular(12),
                              color: const Color(0xFFFFF4F9),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFFF8BBD0), Color(0xFFF06292)]),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Upload Image',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF06292)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Add Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Validate
                            if (_services.isEmpty) {
                              _showValidationDialog(context, 'Please add at least one service first before creating a package');
                              return;
                            }
                            if (selectedService1Id == null || selectedService2Id == null) {
                              _showValidationDialog(context, 'Please select both services for the package');
                              return;
                            }
                            if (selectedService1Id == selectedService2Id) {
                              _showValidationDialog(context, 'Please select two different services');
                              return;
                            }
                            final price = int.tryParse(priceController.text) ?? 0;
                            if (price < 50) {
                              _showValidationDialog(context, 'Package price must be at least 50 PKR');
                              return;
                            }
                            
                            // Add package
                            Navigator.of(context).pop();
                            setState(() {
                              final newPackage = PackageItem();
                              newPackage.selectedService1Id = selectedService1Id;
                              newPackage.selectedService2Id = selectedService2Id;
                              newPackage.priceController.text = priceController.text;
                              newPackage.totalDuration = totalDuration;
                              newPackage.packageImage = selectedImagePath;
                              _packages.add(newPackage);
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B3A62),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Add Package', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ServiceItem {
  TextEditingController nameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController durationController = TextEditingController();
  String? imagePath;
}

class PackageItem {
  String? selectedService1Id;
  String? selectedService2Id;
  TextEditingController priceController = TextEditingController();
  int totalDuration = 0;
  String? packageImage;
}

class _ServiceFormWidget extends StatelessWidget {
  final ServiceItem service;
  final bool isEditing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPickImage;

  const _ServiceFormWidget({
    required this.service,
    required this.isEditing,
    required this.onEdit,
    required this.onDelete,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    // If not editing and has data, show compact card
    if (!isEditing && service.nameController.text.isNotEmpty) {
      return _buildCompactCard(context);
    }
    
    // Otherwise show full edit form
    return _buildFullForm(context);
  }

  // Compact Card View
  Widget _buildCompactCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Image with Edit Button
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: service.imagePath != null && service.imagePath!.isNotEmpty
                    ? (service.imagePath!.startsWith('http')
                        ? Image.network(
                            service.imagePath!,
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(service.imagePath!),
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          ))
                    : Container(
                        width: double.infinity,
                        height: 180,
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey.shade400,
                        ),
                      ),
              ),
              // Edit button overlay
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Color(0xFFF06292),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Service Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service Name
                Text(
                  service.nameController.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 8),
                // Price and Duration
                Row(
                  children: [
                    Icon(
                      Icons.attach_money,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    Text(
                      service.priceController.text,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${service.durationController.text} min',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Full Edit Form
  Widget _buildFullForm(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFF8BBD0).withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with delete button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.content_cut_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Service Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Delete Service',
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Service Name
          const Text(
            'Service Name',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF666666),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: service.nameController,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFAFAFA),
              hintText: 'e.g., Haircut, Manicure',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Price and Duration in a row
          Row(
            children: [
              // Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Price (PKR)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF666666),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: service.priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        hintText: 'Min 50',
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: const Icon(Icons.attach_money_rounded, color: Color(0xFFF06292), size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Duration (min)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF666666),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: service.durationController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        hintText: 'Min 15',
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: const Icon(Icons.access_time_rounded, color: Color(0xFFF06292), size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFF06292), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Upload Image
          if (service.imagePath != null && service.imagePath!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Service Image',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF666666),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: service.imagePath!.startsWith('http')
                          ? Image.network(
                              service.imagePath!,
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(service.imagePath!),
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onPickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            )
          else
            InkWell(
              onTap: onPickImage,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFF8BBD0),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFFFF4F9),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Upload Service Image',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF06292),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PackageFormWidget extends StatefulWidget {
  final PackageItem package;
  final VoidCallback onDelete;
  final List<ServiceItem> availableServices;
  final Function(PackageItem) onServicesSelected;

  const _PackageFormWidget({
    required this.package,
    required this.onDelete,
    required this.availableServices,
    required this.onServicesSelected,
  });

  @override
  State<_PackageFormWidget> createState() => _PackageFormWidgetState();
}

class _PackageFormWidgetState extends State<_PackageFormWidget> {
  void _updatePackageDuration() {
    int totalDuration = 0;
    String? firstServiceImage;
    
    if (widget.package.selectedService1Id != null) {
      final service1 = widget.availableServices.firstWhere(
        (s) => s.nameController.text == widget.package.selectedService1Id,
        orElse: () => ServiceItem(),
      );
      totalDuration += int.tryParse(service1.durationController.text) ?? 0;
      firstServiceImage = service1.imagePath;
    }
    
    if (widget.package.selectedService2Id != null) {
      final service2 = widget.availableServices.firstWhere(
        (s) => s.nameController.text == widget.package.selectedService2Id,
        orElse: () => ServiceItem(),
      );
      totalDuration += int.tryParse(service2.durationController.text) ?? 0;
      // Only use service2 image if service1 has no image
      if (firstServiceImage == null || firstServiceImage.isEmpty) {
        firstServiceImage = service2.imagePath;
      }
    }
    
    setState(() {
      widget.package.totalDuration = totalDuration;
      widget.package.packageImage = firstServiceImage;
    });
    widget.onServicesSelected(widget.package);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Select Service 1
        const Text(
          'Select Service 1',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(25),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: widget.package.selectedService1Id,
              hint: const Text('Choose a service'),
              items: widget.availableServices.map((service) {
                return DropdownMenuItem<String>(
                  value: service.nameController.text,
                  child: Text('${service.nameController.text} (${service.durationController.text} min)'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  widget.package.selectedService1Id = value;
                });
                _updatePackageDuration();
              },
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Select Service 2
        const Text(
          'Select Service 2',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(25),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: widget.package.selectedService2Id,
              hint: const Text('Choose a service'),
              items: widget.availableServices.map((service) {
                return DropdownMenuItem<String>(
                  value: service.nameController.text,
                  child: Text('${service.nameController.text} (${service.durationController.text} min)'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  widget.package.selectedService2Id = value;
                });
                _updatePackageDuration();
              },
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Show combined duration
        if (widget.package.totalDuration > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B3A62).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, size: 20, color: Color(0xFF8B3A62)),
                  const SizedBox(width: 8),
                  Text(
                    'Total Duration: ${widget.package.totalDuration} minutes',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8B3A62),
                    ),
                  ),
                ],
              ),
            ),
          ),
        
        // Show package image preview
        if (widget.package.packageImage != null && widget.package.packageImage!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Package Image (from first service)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: widget.package.packageImage!.startsWith('http')
                      ? Image.network(
                          widget.package.packageImage!,
                          width: double.infinity,
                          height: 120,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(widget.package.packageImage!),
                          width: double.infinity,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                ),
              ],
            ),
          ),
        
        // Price
        const Text(
          'Package Price',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.package.priceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
