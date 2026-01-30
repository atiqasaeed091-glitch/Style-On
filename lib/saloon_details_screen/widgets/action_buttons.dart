
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/chat_screen/chat_screen.dart';
import 'package:myapp/location_screen/location_screen.dart';
import 'package:myapp/models/booking.dart';

class ActionButtons extends StatelessWidget {
  final Map<String, dynamic>? salonDetails;
  
  const ActionButtons({
    super.key,
    this.salonDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: const LinearGradient(
            colors: [Color(0xFF6D214F), Color(0xFFB33771)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  if (salonDetails != null) {
                    Get.to(
                      () => ChatScreen(
                        salonId: salonDetails!['id'] ?? '',
                        salonName: salonDetails!['tagline'] ?? salonDetails!['name'] ?? 'Salon',
                        salonImageUrl: salonDetails!['salon_image_url'],
                      ),
                      transition: Transition.rightToLeft,
                      duration: const Duration(milliseconds: 300),
                    );
                  }
                },
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, color: Colors.white),
                    SizedBox(height: 4),
                    Text('message', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            const VerticalDivider(color: Colors.white24, indent: 20, endIndent: 20, thickness: 1),
            Expanded(
              child: InkWell(
                onTap: () {
                  if (salonDetails != null) {
                    // Create a temporary booking object for the location screen
                    final tempBooking = Booking(
                      id: 'temp',
                      salonName: salonDetails!['tagline'] ?? salonDetails!['name'] ?? 'Unknown Salon',
                      location: salonDetails!['address'] ?? 'Unknown Location',
                      distance: 0.0,
                      services: [],
                      date: DateTime.now(),
                      price: 0,
                      serviceType: 'IN SALON',
                      estimatedTime: '',
                      status: BookingStatus.upcoming,
                      salonLatitude: salonDetails!['latitude'] != null 
                          ? double.tryParse(salonDetails!['latitude'].toString())
                          : null,
                      salonLongitude: salonDetails!['longitude'] != null
                          ? double.tryParse(salonDetails!['longitude'].toString())
                          : null,
                    );
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LocationScreen(booking: tempBooking),
                      ),
                    );
                  }
                },
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on_outlined, color: Colors.white),
                    SizedBox(height: 4),
                    Text('location', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
