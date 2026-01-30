import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/storage/storage_service.dart';
import 'package:myapp/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final UserService _userService = UserService();
  final StorageService _storageService = StorageService();
  
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isChangingPassword = false;
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  
  bool _isLoading = true;
  bool _isSaving = false;
  File? _selectedImage;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    
    try {
      final userId = _userService.currentUserId;
      if (userId != null) {
        final userProfile = await _userService.getUserProfile(userId);
        if (userProfile != null && mounted) {
          setState(() {
            _usernameController.text = userProfile.name ?? '';
            _emailController.text = userProfile.email;
            _currentImageUrl = userProfile.profileImageUrl;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _isPasswordValid() {
    final password = _newPasswordController.text;
    return password.length >= 8 && 
           password.length <= 20 && 
           RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]').hasMatch(password);
  }

  bool _hasMinLength() => _newPasswordController.text.length >= 8 && _newPasswordController.text.length <= 20;
  bool _hasSpecialChars() => RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])').hasMatch(_newPasswordController.text);

  void _changeImage() async {
    final ImagePicker picker = ImagePicker();
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  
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

                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1024,
                    maxHeight: 1024,
                    imageQuality: 85,
                  );
                  if (image != null) {
                    setState(() {
                      _selectedImage = File(image.path);
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 1024,
                    maxHeight: 1024,
                    imageQuality: 85,
                  );
                  if (image != null) {
                    setState(() {
                      _selectedImage = File(image.path);
                    });
                  }
                },
              ),
              if (_currentImageUrl != null || _selectedImage != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImage = null;
                      _currentImageUrl = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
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


  void _saveChanges() async {
    if (_isChangingPassword) {
      if (_oldPasswordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your old password')),
        );
        return;
      }
      if (!_isPasswordValid()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password does not meet requirements')),
        );
        return;
      }
    }
    
    if (_usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    setState(() => _isSaving = true);
    
    try {
      final userId = _userService.currentUserId;
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      String? imageUrl = _currentImageUrl;
      
      // Upload new image if selected
      if (_selectedImage != null) {
        final uploadedUrl = await _storageService.uploadProfileImage(
          userId: userId,
          imageFile: _selectedImage!,
        );
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }
      
      // Update profile data
      final updateData = {
        'name': _usernameController.text.trim(),
        'profile_image_url': imageUrl,
      };
      
      final success = await _userService.updateUserProfile(userId, updateData);
      
      if (!success) {
        throw Exception('Failed to update profile');
      }
      
      // Update password if requested
      if (_isChangingPassword && _newPasswordController.text.isNotEmpty) {
        try {
          await Supabase.instance.client.auth.updateUser(
            UserAttributes(
              password: _newPasswordController.text,
            ),
          );
        } catch (e) {
          print('Error updating password: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Profile updated but password change failed: ${e.toString()}'),
                backgroundColor: Colors.orange,
              ),
            );
            setState(() => _isSaving = false);
            return;
          }
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Changes saved successfully'),
            backgroundColor: Color(0xFF6D214F),
          ),
        );
        Get.back(result: true);
      }
    } catch (e) {
      print('Error saving changes: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save changes: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Get.back(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6D214F),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Image with camera icon
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!) as ImageProvider
                        : _currentImageUrl != null && _currentImageUrl!.isNotEmpty
                            ? NetworkImage(_currentImageUrl!)
                            : const AssetImage('assets/images/barber1.jpeg'),
                    child: _selectedImage == null && (_currentImageUrl == null || _currentImageUrl!.isEmpty)
                        ? const Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _changeImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade700,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Username
              Text(
                _usernameController.text.isNotEmpty ? _usernameController.text : 'User Name',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 5),
              
              // Email
              Text(
                _emailController.text,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Personal Information Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'personal information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Name Field
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    icon: Icon(Icons.person, color: Colors.grey),
                    hintText: 'Name',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Password Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              
              if (!_isChangingPassword) ...[
                // Show password dots
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock, color: Colors.grey),
                      const SizedBox(width: 15),
                      const Text(
                        '••••••••••',
                        style: TextStyle(fontSize: 18, letterSpacing: 2),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.grey),
                        onPressed: () {
                          setState(() {
                            _isChangingPassword = true;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Old Password Field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _oldPasswordController,
                    obscureText: _obscureOldPassword,
                    decoration: InputDecoration(
                      icon: const Icon(Icons.lock, color: Colors.grey),
                      hintText: 'Old Password',
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureOldPassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureOldPassword = !_obscureOldPassword;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                
                // New Password Field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _newPasswordController,
                    obscureText: _obscureNewPassword,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      icon: const Icon(Icons.lock, color: Colors.grey),
                      hintText: 'New Password',
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureNewPassword = !_obscureNewPassword;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Password Requirements
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your password must have:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                
                _buildPasswordRequirement(
                  '8 to 20 characters',
                  _hasMinLength(),
                ),
                const SizedBox(height: 8),
                _buildPasswordRequirement(
                  'Letters, numbers and special characters',
                  _hasSpecialChars(),
                ),
              ],
              
              const SizedBox(height: 40),
              
              // Change Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D214F),
                    disabledBackgroundColor: Colors.grey[400],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Change',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          Icons.check_circle,
          color: isMet ? const Color(0xFF6D214F) : Colors.grey.shade400,
          size: 24,
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            color: isMet ? Colors.black87 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }
}
