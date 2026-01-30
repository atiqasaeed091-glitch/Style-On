import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';

class HomeServiceAvailabilityScreen extends StatefulWidget {
  final Function(bool offersHomeService, int radiusKm) onHomeServiceSet;
  final bool? initialOffersHomeService;
  final int? initialRadiusKm;

  const HomeServiceAvailabilityScreen({
    super.key,
    required this.onHomeServiceSet,
    this.initialOffersHomeService,
    this.initialRadiusKm,
  });

  @override
  State<HomeServiceAvailabilityScreen> createState() =>
      _HomeServiceAvailabilityScreenState();
}

class _HomeServiceAvailabilityScreenState
    extends State<HomeServiceAvailabilityScreen> {
  bool? _providesHomeService;
  int _serviceRadius = 5; // Default 5 km
  bool _isSaving = false;
  
  @override
  void initState() {
    super.initState();
    // Load initial data if provided
    if (widget.initialOffersHomeService != null) {
      _providesHomeService = widget.initialOffersHomeService;
    }
    if (widget.initialRadiusKm != null) {
      _serviceRadius = widget.initialRadiusKm!;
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
          'Home Service',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _providesHomeService != null && !_isSaving
                ? () async {
                    setState(() {
                      _isSaving = true;
                    });
                    
                    try {
                      // Save to controller and database
                      // Try to find existing controller, or create one if it doesn't exist
                      SaloonSetupController controller;
                      try {
                        controller = Get.find<SaloonSetupController>();
                      } catch (e) {
                        controller = Get.put(SaloonSetupController());
                      }
                      controller.setHomeService(
                        _providesHomeService!,
                        _providesHomeService! ? _serviceRadius : 0,
                      );
                      final res = await controller.saveHomeServiceSettings();
                      
                      if (res['success'] == true) {
                        widget.onHomeServiceSet(
                          _providesHomeService!,
                          _providesHomeService! ? _serviceRadius : 0,
                        );
                        if (mounted) {
                          Navigator.pop(context, true);
                        }
                      } else {
                        if (mounted) {
                          setState(() {
                            _isSaving = false;
                          });
                          Get.snackbar('Error', res['message'] ?? 'Failed to save home service settings');
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(() {
                          _isSaving = false;
                        });
                        Get.snackbar('Error', 'An error occurred: $e');
                      }
                    }
                  }
                : null,
            child: _isSaving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
                    ),
                  )
                : Text(
                    'Save',
                    style: TextStyle(
                      color: _providesHomeService != null
                          ? const Color(0xFF8B3A62)
                          : Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Header
              const Text(
                'Home Service Availabilty',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Let Clients Know your services',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 60),

              // Question
              const Text(
                'Do you Provide Home Services?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 30),

              // Yes/No Options
              Row(
                children: [
                  // Yes Option
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _providesHomeService = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _providesHomeService == true
                                ? const Color(0xFF8B3A62)
                                : Colors.grey.shade300,
                            width: _providesHomeService == true ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: _providesHomeService == true
                              ? const Color(0xFF8B3A62).withOpacity(0.05)
                              : Colors.white,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _providesHomeService == true
                                      ? const Color(0xFF8B3A62)
                                      : Colors.grey.shade400,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                                color: _providesHomeService == true
                                    ? const Color(0xFF8B3A62)
                                    : Colors.white,
                              ),
                              child: _providesHomeService == true
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Yes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _providesHomeService == true
                                    ? const Color(0xFF8B3A62)
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),

                  // No Option
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _providesHomeService = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _providesHomeService == false
                                ? const Color(0xFF8B3A62)
                                : Colors.grey.shade300,
                            width: _providesHomeService == false ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: _providesHomeService == false
                              ? const Color(0xFF8B3A62).withOpacity(0.05)
                              : Colors.white,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _providesHomeService == false
                                      ? const Color(0xFF8B3A62)
                                      : Colors.grey.shade400,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                                color: _providesHomeService == false
                                    ? const Color(0xFF8B3A62)
                                    : Colors.white,
                              ),
                              child: _providesHomeService == false
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'No',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _providesHomeService == false
                                    ? const Color(0xFF8B3A62)
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
