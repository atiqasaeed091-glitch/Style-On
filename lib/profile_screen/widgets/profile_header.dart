import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/profile_screen/edit_profile_screen.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileHeader extends StatefulWidget {
  const ProfileHeader({super.key});

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  final UserService _userService = UserService();
  String _userName = 'User';
  String? _profileImageUrl;
  bool _isLoading = true;
  bool _isGoogleUser = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkAuthProvider();
  }

  Future<void> _checkAuthProvider() async {
    try {
      // Check if user is signed in with Google by checking Supabase auth metadata
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        // Check if the user has Google as their provider
        final providers = user.appMetadata['providers'] as List?;
        final isGoogle = providers?.contains('google') ?? false;
        
        if (mounted) {
          setState(() {
            _isGoogleUser = isGoogle;
          });
        }
        print('🔍 [ProfileHeader] Is Google user: $isGoogle');
        print('🔍 [ProfileHeader] Providers: $providers');
      }
    } catch (e) {
      print('❌ [ProfileHeader] Error checking auth provider: $e');
    }
  }

  Future<void> _loadUserData() async {
    try {
      print('🔍 [ProfileHeader] Loading user data...');
      final userId = await _userService.getCurrentUserId();
      print('🔍 [ProfileHeader] User ID: $userId');
      
      if (userId != null) {
        final userProfile = await _userService.getUserProfile(userId);
        print('🔍 [ProfileHeader] User profile: $userProfile');
        
        if (userProfile != null && mounted) {
          print('🔍 [ProfileHeader] Name: ${userProfile.name}');
          print('🔍 [ProfileHeader] Image URL: ${userProfile.profileImageUrl}');
          
          setState(() {
            _userName = userProfile.name ?? 'User';
            _profileImageUrl = userProfile.profileImageUrl;
            _isLoading = false;
          });
          
          print('✅ [ProfileHeader] User data loaded successfully');
        } else {
          print('⚠️ [ProfileHeader] User profile is null');
          if (mounted) {
            setState(() => _isLoading = false);
          }
        }
      } else {
        print('⚠️ [ProfileHeader] User ID is null');
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      print('❌ [ProfileHeader] Error loading user data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Profile Image
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF8B3A62),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: _isLoading
                ? Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF8B3A62),
                        ),
                      ),
                    ),
                  )
                : _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                    ? Image.network(
                        _profileImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
          ),
        ),
        const SizedBox(width: 16),
        
        // User Name
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _userName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        
        // Edit Button (only show for email/password users, not Google users)
        if (!_isGoogleUser) ...[
          GestureDetector(
            onTap: () async {
              final result = await Get.to(
                () => const EditProfileScreen(),
                transition: Transition.rightToLeft,
                duration: const Duration(milliseconds: 300),
              );
              
              // Reload data if profile was updated
              if (result == true) {
                _loadUserData();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFB8296D),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Edit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Color(0xFFB8296D),
          ),
        ],
      ],
    );
  }
}
