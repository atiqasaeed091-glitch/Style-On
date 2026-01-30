import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/services/user/user_service.dart';

class UserRoleService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserService _userService = UserService();

  /// Check if user already has a salon profile
  Future<bool> hasSalonProfile(String userId) async {
    try {
      final response = await _supabase
          .from('salons')
          .select('id')
          .eq('owner_id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      print('Error checking salon profile: $e');
      return false;
    }
  }

  /// Check if current user has a salon profile
  Future<bool> currentUserHasSalonProfile() async {
    final userId = _userService.currentUserId;
    if (userId == null) return false;
    return hasSalonProfile(userId);
  }

  /// Switch user to salon owner role
  /// Returns a map with:
  /// - success: bool
  /// - hasSalon: bool (whether user already has a salon)
  /// - message: String (error message if any)
  Future<Map<String, dynamic>> switchToSalonOwnerRole(String userId) async {
    try {
      // Check if user already has a salon
      final hasSalon = await hasSalonProfile(userId);

      // Update user role
      final success = await _userService.switchToSalonOwner(userId);
      
      if (!success) {
        return {
          'success': false,
          'hasSalon': false,
          'message': 'Failed to update user role',
        };
      }

      return {
        'success': true,
        'hasSalon': hasSalon,
        'message': hasSalon 
            ? 'Welcome back to salon owner mode!' 
            : 'Please complete your salon profile setup',
      };
    } catch (e) {
      print('Error switching to salon owner: $e');
      return {
        'success': false,
        'hasSalon': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  /// Switch current user to salon owner role
  Future<Map<String, dynamic>> switchCurrentUserToSalonOwner() async {
    final userId = _userService.currentUserId;
    if (userId == null) {
      return {
        'success': false,
        'hasSalon': false,
        'message': 'No user logged in',
      };
    }
    return switchToSalonOwnerRole(userId);
  }

  /// Switch user back to customer role
  Future<bool> switchToCustomerRole(String userId) async {
    return _userService.switchToCustomer(userId);
  }

  /// Switch current user back to customer role
  Future<bool> switchCurrentUserToCustomer() async {
    final userId = _userService.currentUserId;
    if (userId == null) return false;
    return switchToCustomerRole(userId);
  }

  /// Get user's current role
  Future<String?> getUserRole(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('user_role')
          .eq('id', userId)
          .single();
      
      return response['user_role'] as String?;
    } catch (e) {
      print('Error getting user role: $e');
      return null;
    }
  }

  /// Get current user's role
  Future<String?> getCurrentUserRole() async {
    final userId = _userService.currentUserId;
    if (userId == null) return null;
    return getUserRole(userId);
  }

  /// Check if user should see salon owner dashboard or customer dashboard
  Future<bool> shouldShowSalonOwnerDashboard(String userId) async {
    try {
      final user = await _userService.getUserProfile(userId);
      return user?.isSalonOwner ?? false;
    } catch (e) {
      print('Error checking dashboard type: $e');
      return false;
    }
  }

  /// Check if current user should see salon owner dashboard
  Future<bool> shouldCurrentUserSeeSalonOwnerDashboard() async {
    final userId = _userService.currentUserId;
    if (userId == null) return false;
    return shouldShowSalonOwnerDashboard(userId);
  }
}
