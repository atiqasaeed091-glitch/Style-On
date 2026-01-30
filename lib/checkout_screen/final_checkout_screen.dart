import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:myapp/providers/cart_provider.dart';
import 'package:myapp/services/booking/booking_service.dart';
import 'package:myapp/services/salon/location_service.dart';
import 'package:myapp/services/salon/salon_service.dart';

class FinalCheckoutScreen extends StatefulWidget {
  final String salonId;
  final String selectedDate;
  final String selectedTime;
  final String serviceType;

  const FinalCheckoutScreen({
    super.key,
    required this.salonId,
    required this.selectedDate,
    required this.selectedTime,
    required this.serviceType,
  });

  @override
  State<FinalCheckoutScreen> createState() => _FinalCheckoutScreenState();
}

class _FinalCheckoutScreenState extends State<FinalCheckoutScreen> with SingleTickerProviderStateMixin {
  String _selectedPaymentMethod = 'Cash';
  final BookingService _bookingService = BookingService();
  final LocationService _locationService = LocationService();
  final SalonService _salonService = SalonService();
  bool _isCreatingBooking = false;
  String _salonTagline = '';
  bool _isLoadingSalonInfo = true;

  @override
  void initState() {
    super.initState();
    _loadSalonInfo();
  }

  Future<void> _loadSalonInfo() async {
    try {
      final salon = await _salonService.getSalonById(widget.salonId);
      if (salon != null && mounted) {
        setState(() {
          _salonTagline = salon.tagline ?? salon.name;
          _isLoadingSalonInfo = false;
        });
      }
    } catch (e) {
      print('❌ Error loading salon info: $e');
      if (mounted) {
        setState(() => _isLoadingSalonInfo = false);
      }
    }
  }

  Future<void> _createBooking() async {
    if (_isCreatingBooking) return;

    setState(() => _isCreatingBooking = true);

    try {
      final CartController cartController = Get.find();
      final double itemTotal = cartController.totalPrice;
      final double taxRate = _selectedPaymentMethod == 'Cash' ? 0.15 : 0.05;
      final int taxPercentage = (taxRate * 100).toInt();
      final int taxAmount = (itemTotal * taxRate).round();
      final int totalAmount = (itemTotal + taxAmount).round();

      // Parse date from dd-MM-yy to DateTime
      final dateParts = widget.selectedDate.split('-');
      final bookingDate = DateTime(
        2000 + int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
      );

      // Parse time from 12-hour to 24-hour format
      final timeParts = widget.selectedTime.split(' ');
      final hourMin = timeParts[0].split(':');
      int hour = int.parse(hourMin[0]);
      final minute = hourMin[1];
      final period = timeParts[1].toUpperCase();

      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      final formattedTime = '${hour.toString().padLeft(2, '0')}:$minute:00';

      // Map service type
      final serviceType = widget.serviceType == 'In Home' ? 'at_home' : 'in_salon';

      // Prepare services list
      final services = cartController.cartItems.map((item) => {
        'service_id': null,
        'service_name': item.title,
        'price': item.price.round(),
        'quantity': 1,
      }).toList();

      // Get location data if service is at home
      String? customerAddress;
      double? customerLatitude;
      double? customerLongitude;
      double? distanceKm;

      if (serviceType == 'at_home') {
        print('📍 Getting customer location for home service...');
        
        // Get current location
        final position = await _locationService.getCurrentLocation();
        
        if (position != null) {
          customerLatitude = position.latitude;
          customerLongitude = position.longitude;
          
          print('   Customer Location: $customerLatitude, $customerLongitude');
          
          // Get address from coordinates
          final addressDetails = await _locationService.getAddressDetails(
            latitude: customerLatitude,
            longitude: customerLongitude,
          );
          
          if (addressDetails != null) {
            customerAddress = addressDetails['formatted_address'];
            print('   Customer Address: $customerAddress');
          }
          
          // Get salon location to calculate distance
          final salon = await _salonService.getSalonById(widget.salonId);
          if (salon != null && salon.latitude != null && salon.longitude != null) {
            distanceKm = _locationService.calculateDistance(
              lat1: salon.latitude!,
              lon1: salon.longitude!,
              lat2: customerLatitude,
              lon2: customerLongitude,
            );
            print('   Distance from salon: ${distanceKm.toStringAsFixed(2)} km');
          }
        } else {
          print('   ⚠️ Could not get customer location');
          // Show error but allow booking to continue
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not get your location. Booking will continue without location data.'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
      }

      print('📝 Creating booking with:');
      print('   Salon: ${widget.salonId}');
      print('   Date: $bookingDate');
      print('   Time: $formattedTime');
      print('   Type: $serviceType');
      print('   Services: ${services.length}');
      print('   Total: $totalAmount');
      if (serviceType == 'at_home') {
        print('   Customer Address: $customerAddress');
        print('   Distance: ${distanceKm?.toStringAsFixed(2)} km');
      }

      final result = await _bookingService.createBooking(
        salonId: widget.salonId,
        bookingDate: bookingDate,
        bookingTime: formattedTime,
        serviceType: serviceType,
        services: services,
        customerAddress: customerAddress,
        customerLatitude: customerLatitude,
        customerLongitude: customerLongitude,
        distanceKm: distanceKm,
        taxPercentage: taxPercentage,
        paymentMethod: _selectedPaymentMethod == 'Cash' ? 'cash' : 'card',
      );

      if (result['success'] == true) {
        print('✅ Booking created successfully!');
        if (mounted) {
          _showConfirmationAnimation(context);
        }
      } else {
        print('❌ Booking failed: ${result['message']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to create booking'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isCreatingBooking = false);
        }
      }
    } catch (e) {
      print('❌ Error creating booking: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isCreatingBooking = false);
      }
    }
  }

