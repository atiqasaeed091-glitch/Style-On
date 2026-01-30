import 'package:flutter/material.dart';
import 'package:myapp/models/booking.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/booking_tabs_widget.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/today_sub_tabs.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/upcoming_filter_tabs.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_booking_card.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/empty_bookings_view.dart';
import 'package:myapp/services/booking/booking_service.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/review/review_service.dart';
import 'package:myapp/location_screen/location_screen.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/booking_details_dialog.dart';

class SaloonOwnerBookingsScreen extends StatefulWidget {
  const SaloonOwnerBookingsScreen({super.key});

  @override
  State<SaloonOwnerBookingsScreen> createState() => _SaloonOwnerBookingsScreenState();
}

class _SaloonOwnerBookingsScreenState extends State<SaloonOwnerBookingsScreen> {
  int _selectedTab = 1; // Default to 'Upcoming'
  int _selectedTodaySubTab = 0; // Default to 'Completed' in Today tab
  int _upcomingFilter = 2; // Default to 'All' (0=Today, 1=Tomorrow, 2=All)
  
  final BookingService _bookingService = BookingService();
  final SalonService _salonService = SalonService();
  final UserService _userService = UserService();
  final ReviewService _reviewService = ReviewService();
  
  bool _isLoading = true;
  String? _salonId;

  // Real data lists
  List<Booking> _upcomingBookings = [];
  List<Booking> _pastBookings = [];
  List<Booking> _completedBookings = []; // All completed bookings
  List<Booking> _todayCanceledBookings = [];
  List<Booking> _allCancelledBookings = []; // New list for all cancelled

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
      final userId = _userService.currentUserId;
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Get salon ID
      final salon = await _salonService.getSalonByOwnerId(userId);
      if (salon == null) {
        setState(() => _isLoading = false);
        return;
      }
      _salonId = salon.id;

      // Fetch all bookings for the salon
      final allBookings = await _bookingService.getSalonBookings(salon.id);
      
      // Process bookings
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      List<Booking> upcoming = [];
      List<Booking> past = [];
      List<Booking> completed = []; // All completed bookings
      List<Booking> canceledToday = [];
      List<Booking> allCancelled = [];

