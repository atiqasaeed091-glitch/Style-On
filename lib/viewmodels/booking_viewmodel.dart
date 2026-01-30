import 'package:get/get.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:myapp/services/booking/booking_service.dart';

class BookingViewModel extends GetxController {
  final BookingService _bookingService = BookingService();

  // Observables
  final _isLoading = false.obs;
  final _errorMessage = ''.obs;
  final _customerBookings = <BookingModel>[].obs;
  final _salonBookings = <BookingModel>[].obs;
  final _selectedBooking = Rxn<BookingModel>();

  // Getters
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  List<BookingModel> get customerBookings => _customerBookings;
  List<BookingModel> get salonBookings => _salonBookings;
  BookingModel? get selectedBooking => _selectedBooking.value;

  /// Create a new booking
  Future<bool> createBooking({
    required String salonId,
    required DateTime bookingDate,
    required String bookingTime,
    required String serviceType,
    required List<Map<String, dynamic>> services,
    String? customerAddress,
    double? customerLatitude,
    double? customerLongitude,
    double? distanceKm,
    int taxPercentage = 0,
    String? paymentMethod,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final result = await _bookingService.createBooking(
        salonId: salonId,
        bookingDate: bookingDate,
        bookingTime: bookingTime,
        serviceType: serviceType,
        services: services,
        customerAddress: customerAddress,
        customerLatitude: customerLatitude,
        customerLongitude: customerLongitude,
        distanceKm: distanceKm,
        taxPercentage: taxPercentage,
        paymentMethod: paymentMethod,
      );

      if (result['success']) {
        _selectedBooking.value = result['booking'] as BookingModel;
        await loadCustomerBookings(); // Refresh bookings
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = result['message'] ?? 'Failed to create booking';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Load customer bookings
  Future<void> loadCustomerBookings() async {
    try {
      _isLoading.value = true;
      final bookings = await _bookingService.getCurrentUserBookings();
      _customerBookings.assignAll(bookings);
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading bookings: $e';
      _isLoading.value = false;
    }
  }

  /// Load salon bookings
  Future<void> loadSalonBookings(String salonId) async {
    try {
      _isLoading.value = true;
      final bookings = await _bookingService.getSalonBookings(salonId);
      _salonBookings.assignAll(bookings);
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading salon bookings: $e';
      _isLoading.value = false;
    }
  }

  /// Get booking by ID
  Future<void> loadBookingById(String bookingId) async {
    try {
      _isLoading.value = true;
      final booking = await _bookingService.getBookingById(bookingId);
      _selectedBooking.value = booking;
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading booking: $e';
      _isLoading.value = false;
    }
  }

  /// Confirm booking (salon owner)
  Future<bool> confirmBooking(String bookingId) async {
    try {
      _isLoading.value = true;
      final success = await _bookingService.confirmBooking(bookingId);
      
      if (success) {
        await loadBookingById(bookingId);
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to confirm booking';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Start booking
  Future<bool> startBooking(String bookingId) async {
    try {
      _isLoading.value = true;
      final success = await _bookingService.startBooking(bookingId);
      
      if (success) {
        await loadBookingById(bookingId);
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to start booking';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Complete booking
  Future<bool> completeBooking(String bookingId) async {
    try {
      _isLoading.value = true;
      final success = await _bookingService.completeBooking(bookingId);
      
      if (success) {
        await loadBookingById(bookingId);
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to complete booking';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Cancel booking
  Future<bool> cancelBooking({
    required String bookingId,
    String? cancellationReason,
  }) async {
    try {
      _isLoading.value = true;
      final success = await _bookingService.cancelBooking(
        bookingId: bookingId,
        cancellationReason: cancellationReason,
      );
      
      if (success) {
        await loadBookingById(bookingId);
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to cancel booking';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Get upcoming bookings for salon
  Future<void> loadUpcomingSalonBookings(String salonId) async {
    try {
      _isLoading.value = true;
      final bookings = await _bookingService.getUpcomingSalonBookings(salonId);
      _salonBookings.assignAll(bookings);
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading upcoming bookings: $e';
      _isLoading.value = false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }
}
