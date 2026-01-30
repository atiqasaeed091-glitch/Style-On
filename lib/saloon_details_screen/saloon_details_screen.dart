
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/providers/cart_provider.dart';
import 'package:myapp/saloon_details_screen/widgets/about_section.dart';
import 'package:myapp/saloon_details_screen/widgets/action_buttons.dart';
import 'package:myapp/saloon_details_screen/widgets/bottom_price_bar.dart';
import 'package:myapp/saloon_details_screen/widgets/packages_section.dart';
import 'package:myapp/saloon_details_screen/widgets/reviews_section.dart';
import 'package:myapp/saloon_details_screen/widgets/saloon_header.dart';
import 'package:myapp/saloon_details_screen/widgets/services_section.dart';
import 'package:myapp/saloon_details_screen/widgets/tab_buttons.dart';

import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/models/salon_model.dart';
import 'package:myapp/services/salon/salon_services_management_service.dart';
import 'package:myapp/services/review/review_service.dart';

class SaloonDetailsScreen extends StatefulWidget {
  final String salonId;
  final Map<String, dynamic>? salonDetails;

  const SaloonDetailsScreen({
    super.key, 
    required this.salonId,
    this.salonDetails,
  });

  @override
  _SaloonDetailsScreenState createState() => _SaloonDetailsScreenState();
}

class _SaloonDetailsScreenState extends State<SaloonDetailsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  int _selectedTabIndex = 0;
  final SalonService _salonService = SalonService();
  final ReviewService _reviewService = ReviewService();
  Map<String, dynamic>? _fullSalonDetails;
  List<Map<String, dynamic>> _workingHours = [];
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _packages = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _fullSalonDetails = widget.salonDetails;
    _fetchFullDetails();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.forward();
  }

  Future<void> _fetchFullDetails() async {
    if (widget.salonId == 'dummy_id') return;

    try {
      print('🔍 Fetching details for salon: ${widget.salonId}');
      
      final salon = await _salonService.getSalonById(widget.salonId);
      print('✅ Salon fetched: ${salon?.name}');
      
      // Fetch actual reviews to get accurate count and rating
      final reviews = await _reviewService.getSalonReviews(widget.salonId);
      final actualReviewCount = reviews.length;
      final actualAverageRating = reviews.isEmpty 
          ? 0.0 
          : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
      
      print('📊 Stored Average Rating: ${salon?.averageRating}');
      print('📊 Stored Total Reviews: ${salon?.totalReviews}');
      print('📊 Actual Review Count from DB: $actualReviewCount');
      print('📊 Actual Average Rating from DB: ${actualAverageRating.toStringAsFixed(2)}');
      
      final hours = await _salonService.getWorkingHours(widget.salonId);
      print('⏰ Working hours fetched: ${hours.length} entries');
      print('⏰ Working hours data: $hours');
      
      final servicesManagement = SalonServicesManagementService();
      final services = await servicesManagement.getSalonServices(widget.salonId);
      print('🛠️ Services fetched: ${services.length} services');
      
      final packages = await servicesManagement.getSalonPackages(widget.salonId);
      print('📦 Packages fetched: ${packages.length} packages');

      if (salon != null && mounted) {
        setState(() {
          _fullSalonDetails = {
            ...(_fullSalonDetails ?? {}),
            'id': widget.salonId,
            'name': salon.name,
            'address': salon.address,
            'city': salon.city,
            'salon_image_url': salon.salonImageUrl,
            'tagline': salon.tagline,
            'description': salon.description,
            'average_rating': actualAverageRating,
            'review_count': actualReviewCount,
            'total_reviews': actualReviewCount,
            'latitude': salon.latitude,
            'longitude': salon.longitude,
          };
          _workingHours = hours;
          print('✅ Working hours set in state: ${_workingHours.length} entries');
          
          _services = services.map((s) => {
                'image': s.imageUrl ?? 'assets/images/barber1.jpeg',
                'name': s.name,
                'price': s.price.toDouble(),
                'duration': '${s.durationMinutes} mins',
              }).toList();
          _packages = packages.map((p) => {
                'image': p['image_url'] ?? 'assets/images/barber1.jpeg',
                'title': p['name'] ?? '',
                'price': (p['price'] as num?)?.toDouble() ?? 0.0,
                'duration': p['duration_minutes'] != null ? '${p['duration_minutes']} mins' : '90 mins',
              }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error fetching full salon details: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    // Clear cart when leaving salon details screen
    try {
      final cartController = Get.find<CartController>();
      cartController.cartItems.clear();
    } catch (e) {
      // CartController not found, ignore
    }
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SaloonHeader(salonDetails: _fullSalonDetails),
              const SizedBox(height: 20),
              ActionButtons(salonDetails: _fullSalonDetails),
              const SizedBox(height: 20),
              TabButtons(
                selectedIndex: _selectedTabIndex,
                onTabSelected: _onTabSelected,
              ),
              const SizedBox(height: 20),
              IndexedStack(
                index: _selectedTabIndex,
                children: [
                  AboutSection(
                    description: _fullSalonDetails?['description'] ?? '',
                    workingHours: _workingHours,
                  ),
                  ServicesSection(services: _services),
                  PackagesSection(packages: _packages),
                  ReviewsSection(salonId: widget.salonId),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        bottomNavigationBar: BottomPriceBar(salonId: widget.salonId),
      ),
    );
  }
}
