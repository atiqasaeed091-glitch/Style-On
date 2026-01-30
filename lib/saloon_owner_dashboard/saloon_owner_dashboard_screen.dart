import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/dashboard_header.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/booking_summary_card.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/status_card.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/appointment_card.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_messages_screen.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_bookings_screen.dart';
import 'package:myapp/saloon_owner_dashboard/saloon_owner_profile_screen.dart';
import 'package:myapp/services/booking/booking_service.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/booking_details_dialog.dart';
import 'package:myapp/saloon_owner_dashboard/notifications_screen.dart';

class SaloonOwnerDashboardScreen extends StatefulWidget {
  const SaloonOwnerDashboardScreen({super.key});

  @override
  State<SaloonOwnerDashboardScreen> createState() =>
      _SaloonOwnerDashboardScreenState();
}

class _SaloonOwnerDashboardScreenState
    extends State<SaloonOwnerDashboardScreen> {
  int _currentNavIndex = 0;

  final List<Widget> _screens = [
    const _DashboardHomeView(),
    const SalonOwnerMessagesScreen(),
    const SaloonOwnerBookingsScreen(),
    const SaloonOwnerProfileScreen(),
  ];

  Future<bool> _onWillPop() async {
    return await showDialog(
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
                  color: Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.exit_to_app_outlined,
                  size: 48,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text(
                'Exit App',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              // Message
              Text(
                'Do you want to quit the app?',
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
                      onPressed: () => Navigator.of(context).pop(false),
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
                      onPressed: () {
                        SystemNavigator.pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Yes, Exit',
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
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: _screens[_currentNavIndex],
        bottomNavigationBar: DashboardBottomNav(
          currentIndex: _currentNavIndex,
          onTap: (index) {
            setState(() {
              _currentNavIndex = index;
            });
          },
        ),
      ),
    );
  }
}

class _DashboardHomeView extends StatefulWidget {
  const _DashboardHomeView();

  @override
  State<_DashboardHomeView> createState() => _DashboardHomeViewState();
}

class _DashboardHomeViewState extends State<_DashboardHomeView> {
  final BookingService _bookingService = BookingService();
  final SalonService _salonService = SalonService();
  final UserService _userService = UserService();
  
  bool _isLoading = true;
  int _todayPendingCount = 0;
  int _todayCompletedCount = 0;
  int _todayCancelledCount = 0;
  List<BookingModel> _upcomingBookings = [];
  String _salonName = 'XYZ Salon';
  String _salonLocation = 'Detecting location...';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _getCurrentLocation();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final userId = _userService.currentUserId;
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Get salon
      final salon = await _salonService.getSalonByOwnerId(userId);
      if (salon == null) {
        setState(() => _isLoading = false);
        return;
      }

      _salonName = salon.tagline ?? salon.name;
      // Note: _salonLocation is set by GPS in _getCurrentLocation(), not from salon data

      // Fetch all bookings
      final allBookings = await _bookingService.getSalonBookings(salon.id);

      // Calculate today's date
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      int pendingCount = 0;
      int completedCount = 0;
      int cancelledCount = 0;
      List<BookingModel> upcoming = [];

      for (var booking in allBookings) {
        final bookingDate = DateTime(
          booking.bookingDate.year,
          booking.bookingDate.month,
          booking.bookingDate.day,
        );

        final isToday = bookingDate.isAtSameMomentAs(today);
        final isFuture = bookingDate.isAfter(today) || 
                         (isToday && booking.status != 'completed' && booking.status != 'cancelled');

        // For cancelled bookings, check if they were cancelled today
        if (booking.status == 'cancelled' && booking.cancelledAt != null) {
          final cancelledDate = DateTime(
            booking.cancelledAt!.year,
            booking.cancelledAt!.month,
            booking.cancelledAt!.day,
          );
          
          if (cancelledDate.isAtSameMomentAs(today)) {
            cancelledCount++;
          }
        }

        if (isToday) {
          if (booking.status == 'completed') {
            completedCount++;
          } else if (booking.status != 'cancelled') {
            // Pending, confirmed, in_progress
            pendingCount++;
          }
        }

        // Add to upcoming if it's in the future or today and not completed/cancelled
        if (isFuture && booking.status != 'cancelled') {
          upcoming.add(booking);
        }
      }

      // Sort upcoming by date and time
      upcoming.sort((a, b) {
        final dateCompare = a.bookingDate.compareTo(b.bookingDate);
        if (dateCompare != 0) return dateCompare;
        return a.bookingTime.compareTo(b.bookingTime);
      });

      if (mounted) {
        setState(() {
          _todayPendingCount = pendingCount;
          _todayCompletedCount = completedCount;
          _todayCancelledCount = cancelledCount;
          _upcomingBookings = upcoming.take(10).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading dashboard data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      print('🌍 [Location] Requesting location permissions...');
      
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('⚠️ [Location] Location services are disabled');
        if (mounted) {
          setState(() => _salonLocation = 'Location disabled');
        }
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        print('🔐 [Location] Requesting location permission...');
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('❌ [Location] Location permission denied');
          if (mounted) {
            setState(() => _salonLocation = 'Permission denied');
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('❌ [Location] Location permission denied forever');
        if (mounted) {
          setState(() => _salonLocation = 'Permission denied');
        }
        return;
      }

      // Get current position
      print('📍 [Location] Getting current position...');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      
      print('✅ [Location] Position: ${position.latitude}, ${position.longitude}');

      // Get city name from coordinates using reverse geocoding
      print('🏙️ [Location] Getting city name...');
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final city = placemark.locality ?? placemark.subAdministrativeArea ?? placemark.administrativeArea;
        
        print('✅ [Location] City: $city');
        
        if (mounted) {
          setState(() {
            _salonLocation = city ?? 'Unknown location';
          });
        }
      } else {
        print('⚠️ [Location] No placemarks found');
        if (mounted) {
          setState(() => _salonLocation = 'Unknown location');
        }
      }
    } catch (e) {
      print('❌ [Location] Error getting location: $e');
      if (mounted) {
        setState(() => _salonLocation = 'Location unavailable');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar color to match gradient
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // White icons
        statusBarBrightness: Brightness.dark, // For iOS
      ),
    );
    
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: Column(
        children: [
          // Stack for Header + Overlapping Cards
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Gradient Header Background
              Container(
                padding: const EdgeInsets.only(bottom: 80), // Space for content above cards
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB8296D), Color(0xFF8B3A62)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: DashboardHeader(
                          greeting: 'Good Morning',
                          salonName: _salonName,
                          location: _salonLocation,
                          onLocationTap: _getCurrentLocation,
                          onNotificationTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Sell Your Services and Grow\nwith StyleOn',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              
              // Overlapping Stats Cards
              Positioned(
                bottom: -50,
                left: 20,
                right: 20,
                child: _isLoading
                    ? Container(
                        height: 100,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(color: Color(0xFFB8296D)),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Today\nCompleted',
                              _todayCompletedCount,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Today\nPending',
                              _todayPendingCount,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Today Total\nBooking',
                              _todayCompletedCount + _todayPendingCount,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          
          // Spacer for the overlapping part
          const SizedBox(height: 60),
          
          // Upcoming Appointments Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Text(
                    'Upcoming Appointments',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _upcomingBookings.isEmpty
                          ? const Center(
                              child: Text(
                                'No upcoming appointments',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _upcomingBookings.length,
                              itemBuilder: (context, index) {
                                final booking = _upcomingBookings[index];
                                
                                // Calculate time remaining
                                String timeText = '';
                                try {
                                  final timeParts = booking.bookingTime.split(':');
                                  final bookingDateTime = DateTime(
                                    booking.bookingDate.year,
                                    booking.bookingDate.month,
                                    booking.bookingDate.day,
                                    int.parse(timeParts[0]),
                                    int.parse(timeParts[1]),
                                  );
                                  
                                  final now = DateTime.now();
                                  final difference = bookingDateTime.difference(now);
                                  
                                  if (difference.inDays > 0) {
                                    timeText = 'In ${difference.inDays} day${difference.inDays > 1 ? 's' : ''}';
                                  } else if (difference.inHours > 0) {
                                    final mins = difference.inMinutes.remainder(60);
                                    if (mins > 0) {
                                      timeText = 'In ${difference.inHours}h ${mins}m';
                                    } else {
                                      timeText = 'In ${difference.inHours} hour${difference.inHours > 1 ? 's' : ''}';
                                    }
                                  } else if (difference.inMinutes > 0) {
                                    timeText = 'In ${difference.inMinutes} mins';
                                  } else if (difference.inMinutes > -30) {
                                    timeText = 'Now';
                                  } else {
                                    timeText = 'Ongoing';
                                  }
                                } catch (e) {
                                  timeText = 'Upcoming';
                                }
                                
                                // Get service names from booking services
                                String serviceText = '';
                                if (booking.services != null && booking.services!.isNotEmpty) {
                                  serviceText = booking.services!
                                      .map((s) => '${s.serviceName}${s.quantity > 1 ? ' x ${s.quantity}' : ''}')
                                      .join(', ');
                                } else {
                                  serviceText = booking.serviceType == 'at_home' ? 'Home Service' : 'In Salon Service';
                                }
                                
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: AppointmentCard(
                                    name: booking.customerName ?? 'Unknown Customer',
                                    location: booking.customerAddress ?? 'In Salon',
                                    distance: booking.distanceKm != null 
                                        ? '${booking.distanceKm!.toStringAsFixed(1)} Kms'
                                        : '',
                                    service: serviceText,
                                    date: '${booking.bookingDate.day} ${_getMonthName(booking.bookingDate.month)} ${booking.bookingDate.year}',
                                    price: 'RS ${booking.totalAmount}',
                                    time: timeText,
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => BookingDetailsDialog(
                                          booking: booking,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            count.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}
