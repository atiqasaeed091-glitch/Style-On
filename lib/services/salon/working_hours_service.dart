import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/working_hours_model.dart';

class WorkingHoursService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Set working hours for a specific day
  Future<Map<String, dynamic>> setWorkingHours({
    required String salonId,
    required int dayOfWeek,
    required bool isOpen,
    String? openingTime,
    String? closingTime,
  }) async {
    try {
      // Delete existing entry for this day if it exists
      await _supabase
          .from('salon_working_hours')
          .delete()
          .eq('salon_id', salonId)
          .eq('day_of_week', dayOfWeek);

      // Insert new working hours
      final response = await _supabase.from('salon_working_hours').insert({
        'salon_id': salonId,
        'day_of_week': dayOfWeek,
        'is_open': isOpen,
        'opening_time': openingTime,
        'closing_time': closingTime,
      }).select().single();

      return {
        'success': true,
        'message': 'Working hours set successfully',
        'workingHours': WorkingHoursModel.fromJson(response),
      };
    } catch (e) {
      print('Error setting working hours: $e');
      return {
        'success': false,
        'message': 'Failed to set working hours: ${e.toString()}',
      };
    }
  }

  /// Set working hours for multiple days at once
  Future<bool> setMultipleWorkingHours({
    required String salonId,
    required List<Map<String, dynamic>> workingHoursList,
  }) async {
    try {
      // Delete all existing working hours for this salon
      await _supabase
          .from('salon_working_hours')
          .delete()
          .eq('salon_id', salonId);

      // Prepare data for bulk insert
      final List<Map<String, dynamic>> insertData = workingHoursList.map((wh) {
        return {
          'salon_id': salonId,
          'day_of_week': wh['day_of_week'],
          'is_open': wh['is_open'],
          'opening_time': wh['opening_time'],
          'closing_time': wh['closing_time'],
        };
      }).toList();

      // Bulk insert
      await _supabase.from('salon_working_hours').insert(insertData);

      return true;
    } catch (e) {
      print('Error setting multiple working hours: $e');
      return false;
    }
  }

  /// Get working hours for a salon
  Future<List<WorkingHoursModel>> getWorkingHours(String salonId) async {
    try {
      final response = await _supabase
          .from('salon_working_hours')
          .select()
          .eq('salon_id', salonId)
          .order('day_of_week', ascending: true);

      return (response as List)
          .map((wh) => WorkingHoursModel.fromJson(wh))
          .toList();
    } catch (e) {
      print('Error getting working hours: $e');
      return [];
    }
  }

  /// Get working hours for a specific day
  Future<WorkingHoursModel?> getWorkingHoursForDay({
    required String salonId,
    required int dayOfWeek,
  }) async {
    try {
      final response = await _supabase
          .from('salon_working_hours')
          .select()
          .eq('salon_id', salonId)
          .eq('day_of_week', dayOfWeek)
          .single();

      return WorkingHoursModel.fromJson(response);
    } catch (e) {
      print('Error getting working hours for day: $e');
      return null;
    }
  }

  /// Update working hours for a specific day
  Future<bool> updateWorkingHours({
    required String id,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (isOpen != null) updates['is_open'] = isOpen;
      if (openingTime != null) updates['opening_time'] = openingTime;
      if (closingTime != null) updates['closing_time'] = closingTime;

      if (updates.isEmpty) return false;

      await _supabase
          .from('salon_working_hours')
          .update(updates)
          .eq('id', id);

      return true;
    } catch (e) {
      print('Error updating working hours: $e');
      return false;
    }
  }

  /// Delete working hours for a specific day
  Future<bool> deleteWorkingHours(String id) async {
    try {
      await _supabase.from('salon_working_hours').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error deleting working hours: $e');
      return false;
    }
  }

  /// Check if salon is open on a specific day
  Future<bool> isSalonOpenOnDay({
    required String salonId,
    required int dayOfWeek,
  }) async {
    try {
      final wh = await getWorkingHoursForDay(
        salonId: salonId,
        dayOfWeek: dayOfWeek,
      );
      return wh?.isOpen ?? false;
    } catch (e) {
      print('Error checking if salon is open: $e');
      return false;
    }
  }
}
