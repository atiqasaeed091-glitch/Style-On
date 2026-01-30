import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';
import 'package:myapp/services/permission_service.dart';


class AddProfileImageScreen extends StatefulWidget {
  final Function(String imagePath, String tagline, String description) onImageAdded;
  final String? initialImagePath;
  final String? initialTagline;
  final String? initialDescription;

  const AddProfileImageScreen({
    super.key,
    required this.onImageAdded,
    this.initialImagePath,
    this.initialTagline,
    this.initialDescription,
  });

  @override
  State<AddProfileImageScreen> createState() => _AddProfileImageScreenState();
}

class _AddProfileImageScreenState extends State<AddProfileImageScreen> {
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isSaving = false;
  
  @override
  void initState() {
    super.initState();
    print('\n📸 [AddProfileImageScreen] ========== SCREEN INIT START ==========');
    // Load initial data if provided
    if (widget.initialImagePath != null) {
      print('   Initial image path: ${widget.initialImagePath}');
      
      // Only create a File if it's a local path, not a network URL
      // Network URLs will be handled by _buildImage() via widget.initialImagePath
      if (!widget.initialImagePath!.startsWith('http://') && 
          !widget.initialImagePath!.startsWith('https://')) {
        _selectedImage = File(widget.initialImagePath!);
        print('   Loaded as local file');
      } else {
        print('   Detected as network URL, will load via Image.network');
      }
    } else {
      print('   No initial image path');
    }
    if (widget.initialTagline != null) {
      print('   Initial tagline: ${widget.initialTagline}');
      _taglineController.text = widget.initialTagline!;
    } else {
      print('   No initial tagline');
    }
    if (widget.initialDescription != null) {
      print('   Initial description: ${widget.initialDescription}');
      _descriptionController.text = widget.initialDescription!;
    } else {
      print('   No initial description');
    }
    print('========== SCREEN INIT END ==========\n');
  }

  Future<void> _pickImage() async {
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

      print('Picking image from gallery...');
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      print('Image picked: ${image?.path}');

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        print('Image set successfully');
      } else {
        print('No image selected');
      }
    } catch (e) {
      print('Error picking image: $e');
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

  

  void _showImageSourceOptions() {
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
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF8B3A62)),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    try {
      print('Picking image from camera...');
      
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      print('Image picked: ${image?.path}');

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        print('Image set successfully');
      } else {
        print('No image captured');
      }
    } catch (e) {
      print('Error picking image from camera: $e');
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

  bool get _canSave {
    // Check if we have an image (either newly selected or existing from database)
    final hasImage = _selectedImage != null || 
                     (widget.initialImagePath != null && widget.initialImagePath!.isNotEmpty);
    
    // Check if tagline and description are filled
    final hasTagline = _taglineController.text.isNotEmpty;
    final hasDescription = _descriptionController.text.isNotEmpty;
    
    return hasImage && hasTagline && hasDescription;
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Setup your Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () async {
                    // Validation
                    if (_selectedImage == null && 
                        (widget.initialImagePath == null || widget.initialImagePath!.isEmpty)) {
                      Get.snackbar('Validation Error', 'Please select a profile image',
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    if (_taglineController.text.trim().isEmpty) {
                      Get.snackbar('Validation Error', 'Saloon Name cannot be empty',
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    if (_descriptionController.text.trim().isEmpty) {
                      Get.snackbar('Validation Error', 'Description cannot be empty',
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }

                    setState(() {
                      _isSaving = true;
                    });
                    
                    try {
                      // Determine which image path to use
                      final imagePath = _selectedImage != null 
                          ? _selectedImage!.path 
                          : widget.initialImagePath!;
                      
                      SaloonSetupController controller;
                      try {
                        controller = Get.find<SaloonSetupController>();
                      } catch (e) {
                        controller = Get.put(SaloonSetupController());
                      }
                      controller.setProfileImage(
                        imagePath,
                        _taglineController.text.trim(),
                        _descriptionController.text.trim(),
                      );
                      
                      final res = await controller.saveProfileImage();
                      
                      if (res['success'] != true) {
                        if (mounted) {
                          setState(() {
                            _isSaving = false;
                          });
                          Get.snackbar('Error', res['message'] ?? 'Failed to save profile',
                              backgroundColor: Colors.red, colorText: Colors.white);
                        }
                        return;
                      }
                      
                      // Success!
                      widget.onImageAdded(
                        imagePath,
                        _taglineController.text.trim(),
                        _descriptionController.text.trim(),
                      );
                      if (mounted) {
                        Navigator.pop(context, true);
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(() {
                          _isSaving = false;
                        });
                        Get.snackbar('Error', 'An error occurred: $e',
                            backgroundColor: Colors.red, colorText: Colors.white);
                      }
                    }
                  },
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
                      color: _canSave ? const Color(0xFF8B3A62) : Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    const Text(
                      'Introduction',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Let Clients Know your services',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    
                    const SizedBox(height: 60),
                    
                    // Add a Profile Picture Section
                    const Text(
                      'Add a Profile Picture',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Profile Image Upload
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: _showImageSourceOptions,
                              child: Container(
                                width: 160,
                                height: 160,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 2,
                                  ),
                                ),
                                child: _selectedImage != null || (widget.initialImagePath != null && widget.initialImagePath!.isNotEmpty)
                                    ? ClipOval(
                                        child: _buildImage(),
                                      )
                                    : Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_photo_alternate_outlined,
                                            size: 48,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Add Photo',
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            if (_selectedImage != null || (widget.initialImagePath != null && widget.initialImagePath!.isNotEmpty))
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _showImageSourceOptions,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8B3A62),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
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
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Tagline Section
                    const Text(
                      'Saloon Name',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _taglineController,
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
                        hintText: 'Enter your Saloon Name',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                        ),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Description Section
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 5,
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
                        hintText: 'Enter your description',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                        ),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImage() {
    // If we have a selected image (newly picked), use it
    if (_selectedImage != null) {
      print('🖼️ [AddProfileImageScreen] Displaying selected file image');
      return Image.file(
        _selectedImage!,
        width: 160,
        height: 160,
        fit: BoxFit.cover,
      );
    }
    
    // Otherwise, check if initial image path is a URL or file path
    if (widget.initialImagePath != null && widget.initialImagePath!.isNotEmpty) {
      final imagePath = widget.initialImagePath!;
      
      // Check if it's a network URL
      if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
        print('🌐 [AddProfileImageScreen] Displaying network image from URL');
        return Image.network(
          imagePath,
          width: 160,
          height: 160,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('❌ [AddProfileImageScreen] Failed to load network image: $error');
            return Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.grey.shade600,
            );
          },
        );
      } else {
        // It's a file path
        print('📁 [AddProfileImageScreen] Displaying local file image');
        return Image.file(
          File(imagePath),
          width: 160,
          height: 160,
          fit: BoxFit.cover,
        );
      }
    }
    
    // Fallback
    return Icon(
      Icons.person,
      size: 48,
      color: Colors.grey.shade600,
    );
  }

  @override
  void dispose() {
    _taglineController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
