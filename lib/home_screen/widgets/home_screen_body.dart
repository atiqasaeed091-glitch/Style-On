
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/home_controller.dart';
import 'package:myapp/home_screen/widgets/barbershop_card.dart';
import 'package:myapp/home_screen/widgets/most_recommended_card.dart';
import 'package:myapp/home_screen/search_screen.dart';
import 'package:myapp/home_screen/camera_filter_screen.dart';

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            child: AbsorbPointer(
              child: SearchBar(
                hintText: 'Shop name or service',
                leading: const Icon(Icons.search, color: Colors.pink),
                backgroundColor: MaterialStateProperty.all(Colors.white),
                elevation: MaterialStateProperty.all(2),
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24.0),
          
          // Nearest Saloons with Try Hair Style badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Nearest Saloons',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CameraFilterScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB8296D), Color(0xFF8B3A62)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB8296D).withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.content_cut,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Try Hair Style',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          GetBuilder<HomeController>(
            init: HomeController(),
            builder: (controller) {
              return Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (controller.nearbySalons.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Center(child: Text('No salons found within 30km.')),
                  );
                }

                return Column(
                  children: controller.nearbySalons.map((salon) {
                    return BarbershopCard(
                      salonId: salon['id'],
                      name: (salon['tagline'] != null && salon['tagline'].toString().isNotEmpty) 
                          ? salon['tagline'] 
                          : (salon['name'] ?? 'Unknown Salon'),
                      location: salon['address'] ?? salon['city'] ?? 'Unknown Location',
                      rating: (salon['average_rating'] as num?)?.toDouble() ?? 0.0,
                      imagePath: salon['salon_image_url'] ?? 'assets/images/saloon-logo.png',
                      atHome: salon['offers_home_service'] ?? false,
                      salonDetails: salon,
                    );
                  }).toList(),
                );
              });
            }
          ),
          const SizedBox(height: 24.0),
          const Text('Most recommended', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8.0),
          const MostRecommendedCard(),
        ],
      ),
    );
  }
}