      for (var model in allBookings) {
        // Fetch details to get services
        final details = await _bookingService.getBookingDetails(model.id);
        if (details == null) continue;
        
        final bookingModel = details['booking'] as BookingModel;
        final servicesList = (details['services'] as List<BookingServiceModel>)
            .map((s) => '${s.serviceName} x ${s.quantity}')
            .toList();

        // Fetch customer name if not available from join (RLS issue)
        String customerName = bookingModel.customerName ?? 'Unknown Customer';
        if (customerName == 'Unknown Customer') {
          try {
            final userProfile = await _userService.getUserProfile(bookingModel.customerId);
            if (userProfile != null && userProfile.name != null) {
              customerName = userProfile.name!;
            }
          } catch (e) {
            print('Error fetching customer profile: $e');
          }
        }

        // Calculate estimated time
        String estimatedTime = '';
        final bookingDate = DateTime(
          bookingModel.bookingDate.year,
          bookingModel.bookingDate.month,
          bookingModel.bookingDate.day,
        );
        
        if (bookingModel.status == 'pending' || 
            bookingModel.status == 'confirmed' || 
            bookingModel.status == 'in_progress') {
              
            final difference = bookingDate.difference(today).inDays;
            if (difference == 0) {
              // Today - calculate hours and minutes remaining
              try {
                // Parse booking time (format: "HH:mm:ss")
                final timeParts = bookingModel.bookingTime.split(':');
                final bookingHour = int.parse(timeParts[0]);
                final bookingMinute = int.parse(timeParts[1]);
                
                final bookingDateTime = DateTime(
                  bookingModel.bookingDate.year,
                  bookingModel.bookingDate.month,
                  bookingModel.bookingDate.day,
                  bookingHour,
                  bookingMinute,
                );
                
                final timeRemaining = bookingDateTime.difference(now);
                
                if (timeRemaining.isNegative) {
                  estimatedTime = 'Now';
                } else {
                  final hoursRemaining = timeRemaining.inHours;
                  final minutesRemaining = timeRemaining.inMinutes.remainder(60);
                  
                  if (hoursRemaining > 0) {
                    estimatedTime = 'In ${hoursRemaining}h ${minutesRemaining}m';
                  } else if (minutesRemaining > 0) {
                    estimatedTime = 'In ${minutesRemaining}m';
                  } else {
                    estimatedTime = 'Now';
                  }
                }
              } catch (e) {
                estimatedTime = 'Today';
              }
            } else if (difference == 1) {
              estimatedTime = 'Tomorrow';
            } else if (difference > 1) {
              estimatedTime = 'In $difference days';
            }
        }

        final booking = Booking(
          id: bookingModel.id,
          salonName: customerName, // Use the fetched customer name
          location: bookingModel.serviceType == 'at_home' 
              ? (bookingModel.customerAddress ?? 'In Home')
              : 'In Salon',
          distance: bookingModel.distanceKm ?? 0.0,
          services: servicesList,
          date: bookingModel.bookingDate,
          bookingTime: bookingModel.bookingTime,
          price: bookingModel.totalAmount,
          serviceType: bookingModel.serviceType == 'at_home' ? 'AT HOME' : 'IN SALON',
          estimatedTime: estimatedTime,
          status: _mapStatus(bookingModel.status),
          cancellationReason: bookingModel.cancellationReason,
          cancelledByLabel: bookingModel.cancelledBy == userId ? 'You' : 'Customer',
          salonLatitude: salon.latitude,
          salonLongitude: salon.longitude,
          customerLatitude: bookingModel.customerLatitude,
          customerLongitude: bookingModel.customerLongitude,
        );

        // Categorize
        final isToday = bookingDate.isAtSameMomentAs(today);
        
        if (bookingModel.status == 'cancelled') {
          allCancelled.add(booking);
          if (isToday) {
            canceledToday.add(booking);
          }
        } else if (bookingModel.status == 'completed') {
          // Check if this completed booking has a review
          final review = await _reviewService.getReviewForBooking(booking.id);
          
          if (review != null) {
            // Add review data to booking and move to past section
            final bookingWithReview = booking.copyWith(
              reviewRating: review.rating,
              reviewComment: review.comment,
            );
            past.add(bookingWithReview);
          } else {
            // Keep in completed section if no review yet
            completed.add(booking);
          }
        } else if (bookingDate.isBefore(today)) {
           past.add(booking);
        } else {
           upcoming.add(booking);
        }
      }