  void _showConfirmationAnimation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 80 * value,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: const Column(
                        children: [
                          Text(
                            'Thanks!',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Your booking has been confirmed',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    // Navigate to home screen after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      Navigator.of(context).pop(); // Close dialog
      // Clear cart after successful booking
      final CartController cartController = Get.find();
      cartController.cartItems.clear();
      // Navigate to home screen and remove all previous routes
      Get.offAll(
        () => const BottomNavBar(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    final double itemTotal = cartController.totalPrice;
    final double taxRate = _selectedPaymentMethod == 'Cash' ? 0.15 : 0.05; // 15% for cash, 5% for card
    final double tax = itemTotal * taxRate;
    final double totalAmount = itemTotal + tax;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Checkout',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _isLoadingSalonInfo
                  ? const SizedBox(
                      height: 32,
                      child: Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Color(0xFFC92C6D),
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    )
                  : Text(
                      _salonTagline,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
              const SizedBox(height: 30),
              
              // Service Type
              const Text(
                'Service Type',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.serviceType,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const Divider(height: 40),

              // Payment Method
              const Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPaymentMethod = 'Cash'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedPaymentMethod == 'Cash' ? const Color(0xFFC92C6D) : Colors.grey[300]!,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Radio<String>(
                                value: 'Cash',
                                groupValue: _selectedPaymentMethod,
                                onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
                                activeColor: const Color(0xFFC92C6D),
                              ),
                              Text(
                                'Cash',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedPaymentMethod == 'Cash' ? const Color(0xFFC92C6D) : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPaymentMethod = 'Credit Card'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedPaymentMethod == 'Credit Card' ? const Color(0xFFC92C6D) : Colors.grey[300]!,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Radio<String>(
                                value: 'Credit Card',
                                groupValue: _selectedPaymentMethod,
                                onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
                                activeColor: const Color(0xFFC92C6D),
                              ),
                              Text(
                                'Credit Card',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedPaymentMethod == 'Credit Card' ? const Color(0xFFC92C6D) : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Tax: ${(taxRate * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const Divider(height: 40),

              // Date & Time
              Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.black87),
                    const SizedBox(width: 15),
                    Text(
                      '${widget.selectedTime} , ${widget.selectedDate}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFC92C6D)),
                  ],
                ),
              ),
              const Divider(height: 40),

              // Service Items
              Obx(() {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartController.cartItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Rs ${item.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Rs ${item.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),

              const SizedBox(height: 20),

              // Item Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Item total',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'Rs ${itemTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Tax
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tax (${(taxRate * 100).toStringAsFixed(0)}%)',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'Rs ${tax.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Amount Payable
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Amount Payable',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Rs ${totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _isCreatingBooking ? null : () => _createBooking(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6D214F),
            disabledBackgroundColor: Colors.grey,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          child: _isCreatingBooking
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Confirm Booking',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}
