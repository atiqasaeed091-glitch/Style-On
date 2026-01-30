import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:myapp/services/salon/location_service.dart';

class MapLocationPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final String? initialAddress;

  const MapLocationPickerScreen({
    super.key,
    this.initialLocation,
    this.initialAddress,
  });

  @override
  State<MapLocationPickerScreen> createState() => _MapLocationPickerScreenState();
}

class _MapLocationPickerScreenState extends State<MapLocationPickerScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  String _selectedAddress = 'Loading...';
  bool _isLoadingLocation = true;
  bool _isSearching = false;
  bool _isUsingCurrentLocation = false;
  List<Map<String, dynamic>> _searchResults = [];

  @override
  void initState() {
    super.initState();
    print('MapLocationPickerScreen: initState called');
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    print('MapLocationPickerScreen: Initializing location...');
    if (widget.initialLocation != null) {
      print('MapLocationPickerScreen: Using initial location');
      setState(() {
        _selectedLocation = widget.initialLocation;
        _selectedAddress = widget.initialAddress ?? 'Selected Location';
        _isLoadingLocation = false;
      });
      // Move map after widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(_selectedLocation!, 15.0);
        }
      });
    } else {
      print('MapLocationPickerScreen: Getting current location...');
      await _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      print('MapLocationPickerScreen: Requesting current location...');
      final position = await _locationService.getCurrentLocation();
      
      if (position != null) {
        print('MapLocationPickerScreen: Got position: ${position.latitude}, ${position.longitude}');
        final location = LatLng(position.latitude, position.longitude);
        
        print('MapLocationPickerScreen: Fetching address...');
        final address = await _locationService.getAddressFromCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        print('MapLocationPickerScreen: Address: $address');
        
        setState(() {
          _currentLocation = location;
          _selectedLocation = location;
          _selectedAddress = address ?? 'Current Location';
          _isLoadingLocation = false;
          _isUsingCurrentLocation = true;
        });
        
        // Move map after widget is built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            print('MapLocationPickerScreen: Moving map to location');
            _mapController.move(location, 15.0);
          }
        });
      } else {
        print('MapLocationPickerScreen: No position received, using default');
        // Default to a fallback location if permission denied
        setState(() {
          _selectedLocation = LatLng(31.5204, 74.3587); // Lahore, Pakistan as default
          _selectedAddress = 'Default Location (Permission Required)';
          _isLoadingLocation = false;
        });
        
        // Move map after widget is built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _mapController.move(_selectedLocation!, 12.0);
          }
        });
      }
    } catch (e) {
      print('MapLocationPickerScreen: Error getting location: $e');
      setState(() {
        _selectedLocation = LatLng(31.5204, 74.3587);
        _selectedAddress = 'Error loading location';
        _isLoadingLocation = false;
      });
    }
  }

  void _useCurrentLocation() async {
    if (_currentLocation != null) {
      final address = await _locationService.getAddressFromCoordinates(
        latitude: _currentLocation!.latitude,
        longitude: _currentLocation!.longitude,
      );
      
      setState(() {
        _selectedLocation = _currentLocation;
        _selectedAddress = address ?? 'Current Location';
        _isUsingCurrentLocation = true;
      });
      
      _mapController.move(_currentLocation!, 15.0);
    } else {
      await _getCurrentLocation();
    }
  }

  Future<void> _onMapTap(TapPosition tapPosition, LatLng location) async {
    setState(() {
      _selectedLocation = location;
      _selectedAddress = 'Loading address...';
      _isUsingCurrentLocation = false;
    });

    final address = await _locationService.getAddressFromCoordinates(
      latitude: location.latitude,
      longitude: location.longitude,
    );

    setState(() {
      _selectedAddress = address ?? 'Unknown location';
    });
  }

  Future<void> _searchPlace(String query) async {
    print('MapLocationPickerScreen: Searching for: $query');
    
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final results = await _locationService.searchPlaces(query);
      print('MapLocationPickerScreen: Search results count: ${results.length}');

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      print('MapLocationPickerScreen: Search error: $e');
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
      }
    }
  }

  void _selectSearchResult(Map<String, dynamic> place) {
    final location = LatLng(place['latitude'], place['longitude']);
    
    setState(() {
      _selectedLocation = location;
      _selectedAddress = place['display_name'];
      _searchResults = [];
      _searchController.clear();
      _isUsingCurrentLocation = false;
    });

    _mapController.move(location, 15.0);
  }

  void _confirmLocation() async {
    if (_selectedLocation != null) {
      // Get full details before returning
      final details = await _locationService.getAddressDetails(
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
      );

      Navigator.pop(context, {
        'latitude': _selectedLocation!.latitude,
        'longitude': _selectedLocation!.longitude,
        'address': _selectedAddress,
        'city': details?['city'],
        'state': details?['state'],
        'country': details?['country'],
        'postal_code': details?['postal_code'],
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        backgroundColor: const Color(0xFFAD1457),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingLocation
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // Map
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLocation ?? LatLng(31.5204, 74.3587),
                    initialZoom: 15.0,
                    minZoom: 3.0,
                    maxZoom: 18.0,
                    onTap: _onMapTap,
                    // Enable all interactions for web
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                      enableMultiFingerGestureRace: true,
                      scrollWheelVelocity: 0.005,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.styleon.app',
                    ),
                    MarkerLayer(
                      markers: [
                        // Current location marker (blue dot)
                        if (_currentLocation != null && !_isUsingCurrentLocation)
                          Marker(
                            point: _currentLocation!,
                            width: 40,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Selected location marker (red pin)
                        if (_selectedLocation != null)
                          Marker(
                            point: _selectedLocation!,
                            width: 50,
                            height: 50,
                            child: Icon(
                              Icons.location_pin,
                              color: _isUsingCurrentLocation 
                                  ? Colors.blue 
                                  : const Color(0xFFAD1457),
                              size: 50,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                // Instruction Banner
                if (_currentLocation != null && _selectedLocation != null)
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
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
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Tap anywhere on the map to select a location',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Search Bar
                Positioned(
                  top: _currentLocation != null && _selectedLocation != null ? 76 : 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search for a place...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _isSearching
                                ? const Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  )
                                : _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchResults = []);
                                        },
                                      )
                                    : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                          ),
                          onChanged: (value) {
                            if (value.length > 2) {
                              _searchPlace(value);
                            }
                          },
                        ),
                      ),
                      
                      // Search Results
                      if (_searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          constraints: const BoxConstraints(maxHeight: 300),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final place = _searchResults[index];
                              return ListTile(
                                leading: const Icon(Icons.location_on),
                                title: Text(
                                  place['display_name'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () => _selectSearchResult(place),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                // Bottom Info Card
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Selected Location',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            if (_currentLocation != null && !_isUsingCurrentLocation)
                              TextButton.icon(
                                onPressed: _useCurrentLocation,
                                icon: const Icon(
                                  Icons.my_location,
                                  size: 18,
                                  color: Colors.blue,
                                ),
                                label: const Text(
                                  'Use Current',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _isUsingCurrentLocation 
                                  ? Icons.my_location 
                                  : Icons.location_on,
                              size: 20,
                              color: _isUsingCurrentLocation 
                                  ? Colors.blue 
                                  : const Color(0xFFAD1457),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedAddress,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (_isUsingCurrentLocation)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 28),
                            child: Text(
                              'Using your current location',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  side: const BorderSide(color: Color(0xFFAD1457)),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Color(0xFFAD1457),
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _confirmLocation,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFAD1457),
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 5,
                                ),
                                child: const Text(
                                  'Confirm',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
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

                // Current Location Button
                Positioned(
                  right: 16,
                  bottom: 180,
                  child: FloatingActionButton(
                    onPressed: _getCurrentLocation,
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.my_location, color: Color(0xFFAD1457)),
                  ),
                ),
              ],
            ),
    );
  }
}
