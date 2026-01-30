import 'package:flutter/material.dart';
import 'package:myapp/bookings_screen/widgets/booking_tabs.dart';
import 'package:myapp/bookings_screen/widgets/booking_card.dart';
import 'package:myapp/bookings_screen/widgets/empty_bookings_view.dart';
import 'package:myapp/models/booking.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:myapp/services/booking/booking_service.dart';
import 'package:myapp/services/salon/location_service.dart';
import 'package:myapp/services/user/user_service.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _selectedTab = 1; // Default to 'Upcoming'
  final BookingService _bookingService = BookingService();
  final LocationService _locationService = LocationService();
  final UserService _userService = UserService();
  
  bool _isLoading = true;
  List<Booking> _allBookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get user's current location
      final userPosition = await _locationService.getCurrentLocation();
      
      // Get current user's bookings with salon details
      final bookingModels = await _bookingService.getCurrentUserBookingsWithDetails();
      
      // Convert BookingModel to Booking (UI model)
      final bookings = await Future.wait(
        bookingModels.map((bookingModel) async {
          // Fetch booking services
          final services = await _bookingService.getBookingServices(bookingModel.id);
          
          // Format services list
          final servicesList = services.map((s) {
            return '${s.serviceName} x ${s.quantity}';
          }).toList();

          // Determine booking status
          BookingStatus status;
          if (bookingModel.status == 'cancelled') {
            status = BookingStatus.cancelled; // Use cancelled status for cancelled bookings
          } else if (bookingModel.status == 'completed') {
            // Check if booking has been reviewed
            final hasReview = await _bookingService.hasReviewForBooking(bookingModel.id);
            if (hasReview) {
              // If reviewed, move to past
              status = BookingStatus.past;
            } else {
              // If not reviewed, keep in completed
              status = BookingStatus.completed;
            }
          } else if (bookingModel.status == 'pending' || 
                     bookingModel.status == 'confirmed' || 
                     bookingModel.status == 'in_progress') {
            // Check if booking is in the future
            final bookingDateTime = DateTime(
              bookingModel.bookingDate.year,
              bookingModel.bookingDate.month,
              bookingModel.bookingDate.day,
            );
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            
            if (bookingDateTime.isAfter(today) || bookingDateTime.isAtSameMomentAs(today)) {
              status = BookingStatus.upcoming;
            } else {
              status = BookingStatus.past;
            }
          } else {
            status = BookingStatus.past;
          }

          // Calculate estimated time for upcoming bookings
          String estimatedTime = '';
          if (status == BookingStatus.upcoming) {
            final bookingDateTime = DateTime(
              bookingModel.bookingDate.year,
              bookingModel.bookingDate.month,
              bookingModel.bookingDate.day,
            );
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final difference = bookingDateTime.difference(today).inDays;
            
            if (difference == 0) {
              estimatedTime = 'Today';
            } else if (difference == 1) {
              estimatedTime = 'Tomorrow';
            } else if (difference > 1) {
              estimatedTime = 'In $difference days';
            }
          }

          // Determine service type display
          String serviceTypeDisplay = '';
          if (bookingModel.serviceType == 'at_home') {
            serviceTypeDisplay = 'AT HOME';
          } else if (bookingModel.serviceType == 'in_salon') {
            serviceTypeDisplay = 'IN SALON';
          }

          // Determine location to display
          String location;
          if (bookingModel.serviceType == 'at_home') {
            // For at-home services, show customer address
            location = bookingModel.customerAddress ?? 'Unknown Location';
          } else {
            // For in-salon services, show salon address
            location = bookingModel.salonAddress ?? 'Unknown Location';
          }

          // Calculate distance from user's current location to salon
          double distance = 0.0;
          if (userPosition != null && 
              bookingModel.salonLatitude != null && 
              bookingModel.salonLongitude != null) {
            final calculatedDistance = _locationService.calculateDistance(
              lat1: userPosition.latitude,
              lon1: userPosition.longitude,
              lat2: bookingModel.salonLatitude!,
              lon2: bookingModel.salonLongitude!,
            );
            // Round to 1 decimal place
            distance = double.parse(calculatedDistance.toStringAsFixed(1));
          } else {
            // Fallback to stored distance if current location is not available
            final storedDistance = bookingModel.distanceKm ?? 0.0;
            distance = double.parse(storedDistance.toStringAsFixed(1));
          }

          // Determine who cancelled the booking
          String? cancelledByLabel;
          if (bookingModel.status == 'cancelled' && bookingModel.cancelledBy != null) {
            final currentUserId = _userService.currentUserId;
            if (bookingModel.cancelledBy == currentUserId) {
              cancelledByLabel = 'You';
            } else {
              cancelledByLabel = 'Salon';
            }
          }

          return Booking(
            id: bookingModel.id,
            salonId: bookingModel.salonId,
            salonName: bookingModel.salonName ?? 'Unknown Salon',
            location: location,
            distance: distance,
            services: servicesList,
            date: bookingModel.bookingDate,
            price: bookingModel.totalAmount,
            serviceType: serviceTypeDisplay,
            estimatedTime: estimatedTime,
            status: status,
            salonLatitude: bookingModel.salonLatitude,
            salonLongitude: bookingModel.salonLongitude,
            customerLatitude: bookingModel.customerLatitude,
            customerLongitude: bookingModel.customerLongitude,
            cancellationReason: bookingModel.cancellationReason,
            cancelledByLabel: cancelledByLabel,
          );
        }),
      );

      setState(() {
        _allBookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading bookings: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Booking> get _currentBookings {
    switch (_selectedTab) {
      case 0: // Past
        return _allBookings.where((b) => b.status == BookingStatus.past).toList();
      case 1: // Upcoming
        return _allBookings.where((b) => b.status == BookingStatus.upcoming).toList();
      case 2: // Completed
        return _allBookings.where((b) => b.status == BookingStatus.completed).toList();
      case 3: // Cancelled
        return _allBookings.where((b) => b.status == BookingStatus.cancelled).toList();
      default:
        return _allBookings.where((b) => b.status == BookingStatus.upcoming).toList();
    }
  }

  String get _emptyMessage {
    switch (_selectedTab) {
      case 0:
        return 'No past bookings';
      case 1:
        return 'No upcoming bookings';
      case 2:
        return 'No completed bookings';
      case 3:
        return 'No canceled bookings';
      default:
        return 'No bookings';
    }
  }

  void _moveBookingToPast(Booking booking) {
    // Refresh bookings after rating
    _loadBookings();
  }

  Future<void> _cancelBooking(Booking booking, String reason) async {
    try {
      final success = await _bookingService.cancelBooking(
        bookingId: booking.id,
        cancellationReason: reason,
      );

      if (success) {
        // Reload bookings to reflect the cancelled status
        await _loadBookings();
        
        // Switch to cancelled tab to show the cancelled booking
        setState(() {
          _selectedTab = 3; // Cancelled tab
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to cancel booking'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error cancelling booking: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error cancelling booking'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          const SizedBox(height: 60),
          BookingTabs(
            selectedTab: _selectedTab,
            onTabSelected: (index) {
              setState(() {
                _selectedTab = index;
              });
            },
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF8B3A62),
                    ),
                  )
                : _currentBookings.isEmpty
                    ? EmptyBookingsView(message: _emptyMessage)
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        color: const Color(0xFF8B3A62),
                        child: ListView.builder(
                          itemCount: _currentBookings.length,
                          itemBuilder: (context, index) {
                            return BookingCard(
                              booking: _currentBookings[index],
                              onRated: _selectedTab == 2 ? _moveBookingToPast : null,
                              onCancel: _selectedTab == 1 ? _cancelBooking : null,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
