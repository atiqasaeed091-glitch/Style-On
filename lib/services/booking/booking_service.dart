import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:myapp/services/user/user_service.dart';

class BookingService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserService _userService = UserService();

  /// Create a new booking
  Future<Map<String, dynamic>> createBooking({
    required String salonId,
    required DateTime bookingDate,
    required String bookingTime,
    required String serviceType, // 'in_salon' or 'at_home'
    required List<Map<String, dynamic>> services, // List of {service_id, service_name, price, quantity}
    String? customerAddress,
    double? customerLatitude,
    double? customerLongitude,
    double? distanceKm,
    int taxPercentage = 0,
    String? paymentMethod,
  }) async {
    try {
      print('🔍 [BookingService] Getting user ID...');
      final userId = _userService.currentUserId;
      print('🔍 [BookingService] User ID: $userId');
      
      if (userId == null) {
        print('❌ [BookingService] No user logged in');
        return {
          'success': false,
          'message': 'No user logged in',
        };
      }

      // Calculate pricing
      final int subtotal = services.fold(
        0,
        (sum, service) => sum + ((service['price'] as int) * (service['quantity'] as int? ?? 1)),
      );
      final int taxAmount = (subtotal * taxPercentage / 100).round();
      final int totalAmount = subtotal + taxAmount;

      // Create booking
      final response = await _supabase.from('bookings').insert({
        'customer_id': userId,
        'salon_id': salonId,
        'booking_date': bookingDate.toIso8601String().split('T')[0],
        'booking_time': bookingTime,
        'service_type': serviceType,
        'customer_address': customerAddress,
        'customer_latitude': customerLatitude,
        'customer_longitude': customerLongitude,
        'distance_km': distanceKm,
        'subtotal': subtotal,
        'tax_percentage': taxPercentage,
        'tax_amount': taxAmount,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        'payment_status': 'pending',
        'status': 'pending',
      }).select().single();

      final bookingId = response['id'] as String;

      // Create booking services
      final bookingServices = services.map((service) {
        return {
          'booking_id': bookingId,
          'service_id': service['service_id'],
          'service_name': service['service_name'],
          'price': service['price'],
          'quantity': service['quantity'] ?? 1,
        };
      }).toList();

      await _supabase.from('booking_services').insert(bookingServices);

      return {
        'success': true,
        'message': 'Booking created successfully',
        'booking': BookingModel.fromJson(response),
      };
    } catch (e) {
      print('Error creating booking: $e');
      return {
        'success': false,
        'message': 'Failed to create booking: ${e.toString()}',
      };
    }
  }

  /// Get customer bookings
  Future<List<BookingModel>> getCustomerBookings(String customerId) async {
    try {
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('customer_id', customerId)
          .order('booking_date', ascending: false);

      return (response as List)
          .map((booking) => BookingModel.fromJson(booking))
          .toList();
    } catch (e) {
      print('Error getting customer bookings: $e');
      return [];
    }
  }

  /// Get current user's bookings
  Future<List<BookingModel>> getCurrentUserBookings() async {
    final userId = _userService.currentUserId;
    if (userId == null) return [];
    return getCustomerBookings(userId);
  }

  /// Get current user's bookings with salon details
  Future<List<BookingModel>> getCurrentUserBookingsWithDetails() async {
    final userId = _userService.currentUserId;
    if (userId == null) return [];
    
    try {
      final response = await _supabase
          .from('bookings')
          .select('''
            *,
            salons!inner(
              id,
              name,
              tagline,
              address,
              latitude,
              longitude
            )
          ''')
          .eq('customer_id', userId)
          .order('booking_date', ascending: false);

      return (response as List).map((booking) {
        final bookingModel = BookingModel.fromJson(booking);
        // Add salon details from the joined data
        final salonData = booking['salons'];
        if (salonData != null) {
          // Use tagline if available, otherwise fall back to name
          final displayName = (salonData['tagline'] != null && 
                               (salonData['tagline'] as String).isNotEmpty)
              ? salonData['tagline'] as String
              : salonData['name'] as String?;
          
          return bookingModel.copyWith(
            salonName: displayName,
            salonAddress: salonData['address'] as String?,
            salonLatitude: salonData['latitude'] != null 
                ? double.parse(salonData['latitude'].toString()) 
                : null,
            salonLongitude: salonData['longitude'] != null 
                ? double.parse(salonData['longitude'].toString()) 
                : null,
          );
        }
        return bookingModel;
      }).toList();
    } catch (e) {
      print('Error getting customer bookings with details: $e');
      return [];
    }
  }


  /// Get salon bookings
  Future<List<BookingModel>> getSalonBookings(String salonId) async {
    try {
      final response = await _supabase
          .from('bookings')
          .select('*, users:customer_id(name)')
          .eq('salon_id', salonId)
          .order('booking_date', ascending: false);

      return (response as List)
          .map((booking) => BookingModel.fromJson(booking))
          .toList();
    } catch (e) {
      print('Error getting salon bookings: $e');
      return [];
    }
  }

  /// Get booked time slots for a specific salon and date
  Future<List<String>> getBookedTimeSlots({
    required String salonId,
    required String date, // Format: YYYY-MM-DD
  }) async {
    try {
      print('🔍 [BookingService] Fetching booked slots for salon: $salonId on $date');
      
      final response = await _supabase
          .from('bookings')
          .select('booking_time')
          .eq('salon_id', salonId)
          .eq('booking_date', date)
          .inFilter('status', ['pending', 'confirmed', 'in_progress']); // Exclude cancelled/completed
      
      final bookedSlots = (response as List)
          .map((booking) => booking['booking_time'] as String)
          .toList();
      
      print('✅ [BookingService] Found ${bookedSlots.length} booked slots: $bookedSlots');
      return bookedSlots;
    } catch (e) {
      print('❌ [BookingService] Error getting booked time slots: $e');
      return [];
    }
  }


  /// Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final response = await _supabase
          .from('bookings')
          .select('*, users:customer_id(name)')
          .eq('id', bookingId)
          .single();

      return BookingModel.fromJson(response);
    } catch (e) {
      print('Error getting booking by ID: $e');
      return null;
    }
  }

  /// Get booking details with services
  Future<Map<String, dynamic>?> getBookingDetails(String bookingId) async {
    try {
      final booking = await getBookingById(bookingId);
      if (booking == null) return null;

      final services = await getBookingServices(bookingId);

      return {
        'booking': booking,
        'services': services,
      };
    } catch (e) {
      print('Error getting booking details: $e');
      return null;
    }
  }

  /// Get booking services
  Future<List<BookingServiceModel>> getBookingServices(String bookingId) async {
    try {
      final response = await _supabase
          .from('booking_services')
          .select()
          .eq('booking_id', bookingId);

      return (response as List)
          .map((service) => BookingServiceModel.fromJson(service))
          .toList();
    } catch (e) {
      print('Error getting booking services: $e');
      return [];
    }
  }

  /// Update booking status
  Future<bool> updateBookingStatus(String bookingId, String status) async {
    try {
      final updates = {'status': status};

      // If completed, set completed_at
      if (status == 'completed') {
        updates['completed_at'] = DateTime.now().toIso8601String();
      }

      await _supabase.from('bookings').update(updates).eq('id', bookingId);

      return true;
    } catch (e) {
      print('Error updating booking status: $e');
      return false;
    }
  }

  /// Confirm booking (salon owner)
  Future<bool> confirmBooking(String bookingId) async {
    return updateBookingStatus(bookingId, 'confirmed');
  }

  /// Start booking (in progress)
  Future<bool> startBooking(String bookingId) async {
    return updateBookingStatus(bookingId, 'in_progress');
  }

  /// Complete booking
  Future<bool> completeBooking(String bookingId) async {
    return updateBookingStatus(bookingId, 'completed');
  }

  /// Cancel booking
  Future<bool> cancelBooking({
    required String bookingId,
    String? cancellationReason,
  }) async {
    try {
      final userId = _userService.currentUserId;
      if (userId == null) return false;

      await _supabase.from('bookings').update({
        'status': 'cancelled',
        'cancelled_by': userId,
        'cancellation_reason': cancellationReason,
        'cancelled_at': DateTime.now().toIso8601String(),
      }).eq('id', bookingId);

      return true;
    } catch (e) {
      print('Error cancelling booking: $e');
      return false;
    }
  }

  /// Update payment status
  Future<bool> updatePaymentStatus(String bookingId, String paymentStatus) async {
    try {
      await _supabase
          .from('bookings')
          .update({'payment_status': paymentStatus})
          .eq('id', bookingId);

      return true;
    } catch (e) {
      print('Error updating payment status: $e');
      return false;
    }
  }

  /// Get bookings by status
  Future<List<BookingModel>> getBookingsByStatus({
    required String salonId,
    required String status,
  }) async {
    try {
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('salon_id', salonId)
          .eq('status', status)
          .order('booking_date', ascending: true);

      return (response as List)
          .map((booking) => BookingModel.fromJson(booking))
          .toList();
    } catch (e) {
      print('Error getting bookings by status: $e');
      return [];
    }
  }

  /// Get upcoming bookings for salon
  Future<List<BookingModel>> getUpcomingSalonBookings(String salonId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('salon_id', salonId)
          .gte('booking_date', today)
          .neq('status', 'cancelled')
          .neq('status', 'completed')
          .order('booking_date', ascending: true)
          .order('booking_time', ascending: true);

      return (response as List)
          .map((booking) => BookingModel.fromJson(booking))
          .toList();
    } catch (e) {
      print('Error getting upcoming salon bookings: $e');
      return [];
    }
  }

  /// Check if a booking has been reviewed
  Future<bool> hasReviewForBooking(String bookingId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select('id')
          .eq('booking_id', bookingId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error checking review for booking: $e');
      return false;
    }
  }
}