      if (mounted) {
        setState(() {
          _upcomingBookings = upcoming;
          _pastBookings = past;
          _completedBookings = completed;
          _todayCanceledBookings = canceledToday;
          _allCancelledBookings = allCancelled;
          _isLoading = false;
        });
      }

    } catch (e) {
      print('Error loading salon bookings: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  BookingStatus _mapStatus(String status) {
    switch (status) {
      case 'cancelled': return BookingStatus.cancelled;
      case 'completed': return BookingStatus.completed;
      case 'pending':
      case 'confirmed':
      case 'in_progress': return BookingStatus.upcoming;
      default: return BookingStatus.past;
    }
  }

  List<Booking> get _currentBookings {
    if (_selectedTab == 0) {
      return _pastBookings;
    } else if (_selectedTab == 1) {
      // Upcoming tab - filter based on selected filter
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      
      List<Booking> filteredBookings;
      
      if (_upcomingFilter == 0) {
        // Today only
        filteredBookings = _upcomingBookings.where((booking) {
          final bookingDate = DateTime(
            booking.date.year,
            booking.date.month,
            booking.date.day,
          );
          return bookingDate.isAtSameMomentAs(today);
        }).toList();
      } else if (_upcomingFilter == 1) {
        // Tomorrow only
        filteredBookings = _upcomingBookings.where((booking) {
          final bookingDate = DateTime(
            booking.date.year,
            booking.date.month,
            booking.date.day,
          );
          return bookingDate.isAtSameMomentAs(tomorrow);
        }).toList();
      } else {
        // All upcoming
        filteredBookings = List.from(_upcomingBookings);
      }
      
      // Sort by date and time (earliest first)
      filteredBookings.sort((a, b) {
        // First compare dates
        final dateCompare = a.date.compareTo(b.date);
        if (dateCompare != 0) return dateCompare;
        
        // If same date, compare times
        if (a.bookingTime != null && b.bookingTime != null) {
          return a.bookingTime!.compareTo(b.bookingTime!);
        }
        
        return 0;
      });
      
      return filteredBookings;
    } else if (_selectedTab == 2) {
      // Completed tab - show all completed bookings
      return _completedBookings;
    } else {
      return _allCancelledBookings;
    }
  }

  String get _emptyMessage {
    if (_selectedTab == 0) {
      return 'No past bookings';
    } else if (_selectedTab == 1) {
      return 'No upcoming bookings';
    } else if (_selectedTab == 2) {
      return 'No completed bookings';
    } else {
      return 'No cancelled bookings';
    }
  }

  Future<void> _markAsCompleted(Booking booking) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text(
                'Complete Booking',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              // Message
              Text(
                'Did you complete the order?',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'No',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Yes, Completed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final success = await _bookingService.completeBooking(booking.id);
      if (success) {
        await _loadBookings();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking marked as completed'),
              duration: Duration(seconds: 2),
              backgroundColor: Color(0xFF8B3A62),
            ),
          );
        }
      }
    } catch (e) {
      print('Error completing booking: $e');
    }
  }

  Future<void> _cancelBooking(Booking booking) async {
    final TextEditingController reasonController = TextEditingController();
    
    // Show bottom sheet dialog
    final shouldCancel = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Cancel Booking',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Please tell us why you want to cancel this booking',
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter cancellation reason...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF8B3A62), width: 2),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Keep Booking',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (reasonController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a cancellation reason'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          Navigator.pop(context, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel Booking',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );

    if (shouldCancel != true) {
      reasonController.dispose();
      return;
    }

    try {
      final success = await _bookingService.cancelBooking(
        bookingId: booking.id,
        cancellationReason: reasonController.text.trim(),
      );
      
      reasonController.dispose();
      
      if (success) {
        await _loadBookings();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking canceled'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error cancelling booking: $e');
      reasonController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          const SizedBox(height: 60),
          BookingTabsWidget(
            selectedTab: _selectedTab,
            onTabSelected: (index) {
              setState(() {
                _selectedTab = index;
              });
            },
            tabs: const ['Past', 'Upcoming', 'Completed', 'Cancelled'],
          ),
          
          // Show filter tabs when Upcoming tab is selected
          if (_selectedTab == 1)
            UpcomingFilterTabs(
              selectedFilter: _upcomingFilter,
              onFilterSelected: (index) {
                setState(() {
                  _upcomingFilter = index;
                });
              },
            ),
          
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B3A62)))
                : _currentBookings.isEmpty
                    ? EmptyBookingsView(message: _emptyMessage)
                    : ListView.builder(
                        itemCount: _currentBookings.length,
                        itemBuilder: (context, index) {
                      final booking = _currentBookings[index];
                      
                      // Determine which buttons to show
                      bool showMarkCompleted = false;
                      bool showCancelButton = false;
                      
                      if (_selectedTab == 1) {
                        // Upcoming tab - show both buttons
                        showMarkCompleted = true;
                        showCancelButton = true;
                      }
                      // Completed tab (index 2) - no buttons needed
                      // Cancelled tab (index 3) - no buttons needed
                      
                      return OwnerBookingCard(
                        booking: booking,
                        showMarkCompleted: showMarkCompleted,
                        showCancelButton: showCancelButton,
                        onMarkCompleted: showMarkCompleted 
                            ? () => _markAsCompleted(booking)
                            : null,
                        onCancel: showCancelButton
                            ? () => _cancelBooking(booking)
                            : null,
                        onTap: () async {
                          // Fetch full booking details and show dialog
                          try {
                            final details = await _bookingService.getBookingDetails(booking.id);
                            if (details != null && context.mounted) {
                              final bookingModel = details['booking'] as BookingModel;
                              showDialog(
                                context: context,
                                builder: (context) => BookingDetailsDialog(
                                  booking: bookingModel,
                                ),
                              );
                            }
                          } catch (e) {
                            print('Error fetching booking details: $e');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to load booking details'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        onLocationTap: booking.serviceType == 'AT HOME'
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LocationScreen(
                                      booking: booking,
                                    ),
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
