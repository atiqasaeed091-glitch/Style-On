import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/service_model.dart';
import 'package:myapp/services/user/user_service.dart';

class SalonServicesManagementService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserService _userService = UserService();

  /// Create a new service for a salon
  Future<Map<String, dynamic>> createService({
    required String salonId,
    required String name,
    required int price,
    required int durationMinutes,
    String? categoryId,
    String? description,
    String? imageUrl,
    bool isAvailable = true,
  }) async {
    try {
      final response = await _supabase.from('services').insert({
        'salon_id': salonId,
        'name': name,
        'price': price,
        'duration_minutes': durationMinutes,
        'is_available': isAvailable,
        'image_url': imageUrl,
      }).select().single();

      return {
        'success': true,
        'message': 'Service created successfully',
        'service': ServiceModel.fromJson(response),
      };
    } catch (e) {
      print('Error creating service: $e');
      return {
        'success': false,
        'message': 'Failed to create service: ${e.toString()}',
      };
    }
  }

  /// Get all services for a salon
  Future<List<ServiceModel>> getSalonServices(String salonId) async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .eq('salon_id', salonId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();
    } catch (e) {
      print('Error getting salon services: $e');
      return [];
    }
  }

  /// Get available services for a salon
  Future<List<ServiceModel>> getAvailableSalonServices(String salonId) async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .eq('salon_id', salonId)
          .eq('is_available', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();
    } catch (e) {
      print('Error getting available salon services: $e');
      return [];
    }
  }

  /// Get service by ID
  Future<ServiceModel?> getServiceById(String serviceId) async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .eq('id', serviceId)
          .single();

      return ServiceModel.fromJson(response);
    } catch (e) {
      print('Error getting service by ID: $e');
      return null;
    }
  }

  /// Update service details
  Future<bool> updateService(String serviceId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('services')
          .update(updates)
          .eq('id', serviceId);

      return true;
    } catch (e) {
      print('Error updating service: $e');
      return false;
    }
  }

  /// Update service availability
  Future<bool> toggleServiceAvailability(String serviceId, bool isAvailable) async {
    return updateService(serviceId, {'is_available': isAvailable});
  }

  /// Delete service
  Future<bool> deleteService(String serviceId) async {
    try {
      await _supabase.from('services').delete().eq('id', serviceId);
      return true;
    } catch (e) {
      print('Error deleting service: $e');
      return false;
    }
  }

  /// Get all service categories
  Future<List<ServiceCategoryModel>> getServiceCategories() async {
    try {
      final response = await _supabase
          .from('service_categories')
          .select()
          .order('display_order', ascending: true);

      return (response as List)
          .map((category) => ServiceCategoryModel.fromJson(category))
          .toList();
    } catch (e) {
      print('Error getting service categories: $e');
      return [];
    }
  }

  /// Get services by category for a salon
  Future<List<ServiceModel>> getServicesByCategory({
    required String salonId,
    required String categoryId,
  }) async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .eq('salon_id', salonId)
          .eq('category_id', categoryId)
          .eq('is_available', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();
    } catch (e) {
      print('Error getting services by category: $e');
      return [];
    }
  }

  /// Search services by name
  Future<List<ServiceModel>> searchServices({
    required String salonId,
    required String query,
  }) async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .eq('salon_id', salonId)
          .ilike('name', '%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();
    } catch (e) {
      print('Error searching services: $e');
      return [];
    }
  }

  // ============================================================================
  // PACKAGE MANAGEMENT METHODS
  // ============================================================================

  /// Create a service package
  Future<Map<String, dynamic>> createPackage({
    required String salonId,
    required String name,
    required int price,
    required List<String> serviceIds,
    required int totalDuration,
    String? imageUrl,
    String? description,
  }) async {
    try {
      // 1. Create the package
      final packageResponse = await _supabase.from('service_packages').insert({
        'salon_id': salonId,
        'name': name,
        'description': description,
        'price': price,
        'duration_minutes': totalDuration,
        'image_url': imageUrl,
        'is_available': true,
      }).select().single();

      final packageId = packageResponse['id'];

      // 2. Link services to package in package_services junction table
      final packageServiceLinks = serviceIds.map((serviceId) => {
        'package_id': packageId,
        'service_id': serviceId,
      }).toList();

      await _supabase.from('package_services').insert(packageServiceLinks);

      return {
        'success': true,
        'message': 'Package created successfully',
        'package_id': packageId,
      };
    } catch (e) {
      print('Error creating package: $e');
      return {
        'success': false,
        'message': 'Failed to create package: ${e.toString()}',
      };
    }
  }

  /// Get all packages for a salon
  Future<List<Map<String, dynamic>>> getSalonPackages(String salonId) async {
    try {
      final response = await _supabase
          .from('service_packages')
          .select('''
            *,
            package_services (
              service_id,
              services (
                id,
                name,
                price,
                duration_minutes,
                image_url
              )
            )
          ''')
          .eq('salon_id', salonId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting salon packages: $e');
      return [];
    }
  }

  /// Update package details
  Future<bool> updatePackage(String packageId, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('service_packages')
          .update(updates)
          .eq('id', packageId);

      return true;
    } catch (e) {
      print('Error updating package: $e');
      return false;
    }
  }

  /// Delete package
  Future<bool> deletePackage(String packageId) async {
    try {
      // Delete package (cascade will delete package_services entries)
      await _supabase.from('service_packages').delete().eq('id', packageId);
      return true;
    } catch (e) {
      print('Error deleting package: $e');
      return false;
    }
  }

  /// Update package services
  Future<bool> updatePackageServices({
    required String packageId,
    required List<String> serviceIds,
  }) async {
    try {
      // 1. Delete existing package service links
      await _supabase
          .from('package_services')
          .delete()
          .eq('package_id', packageId);

      // 2. Add new service links
      final packageServiceLinks = serviceIds.map((serviceId) => {
        'package_id': packageId,
        'service_id': serviceId,
      }).toList();

      await _supabase.from('package_services').insert(packageServiceLinks);

      return true;
    } catch (e) {
      print('Error updating package services: $e');
      return false;
    }
  }
}
