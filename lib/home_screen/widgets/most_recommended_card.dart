
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/home_controller.dart';
import '../../saloon_details_screen/saloon_details_screen.dart';

class MostRecommendedCard extends StatefulWidget {
  const MostRecommendedCard({super.key});

  @override
  State<MostRecommendedCard> createState() => _MostRecommendedCardState();
}

class _MostRecommendedCardState extends State<MostRecommendedCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (controller) {
        return Obx(() {
          if (controller.isLoadingRecommended.value) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 60.0),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF8B3A62),
                ),
              ),
            );
          }
          
          if (controller.topRecommendedSalons.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 40.0),
              child: Center(
                child: Text(
                  'No recommended salons found',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              SizedBox(
                height: 330,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: controller.topRecommendedSalons.length,
                  itemBuilder: (context, index) {
                    return _buildCarouselItem(controller.topRecommendedSalons[index]);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _buildPageIndicator(controller.topRecommendedSalons.length),
            ],
          );
        });
      },
    );
  }

  Widget _buildCarouselItem(Map<String, dynamic> salon) {
    final imagePath = salon['salon_image_url'] ?? 'assets/images/saloon-logo.png';
    final name = (salon['tagline'] != null && salon['tagline'].toString().isNotEmpty) 
        ? salon['tagline'] 
        : (salon['name'] ?? 'Unknown Salon');
    final location = salon['address'] ?? salon['city'] ?? 'Unknown Location';
    final rating = (salon['average_rating'] as num?)?.toDouble() ?? 0.0;
    final totalReviews = (salon['total_reviews'] as int?) ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                SaloonDetailsScreen(
                  salonId: salon['id'],
                  salonDetails: salon,
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              const begin = Offset(0.0, 1.0);
              const end = Offset.zero;
              const curve = Curves.easeInOut;
              final tween =
                  Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shadowColor: Colors.black.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: imagePath.startsWith('http')
                    ? Image.network(
                        imagePath,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.store,
                              size: 60,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Image.asset(
                        imagePath,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.store,
                              size: 60,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: Colors.grey.shade600, size: 16),
                      const SizedBox(width: 4.0),
                      Expanded(
                        child: Text(
                          location,
                          style:
                              TextStyle(color: Colors.grey.shade700, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4.0),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        '($totalReviews review${totalReviews != 1 ? 's' : ''})',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return Container(
          width: 8.0,
          height: 8.0,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index ? Colors.pink : Colors.grey[300],
          ),
        );
      }),
    );
  }
}
