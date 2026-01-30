import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/user_model.dart';
import 'package:myapp/services/auth/google_auth_service.dart';

class UserService {
  // Singleton pattern
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();
  
  final SupabaseClient _supabase = Supabase.instance.client;
  final GoogleAuthService _googleAuth = GoogleAuthService();
  
  // Cache for Google user ID
  String? _cachedGoogleUserId;

  /// Get current logged in user
  User? get currentUser => _supabase.auth.currentUser;

  /// Get current user ID (Supabase Auth only - for backward compatibility)
  /// Now also returns cached Google user ID if available
  String? get currentUserId {
    // First check Supabase Auth
    final authUserId = currentUser?.id;
    if (authUserId != null) return authUserId;
    
    // Then check cached Google user ID
    return _cachedGoogleUserId;
  }

  /// Get current user ID (supports both Supabase Auth and Google Sign-In)
  Future<String?> getCurrentUserId() async {
    print('🔍 [UserService] Getting current user ID...');
    
    // First check Supabase Auth
    final authUser = currentUser;
    print('🔍 [UserService] Supabase Auth user: ${authUser?.id}');
    if (authUser != null) {
      return authUser.id;
    }
    
    // Then check Google Sign-In
    final googleUser = _googleAuth.currentUser;
    print('🔍 [UserService] Google user: ${googleUser?.email}');
    
    if (googleUser != null) {
      // Get user from database by email
      print('🔍 [UserService] Looking up user by email: ${googleUser.email}');
      final user = await _googleAuth.getUserByEmail(googleUser.email);
      print('🔍 [UserService] Database user: ${user?['id']}');
      
      // Cache the user ID for sync access
      if (user != null) {
        _cachedGoogleUserId = user['id'];
      }
      
      return user?['id'];
    }
    
    print('⚠️ [UserService] No user found');
    return null;
  }
  
  /// Initialize user service (call this after Google Sign-In)
  Future<void> initialize() async {
    await getCurrentUserId(); // This will cache the Google user ID
  }

  /// Get user profile by ID
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      print('🔍 [UserService] Getting user profile for ID: $userId');
      
      // Use RPC function to bypass RLS
      final result = await _supabase.rpc('get_user_by_id', params: {
        'p_user_id': userId,
      });
      
      print('🔍 [UserService] RPC result: $result');
      
      // RPC returns a list, get first item
      if (result != null && result is List && result.isNotEmpty) {
        final userData = result[0] as Map<String, dynamic>;
        print('✅ [UserService] User profile found: ${userData['name']}');
        return UserModel.fromJson(userData);
      }
      
      print('⚠️ [UserService] No user profile found');
      return null;
    } catch (e) {
      print('❌ [UserService] Error getting user profile: $e');
      return null;
    }
  }

  /// Get current user's profile
  Future<UserModel?> getCurrentUserProfile() async {
    if (currentUserId == null) return null;
    return getUserProfile(currentUserId!);
  }

  /// Update user profile
  Future<bool> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('users')
          .update(updates)
          .eq('id', userId);
      
      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  /// Update current user's profile
  Future<bool> updateCurrentUserProfile(Map<String, dynamic> updates) async {
    if (currentUserId == null) return false;
    return updateUserProfile(currentUserId!, updates);
  }

  /// Update user's name
  Future<bool> updateUserName(String userId, String name) async {
    return updateUserProfile(userId, {'name': name});
  }

  /// Update user's phone number
  Future<bool> updateUserPhone(String userId, String phoneNumber) async {
    return updateUserProfile(userId, {'phone_number': phoneNumber});
  }

  /// Update user's profile image URL
  Future<bool> updateUserProfileImage(String userId, String imageUrl) async {
    return updateUserProfile(userId, {'profile_image_url': imageUrl});
  }

  /// Check if user is a salon owner
  Future<bool> isSalonOwner(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('is_salon_owner')
          .eq('id', userId)
          .single();
      
      return response['is_salon_owner'] as bool? ?? false;
    } catch (e) {
      print('Error checking if user is salon owner: $e');
      return false;
    }
  }

  /// Check if current user is a salon owner
  Future<bool> isCurrentUserSalonOwner() async {
    if (currentUserId == null) return false;
    return isSalonOwner(currentUserId!);
  }

  /// Switch user role to salon owner
  Future<bool> switchToSalonOwner(String userId) async {
    return updateUserProfile(userId, {
      'is_salon_owner': true,
      'user_role': 'salon_owner',
    });
  }

  /// Switch user role to customer
  Future<bool> switchToCustomer(String userId) async {
    return updateUserProfile(userId, {
      'user_role': 'customer',
    });
  }

  /// Delete user account
  Future<bool> deleteUserAccount(String userId) async {
    try {
      await _supabase
          .from('users')
          .delete()
          .eq('id', userId);
      
      return true;
    } catch (e) {
      print('Error deleting user account: $e');
      return false;
    }
  }

  /// Get user's location
  Future<Map<String, dynamic>?> getUserLocation(String userId) async {
    try {
      final response = await _supabase
          .from('user_locations')
          .select()
          .eq('user_id', userId)
          .eq('is_primary', true)
          .single();
      
      return response;
    } catch (e) {
      print('Error getting user location: $e');
      return null;
    }
  }

  /// Save user location
  Future<bool> saveUserLocation({
    required String userId,
    required String address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    double? latitude,
    double? longitude,
    bool isPrimary = true,
  }) async {
    try {
      // If setting as primary, unset other primary locations first
      if (isPrimary) {
        await _supabase
            .from('user_locations')
            .update({'is_primary': false})
            .eq('user_id', userId);
      }

      await _supabase.from('user_locations').insert({
        'user_id': userId,
        'address': address,
        'city': city,
        'state': state,
        'country': country,
        'postal_code': postalCode,
        'latitude': latitude,
        'longitude': longitude,
        'is_primary': isPrimary,
      });
      
      return true;
    } catch (e) {
      print('Error saving user location: $e');
      return false;
    }
  }
}
