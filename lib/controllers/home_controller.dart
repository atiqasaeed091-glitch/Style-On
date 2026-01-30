import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/review/review_service.dart';

class HomeController extends GetxController {
  final SalonService _salonService = SalonService();
  final UserService _userService = UserService();
  final ReviewService _reviewService = ReviewService();
  
  var nearbySalons = <Map<String, dynamic>>[].obs;
  var topRecommendedSalons = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  var isLoadingRecommended = true.obs;
  var userLocation = 'Locating...'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNearbySalons();
    fetchTopRecommendedSalons();
  }

  Future<void> fetchNearbySalons() async {
    try {
      isLoading.value = true;
      
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          isLoading.value = false;
          userLocation.value = 'Permission Denied';
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        isLoading.value = false;
        userLocation.value = 'Permission Denied';
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      // Get address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude
        );
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          // Try to get the most relevant locality/city name
          userLocation.value = place.locality ?? place.subLocality ?? place.administrativeArea ?? 'Unknown Location';
        }
      } catch (e) {
        print('Error getting address: $e');
        userLocation.value = 'Unknown Location';
      }

      // Fetch salons within 30km radius
      final salons = await _salonService.getNearbySalons(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusKm: 30,
      );

      // Get current user's salon (if they have one)
      final currentUserId = _userService.currentUserId;
      String? currentUserSalonId;
      
      if (currentUserId != null) {
        final userSalon = await _salonService.getSalonByOwnerId(currentUserId);
        currentUserSalonId = userSalon?.id;
      }

      // Filter out current user's own salon
      final filteredSalons = salons.where((salon) {
        return salon['id'] != currentUserSalonId;
      }).toList();

      // Fetch actual review counts for each salon
      for (var salon in filteredSalons) {
        try {
          final reviews = await _reviewService.getSalonReviews(salon['id']);
          final actualReviewCount = reviews.length;
          final actualAverageRating = reviews.isEmpty 
              ? 0.0 
              : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
          
          salon['total_reviews'] = actualReviewCount;
          salon['average_rating'] = actualAverageRating;
        } catch (e) {
          print('Error fetching reviews for salon ${salon['id']}: $e');
          salon['total_reviews'] = 0;
          salon['average_rating'] = 0.0;
        }
      }

      // Sort by rating (descending) and then by total reviews (descending)
      filteredSalons.sort((a, b) {
        final ratingA = (a['average_rating'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['average_rating'] as num?)?.toDouble() ?? 0.0;
        final reviewsA = (a['total_reviews'] as int?) ?? 0;
        final reviewsB = (b['total_reviews'] as int?) ?? 0;
        
        // First compare by rating
        final ratingComparison = ratingB.compareTo(ratingA);
        if (ratingComparison != 0) {
          return ratingComparison;
        }
        
        // If ratings are equal, compare by number of reviews
        return reviewsB.compareTo(reviewsA);
      });

      nearbySalons.assignAll(filteredSalons);
      
    } catch (e) {
      print('Error fetching nearby salons: $e');
      userLocation.value = 'Error';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchTopRecommendedSalons() async {
    try {
      isLoadingRecommended.value = true;
      
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          isLoadingRecommended.value = false;
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        isLoadingRecommended.value = false;
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      // Fetch salons within 50km radius
      final salons = await _salonService.getNearbySalons(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusKm: 50,
      );

      // Get current user's salon (if they have one)
      final currentUserId = _userService.currentUserId;
      String? currentUserSalonId;
      
      if (currentUserId != null) {
        final userSalon = await _salonService.getSalonByOwnerId(currentUserId);
        currentUserSalonId = userSalon?.id;
      }

      // Filter out current user's own salon
      final filteredSalons = salons.where((salon) {
        return salon['id'] != currentUserSalonId;
      }).toList();

      // Fetch actual review counts for each salon
      for (var salon in filteredSalons) {
        try {
          final reviews = await _reviewService.getSalonReviews(salon['id']);
          final actualReviewCount = reviews.length;
          final actualAverageRating = reviews.isEmpty 
              ? 0.0 
              : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
          
          salon['total_reviews'] = actualReviewCount;
          salon['average_rating'] = actualAverageRating;
        } catch (e) {
          print('Error fetching reviews for salon ${salon['id']}: $e');
          salon['total_reviews'] = 0;
          salon['average_rating'] = 0.0;
        }
      }

      // Sort by rating (descending) and then by total reviews (descending)
      filteredSalons.sort((a, b) {
        final ratingA = (a['average_rating'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['average_rating'] as num?)?.toDouble() ?? 0.0;
        final reviewsA = (a['total_reviews'] as int?) ?? 0;
        final reviewsB = (b['total_reviews'] as int?) ?? 0;
        
        // First compare by rating
        final ratingComparison = ratingB.compareTo(ratingA);
        if (ratingComparison != 0) {
          return ratingComparison;
        }
        
        // If ratings are equal, compare by number of reviews
        return reviewsB.compareTo(reviewsA);
      });

      // Take top 3
      topRecommendedSalons.assignAll(filteredSalons.take(3).toList());
      
    } catch (e) {
      print('Error fetching top recommended salons: $e');
    } finally {
      isLoadingRecommended.value = false;
    }
  }
}
