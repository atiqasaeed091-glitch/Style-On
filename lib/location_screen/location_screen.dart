import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:myapp/models/booking.dart';
import 'package:myapp/services/salon/location_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationScreen extends StatefulWidget {
  final Booking booking;

  const LocationScreen({
    super.key,
    required this.booking,
  });

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();
  
  LatLng? _userLocation;
  LatLng? _destinationLocation;
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = true;
  String? _errorMessage;
  double _calculatedDistance = 0.0; // Add calculated distance

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Get user's current location
      final position = await _locationService.getCurrentLocation();
      
      if (position != null) {
        setState(() {
          _userLocation = LatLng(position.latitude, position.longitude);
        });

        // For in-salon bookings, set destination to salon location
        // For at-home bookings, destination is user's location (no route needed)
        if (widget.booking.serviceType == 'IN SALON') {
          // Use salon coordinates from booking
          if (widget.booking.salonLatitude != null && 
              widget.booking.salonLongitude != null) {
            setState(() {
              _destinationLocation = LatLng(
                widget.booking.salonLatitude!,
                widget.booking.salonLongitude!,
              );
              
              // Calculate distance
              _calculatedDistance = _locationService.calculateDistance(
                lat1: _userLocation!.latitude,
                lon1: _userLocation!.longitude,
                lat2: _destinationLocation!.latitude,
                lon2: _destinationLocation!.longitude,
              );
            });

            // Fetch route
            await _fetchRoute();
          } else {
            setState(() {
              _errorMessage = 'Salon location not available';
              _isLoadingRoute = false;
            });
          }
        } else {
          // For at-home service
          if (widget.booking.customerLatitude != null && 
              widget.booking.customerLongitude != null) {
            
            // Use salon location as start if available
            if (widget.booking.salonLatitude != null && 
                widget.booking.salonLongitude != null) {
              _userLocation = LatLng(
                widget.booking.salonLatitude!,
                widget.booking.salonLongitude!,
              );
            }

            setState(() {
              _destinationLocation = LatLng(
                widget.booking.customerLatitude!,
                widget.booking.customerLongitude!,
              );
              
              // Calculate distance
              _calculatedDistance = _locationService.calculateDistance(
                lat1: _userLocation!.latitude,
                lon1: _userLocation!.longitude,
                lat2: _destinationLocation!.latitude,
                lon2: _destinationLocation!.longitude,
              );
            });
            
            // Fetch route
            await _fetchRoute();
          } else {
            // Just show user location if no destination
            setState(() {
              _isLoadingRoute = false;
            });
          }
        }
      } else {
        setState(() {
          _errorMessage = 'Unable to get your location';
          _isLoadingRoute = false;
        });
      }
    } catch (e) {
      print('Error initializing map: $e');
      setState(() {
        _errorMessage = 'Error loading map';
        _isLoadingRoute = false;
      });
    }
  }

  Future<void> _fetchRoute() async {
    if (_userLocation == null || _destinationLocation == null) return;

    try {
      // Using OpenRouteService API for routing
      // You can also use OSRM (Open Source Routing Machine) which is free
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${_userLocation!.longitude},${_userLocation!.latitude};'
        '${_destinationLocation!.longitude},${_destinationLocation!.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final coordinates = data['routes'][0]['geometry']['coordinates'] as List;

        setState(() {
          _routePoints = coordinates.map((coord) {
            return LatLng(coord[1] as double, coord[0] as double);
          }).toList();
          _isLoadingRoute = false;
        });

        // Fit map to show entire route
        _fitMapToRoute();
      } else {
        print('Failed to fetch route: ${response.statusCode}');
        setState(() {
          _isLoadingRoute = false;
        });
      }
    } catch (e) {
      print('Error fetching route: $e');
      setState(() {
        _isLoadingRoute = false;
      });
    }
  }

  void _fitMapToRoute() {
    if (_routePoints.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(_routePoints);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          if (_userLocation != null)
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _userLocation!,
                initialZoom: 14.0,
                minZoom: 5.0,
                maxZoom: 18.0,
              ),
              children: [
                // OpenStreetMap Tile Layer
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.styleon.app',
                  maxZoom: 19,
                ),
                
                // Route Polyline (only for in-salon bookings)
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        strokeWidth: 4.0,
                        color: const Color(0xFF8B3A62),
                        borderStrokeWidth: 2.0,
                        borderColor: Colors.white,
                      ),
                    ],
                  ),
                
                // Markers
                MarkerLayer(
                  markers: [
                    // User location marker
                    if (_userLocation != null)
                      Marker(
                        point: _userLocation!,
                        width: 50,
                        height: 50,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    
                    // Destination marker (salon location for in-salon bookings)
                    if (_destinationLocation != null && widget.booking.serviceType == 'IN SALON')
                      Marker(
                        point: _destinationLocation!,
                        width: 50,
                        height: 50,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B3A62),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.store,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            )
          else
            Container(
              color: Colors.grey[200],
              child: Center(
                child: _errorMessage != null
                    ? Text(_errorMessage!)
                    : const CircularProgressIndicator(
                        color: Color(0xFF8B3A62),
                      ),
              ),
            ),
          
          // Loading overlay
          if (_isLoadingRoute && _userLocation != null)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: Color(0xFF8B3A62),
                        ),
                        SizedBox(height: 16),
                        Text('Loading route...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          
          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: 24,
                ),
              ),
            ),
          ),
          
          // Bottom sheet with booking details
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B3A62).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          widget.booking.serviceType == 'AT HOME'
                              ? Icons.home
                              : Icons.store,
                          color: const Color(0xFF8B3A62),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.booking.salonName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    widget.booking.location,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.directions_car,
                          color: Colors.grey[700],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_calculatedDistance.toStringAsFixed(1)} km away',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const Spacer(),
                        if (widget.booking.estimatedTime.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.booking.estimatedTime,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFE57373),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.booking.serviceType == 'AT HOME')
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Your service expert will arrive at ',
                            ),
                            TextSpan(
                              text: widget.booking.estimatedTime,
                              style: const TextStyle(
                                color: Color(0xFF8B3A62),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
