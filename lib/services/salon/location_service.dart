import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationService {
  // OpenStreetMap Nominatim API base URL
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  
  // User agent for API requests (required by Nominatim)
  static const String _userAgent = 'SalonBookingApp/1.0';

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  /// Check if location permission is granted
  Future<bool> hasLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled');
        return null;
      }

      // Check permission
      final hasPermission = await hasLocationPermission();
      if (!hasPermission) {
        final granted = await requestLocationPermission();
        if (!granted) {
          print('Location permission denied');
          return null;
        }
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return position;
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Calculate distance between two coordinates in kilometers
  /// Uses Haversine formula
  double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // Convert meters to km
  }

  /// Get formatted distance string
  String getFormattedDistance(double distanceKm) {
    if (distanceKm < 1) {
      final meters = (distanceKm * 1000).round();
      return '$meters m';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)} km';
    } else {
      return '${distanceKm.round()} km';
    }
  }

  /// Open location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Open app settings (for permission)
  Future<void> openAppSettings() async {
    await openAppSettings();
  }

  /// Get address from coordinates using OpenStreetMap Nominatim API (Reverse Geocoding)
  Future<String?> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final details = await getAddressDetails(latitude: latitude, longitude: longitude);
    return details?['formatted_address'];
  }

  /// Get detailed address components from coordinates
  Future<Map<String, dynamic>?> getAddressDetails({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$_nominatimBaseUrl/reverse?format=json&lat=$latitude&lon=$longitude&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': _userAgent},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Extract address components
        final address = data['address'];
        final displayName = data['display_name'];
        
        // Build formatted address
        List<String> addressParts = [];
        
        if (address['road'] != null) addressParts.add(address['road']);
        if (address['suburb'] != null) addressParts.add(address['suburb']);
        
        String? city = address['city'] ?? address['town'] ?? address['village'];
        if (city != null) addressParts.add(city);
        
        if (address['state'] != null) addressParts.add(address['state']);
        if (address['country'] != null) addressParts.add(address['country']);
        
        final formattedAddress = addressParts.isNotEmpty ? addressParts.join(', ') : displayName;

        return {
          'formatted_address': formattedAddress,
          'city': city,
          'state': address['state'],
          'country': address['country'],
          'postal_code': address['postcode'],
          'road': address['road'],
          'suburb': address['suburb'],
        };
      } else {
        print('Failed to get address: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in reverse geocoding: $e');
      return null;
    }
  }

  /// Get coordinates from address using OpenStreetMap Nominatim API (Geocoding)
  Future<Map<String, double>?> getCoordinatesFromAddress(String address) async {
    try {
      final url = Uri.parse(
        '$_nominatimBaseUrl/search?format=json&q=${Uri.encodeComponent(address)}&limit=1',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': _userAgent},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        if (data.isNotEmpty) {
          final location = data[0];
          return {
            'latitude': double.parse(location['lat']),
            'longitude': double.parse(location['lon']),
          };
        } else {
          print('No results found for address: $address');
          return null;
        }
      } else {
        print('Failed to geocode address: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in geocoding: $e');
      return null;
    }
  }

  /// Search places using OpenStreetMap Nominatim API
  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    try {
      print('LocationService: Searching for: $query');
      final url = Uri.parse(
        '$_nominatimBaseUrl/search?format=json&q=${Uri.encodeComponent(query)}&limit=5&addressdetails=1',
      );
      
      print('LocationService: Request URL: $url');

      final response = await http.get(
        url,
        headers: {'User-Agent': _userAgent},
      );

      print('LocationService: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('LocationService: Found ${data.length} results');
        
        final results = data.map((place) => {
          'display_name': place['display_name'],
          'latitude': double.parse(place['lat']),
          'longitude': double.parse(place['lon']),
          'address': place['address'],
          'type': place['type'],
        }).toList();
        
        return results;
      } else {
        print('Failed to search places: ${response.statusCode}');
        print('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error searching places: $e');
      return [];
    }
  }

  /// Check if location is within service area
  bool isWithinServiceArea({
    required double salonLat,
    required double salonLon,
    required double customerLat,
    required double customerLon,
    required double radiusKm,
  }) {
    final distance = calculateDistance(
      lat1: salonLat,
      lon1: salonLon,
      lat2: customerLat,
      lon2: customerLon,
    );
    
    return distance <= radiusKm;
  }
}
