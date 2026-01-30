import 'package:flutter/material.dart';
import 'package:myapp/widgets/map_location_picker_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';

class AddLocationScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onLocationAdded;

  const AddLocationScreen({
    super.key,
    required this.onLocationAdded,
  });

  @override
  State<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends State<AddLocationScreen> {
  String _selectedAddress = '';
  double? _latitude;
  double? _longitude;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
  }

  void _loadSavedLocation() {
    print('🔍 [AddLocationScreen] Loading saved location from controller');
    try {
      // Try to find existing controller, or create one if it doesn't exist
      SaloonSetupController controller;
      try {
        controller = Get.find<SaloonSetupController>();
      } catch (e) {
        controller = Get.put(SaloonSetupController());
      }
      if (controller.salonAddress != null && controller.salonAddress!.isNotEmpty) {
        setState(() {
          _selectedAddress = controller.salonAddress!;
          _latitude = controller.salonLatitude;
          _longitude = controller.salonLongitude;
        });
        print('✅ [AddLocationScreen] Loaded saved location:');
        print('   Address: $_selectedAddress');
        print('   Lat: $_latitude, Lng: $_longitude');
      } else {
        print('ℹ️ [AddLocationScreen] No saved location found');
      }
    } catch (e) {
      print('⚠️ [AddLocationScreen] Error loading saved location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Location',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Add from map button (only show if no location is saved)
              if (_selectedAddress.isEmpty)
                InkWell(
                  onTap: () {
                    print('=== ADD FROM MAP BUTTON CLICKED ===');
                    _showMapPicker();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Add from map',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 30),
              
              // Saved Address Section
              const Text(
                'Saved Address',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Address Card
              if (_selectedAddress.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.home_outlined,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Salon Location',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedAddress,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          TextButton(
                            onPressed: _deleteLocation,
                            child: const Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          TextButton(
                            onPressed: _editLocation,
                            child: const Text(
                              'Edit',
                              style: TextStyle(
                                color: Color(0xFF8B3A62),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              
              const Spacer(),
              
              // Confirm Button
              if (_selectedAddress.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_selectedAddress.isEmpty || _latitude == null || _longitude == null) {
                        Get.snackbar('Validation Error', 'Please select a location from the map first',
                            backgroundColor: Colors.red, colorText: Colors.white);
                        return;
                      }
                      
                      widget.onLocationAdded({
                        'address': _selectedAddress,
                        'latitude': _latitude,
                        'longitude': _longitude,
                      });
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B3A62),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Confirm Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showMapPicker() async {
    try {
      print('AddLocationScreen: Opening map picker...');
      
      // Show a loading indicator
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }
      
      // Small delay to ensure UI updates
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }
      
      // Navigate to map picker
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            print('AddLocationScreen: Building MapLocationPickerScreen...');
            return MapLocationPickerScreen(
              initialLocation: _latitude != null && _longitude != null
                  ? LatLng(_latitude!, _longitude!)
                  : null,
              initialAddress: _selectedAddress.isNotEmpty ? _selectedAddress : null,
            );
          },
        ),
      );

      print('AddLocationScreen: Map picker returned with result: $result');
      
      // Handle result from map picker
      if (result != null && mounted) {
        print('AddLocationScreen: Setting location - Lat: ${result['latitude']}, Lng: ${result['longitude']}, Address: ${result['address']}');
        setState(() {
          _latitude = result['latitude'];
          _longitude = result['longitude'];
          _selectedAddress = result['address'];
        });
      } else {
        print('AddLocationScreen: No result from map picker');
      }
    } catch (e, stackTrace) {
      print('AddLocationScreen: Error opening map: $e');
      print('AddLocationScreen: Stack trace: $stackTrace');
      // Show error if map fails to open
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening map: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _deleteLocation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Location'),
        content: const Text('Are you sure you want to delete this location?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedAddress = '';
                _latitude = null;
                _longitude = null;
              });
              
              // Also clear from controller
              try {
                final controller = Get.find<SaloonSetupController>();
                controller.setLocation('', null, null);
                print('✅ [AddLocationScreen] Location deleted from controller');
              } catch (e) {
                print('⚠️ [AddLocationScreen] Error clearing location from controller: $e');
              }
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Location deleted'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _editLocation() {
    print('=== EDIT LOCATION BUTTON CLICKED ===');
    _showMapPicker();
  }
}
