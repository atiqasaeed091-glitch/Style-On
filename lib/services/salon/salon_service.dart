import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/salon_model.dart';
import 'package:myapp/services/user/user_service.dart';

class SalonService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserService _userService = UserService();

  /// Create a new salon profile
  Future<Map<String, dynamic>> createSalon({
    required String name,
    required String address,
    String? description,
    String? salonImageUrl,
    double? latitude,
    double? longitude,
    String? phoneNumber,
    bool offersHomeService = false,
    int homeServiceRadiusKm = 0,
  }) async {
    try {
      final userId = _userService.currentUserId;
      if (userId == null) {
        return {
          'success': false,
          'message': 'No user logged in',
        };
      }

      print('🚀 [SalonService] Creating salon with data:');
      print('   Name: $name');
      print('   Address: $address');
      print('   Lat: $latitude, Lng: $longitude');

      final response = await _supabase.from('salons').insert({
        'owner_id': userId,
        'name': name,
        'description': description,
        'salon_image_url': salonImageUrl,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'phone_number': phoneNumber,
        'offers_home_service': offersHomeService,
        'home_service_radius_km': homeServiceRadiusKm,
      }).select().single();

      print('✅ [SalonService] Salon created successfully: ${response['id']}');

      return {
        'success': true,
        'message': 'Salon created successfully',
        'salon': SalonModel.fromJson(response),
      };
    } catch (e) {
      print('❌ [SalonService] Error creating salon: $e');
      return {
        'success': false,
        'message': 'Failed to create salon: ${e.toString()}',
      };
    }
  }

  /// Get salon by owner ID
  Future<SalonModel?> getSalonByOwnerId(String ownerId) async {
    try {
      final response = await _supabase
          .from('salons')
          .select()
          .eq('owner_id', ownerId)
          .maybeSingle(); // Use maybeSingle instead of single to avoid error when no rows

      if (response == null) {
        // User doesn't own a salon - this is normal for regular customers
        return null;
      }

      return SalonModel.fromJson(response);
    } catch (e) {
      print('Error getting salon by owner ID: $e');
      return null;
    }
  }

  /// Get current user's salon
  Future<SalonModel?> getCurrentUserSalon() async {
    final userId = _userService.currentUserId;
    if (userId == null) return null;
    return getSalonByOwnerId(userId);
  }

  /// Get salon by ID
  Future<SalonModel?> getSalonById(String salonId) async {
    try {
      final response = await _supabase
          .from('salons')
          .select()
          .eq('id', salonId)
          .single();

      return SalonModel.fromJson(response);
    } catch (e) {
      print('Error getting salon by ID: $e');
      return null;
    }
  }

  /// Update salon details
  Future<bool> updateSalon(String salonId, Map<String, dynamic> updates) async {
    try {
      print('🚀 [SalonService] Updating salon $salonId with data:');
      updates.forEach((key, value) {
        print('   $key: $value');
      });

      await _supabase
          .from('salons')
          .update(updates)
          .eq('id', salonId);

      print('✅ [SalonService] Salon updated successfully');
      return true;
    } catch (e) {
      print('❌ [SalonService] Error updating salon: $e');
      return false;
    }
  }

  /// Update salon images
  Future<bool> updateSalonImages({
    required String salonId,
    String? salonImageUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (salonImageUrl != null) updates['salon_image_url'] = salonImageUrl;

    if (updates.isEmpty) return false;
    return updateSalon(salonId, updates);
  }

  /// Toggle salon active status
  Future<bool> toggleSalonActiveStatus(String salonId, bool isActive) async {
    return updateSalon(salonId, {'is_active': isActive});
  }

  /// Delete salon
  Future<bool> deleteSalon(String salonId) async {
    try {
      await _supabase.from('salons').delete().eq('id', salonId);
      return true;
    } catch (e) {
      print('Error deleting salon: $e');
      return false;
    }
  }

  /// Get all active salons
  Future<List<SalonModel>> getAllActiveSalons() async {
    try {
      final response = await _supabase
          .from('salons')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((salon) => SalonModel.fromJson(salon))
          .toList();
    } catch (e) {
      print('Error getting active salons: $e');
      return [];
    }
  }

  /// Search salons by name or services
  Future<List<Map<String, dynamic>>> searchSalons(String query) async {
    try {
      // Search salons by name
      final salonResponse = await _supabase
          .from('salons')
          .select()
          .eq('is_active', true)
          .or('name.ilike.%$query%,tagline.ilike.%$query%')
          .order('average_rating', ascending: false);

      // Search salons by services
      final serviceResponse = await _supabase
          .from('services')
          .select('salon_id, salons!inner(*)')
          .eq('is_available', true)
          .ilike('name', '%$query%');

      // Combine results and remove duplicates
      final Set<String> salonIds = {};
      final List<Map<String, dynamic>> results = [];

      // Add salons from direct search
      for (var salon in salonResponse as List) {
        if (!salonIds.contains(salon['id'])) {
          salonIds.add(salon['id']);
          results.add(salon);
        }
      }

      // Add salons from service search
      for (var service in serviceResponse as List) {
        final salon = service['salons'];
        if (salon != null && !salonIds.contains(salon['id']) && salon['is_active'] == true) {
          salonIds.add(salon['id']);
          results.add(salon);
        }
      }

      // Sort by rating
      results.sort((a, b) {
        final ratingA = (a['average_rating'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['average_rating'] as num?)?.toDouble() ?? 0.0;
        return ratingB.compareTo(ratingA);
      });

      return results;
    } catch (e) {
      print('Error searching salons: $e');
      return [];
    }
  }

  /// Search services across all salons
  Future<List<Map<String, dynamic>>> searchServices(String query) async {
    try {
      final response = await _supabase
          .from('services')
          .select('*, salons!inner(id, name, tagline, address, salon_image_url, average_rating, offers_home_service)')
          .eq('is_available', true)
          .eq('salons.is_active', true)
          .ilike('name', '%$query%')
          .order('price', ascending: true);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error searching services: $e');
      return [];
    }
  }


  /// Get nearby salons using the database function
  Future<List<Map<String, dynamic>>> getNearbySalons({
    required double latitude,
    required double longitude,
    int radiusKm = 50,
  }) async {
    try {
      final response = await _supabase.rpc(
        'get_nearby_salons',
        params: {
          'user_lat': latitude,
          'user_lon': longitude,
          'radius_km': radiusKm,
        },
      );

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting nearby salons: $e');
      return [];
    }
  }

  /// Get salon with full details (including services count, etc.)
  Future<Map<String, dynamic>?> getSalonDetails(String salonId) async {
    try {
      final response = await _supabase
          .from('salon_summary')
          .select()
          .eq('id', salonId)
          .single();

      return response;
    } catch (e) {
      print('Error getting salon details: $e');
      return null;
    }
  }

  /// Upsert working hours for a salon (insert or update)
  Future<bool> upsertWorkingHours({
    required String salonId,
    required int dayOfWeek,
    required bool isOpen,
    String? openingTime,
    String? closingTime,
  }) async {
    try {
      await _supabase.from('salon_working_hours').upsert({
        'salon_id': salonId,
        'day_of_week': dayOfWeek,
        'is_open': isOpen,
        'opening_time': openingTime,
        'closing_time': closingTime,
      }, onConflict: 'salon_id,day_of_week');

      return true;
    } catch (e) {
      print('Error upserting working hours: $e');
      return false;
    }
  }

  /// Get working hours for a salon
  Future<List<Map<String, dynamic>>> getWorkingHours(String salonId) async {
    try {
      final response = await _supabase
          .from('salon_working_hours')
          .select()
          .eq('salon_id', salonId)
          .order('day_of_week');

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting working hours: $e');
      return [];
    }
  }
}
