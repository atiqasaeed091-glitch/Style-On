import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/saloon_setup_controller.dart';

class DayAvailability {
  TextEditingController startController = TextEditingController();
  TextEditingController endController = TextEditingController();
  bool isBreak = false;
  bool isHoliday = false;
}

class AvailabilityScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onAvailabilitySet;
  final Map<String, dynamic>? initialAvailability;

  const AvailabilityScreen({
    super.key,
    required this.onAvailabilitySet,
    this.initialAvailability,
  });

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  bool _isSaving = false;
  
  final Map<String, DayAvailability> _availability = {
    'Monday': DayAvailability(),
    'Tuesday': DayAvailability(),
    'Wednesday': DayAvailability(),
    'Thursday': DayAvailability(),
    'Friday': DayAvailability(),
    'Saturday': DayAvailability(),
    'Sunday': DayAvailability(),
  };
  
  @override
  void initState() {
    super.initState();
    print('\n⏰ [AvailabilityScreen] ========== SCREEN INIT START ==========');
    // Load initial availability if provided
    if (widget.initialAvailability != null) {
      print('   Loading initial availability data...');
      
      final days = widget.initialAvailability!['days'] as Map<String, dynamic>?;
      if (days != null) {
        print('   Loading data for ${days.length} days...');
        days.forEach((day, data) {
          if (_availability.containsKey(day)) {
            final startTime = data['start'] ?? '';
            final endTime = data['end'] ?? '';
            
            // If times are in 24-hour format from database
            if (startTime.isNotEmpty && endTime.isNotEmpty) {
              // Convert 24-hour format to 12-hour for display
              try {
                // Parse the time (format: HH:mm:ss or HH:mm)
                final startParts = startTime.split(':');
                final endParts = endTime.split(':');
                
                if (startParts.length >= 2 && endParts.length >= 2) {
                  final startHour = int.parse(startParts[0]);
                  final startMinute = int.parse(startParts[1]);
                  final endHour = int.parse(endParts[0]);
                  final endMinute = int.parse(endParts[1]);
                  
                  // Create TimeOfDay objects
                  final startTimeOfDay = TimeOfDay(hour: startHour, minute: startMinute);
                  final endTimeOfDay = TimeOfDay(hour: endHour, minute: endMinute);
                  
                  // Set display text (12-hour format)
                  _availability[day]!.startController.text = startTimeOfDay.format(context);
                  _availability[day]!.endController.text = endTimeOfDay.format(context);
                  
                  // Set tag with 24-hour format for validation
                  _availability[day]!.startController.tag = startTime;
                  _availability[day]!.endController.tag = endTime;
                }
              } catch (e) {
                print('   ⚠️ Error parsing time for $day: $e');
                // Fallback: set as-is
                _availability[day]!.startController.text = startTime;
                _availability[day]!.endController.text = endTime;
                _availability[day]!.startController.tag = startTime;
                _availability[day]!.endController.tag = endTime;
              }
            }
            
            _availability[day]!.isBreak = data['isBreak'] ?? false;
            _availability[day]!.isHoliday = data['isHoliday'] ?? false;
            print('   $day: ${data['start']} - ${data['end']} (Holiday: ${data['isHoliday']})');
          }
        });
        print('✅ [AvailabilityScreen] Availability data loaded');
      } else {
        print('⚠️ [AvailabilityScreen] No days data found');
      }
    } else {
      print('ℹ️ [AvailabilityScreen] No initial availability to load');
    }
    print('========== SCREEN INIT END ==========\n');
  }

  // Validate availability data
  String? _validateAvailability() {
    // Check if at least one day has operating hours
    bool hasAtLeastOneDay = false;
    
    for (var entry in _availability.entries) {
      final day = entry.key;
      final data = entry.value;
      
      // Check if day is a holiday
      if (data.isHoliday) {
        continue; // Skip validation for holidays
      }
      
      // Check if times are set
      if (data.startController.text.isEmpty || data.endController.text.isEmpty) {
        return 'Please set both start and end times for $day or mark it as a holiday.';
      }
      
      // Get the 24-hour format times for comparison
      final startTime24 = data.startController.tag ?? '';
      final endTime24 = data.endController.tag ?? '';
      
      if (startTime24.isEmpty || endTime24.isEmpty) {
        return 'Please set valid times for $day.';
      }
      
      // Parse times (format: HH:mm:ss)
      try {
        final startParts = startTime24.split(':');
        final endParts = endTime24.split(':');
        
        final startHour = int.parse(startParts[0]);
        final startMinute = int.parse(startParts[1]);
        final endHour = int.parse(endParts[0]);
        final endMinute = int.parse(endParts[1]);
        
        final startTotalMinutes = startHour * 60 + startMinute;
        final endTotalMinutes = endHour * 60 + endMinute;
        
        // Check if start and end times are the same
        if (startTotalMinutes == endTotalMinutes) {
          return 'Start and end times cannot be the same for $day. Please set different times.';
        }
        
        // Check if end time is before start time
        if (endTotalMinutes < startTotalMinutes) {
          return 'End time cannot be before start time for $day. Please check your times.';
        }
        
        // Calculate difference in minutes
        final diffMinutes = endTotalMinutes - startTotalMinutes;
        
        // Check minimum 1 hour (60 minutes)
        if (diffMinutes < 60) {
          return 'Minimum opening time should be 1 hour for $day. Current duration: ${diffMinutes} minutes.';
        }
        
        // Mark that we have at least one valid operating day
        hasAtLeastOneDay = true;
      } catch (e) {
        return 'Invalid time format for $day. Please select times again.';
      }
    }
    
    // Check if at least one day has operating hours
    if (!hasAtLeastOneDay) {
      return 'Your salon must be open at least one day per week. Please set operating hours for at least one day.';
    }
    
    return null; // No errors
  }

  // Show themed validation dialog
  void _showValidationDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF8BBD0), Color(0xFFF06292)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_today_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                const Text(
                  'Availability Error',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                
                // Message
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: 'Urbanist',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // OK Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFF06292),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Urbanist',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
          'Manage Availability',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () async {
              // Comprehensive validation
              String? validationError = _validateAvailability();
              
              if (validationError != null) {
                _showValidationDialog(validationError);
                return;
              }

              setState(() {
                _isSaving = true;
              });
              
              try {
                // Convert availability to map format
                final availabilityData = {
                  'days': _availability.map((day, data) => MapEntry(day, {
                    // Use tag for 24-hour format if available, otherwise use text
                    'start': data.startController.tag ?? data.startController.text,
                    'end': data.endController.tag ?? data.endController.text,
                    'isBreak': data.isBreak,
                    'isHoliday': data.isHoliday,
                  })),
                };
                
                // Save to controller and database
                SaloonSetupController controller;
                try {
                  controller = Get.find<SaloonSetupController>();
                } catch (e) {
                  controller = Get.put(SaloonSetupController());
                }
                controller.setWorkingHours(availabilityData);
                final res = await controller.saveAvailability();
                
                if (res['success'] == true) {
                  widget.onAvailabilitySet(availabilityData);
                  if (mounted) {
                    Navigator.pop(context, true);
                  }
                } else {
                  if (mounted) {
                    setState(() {
                      _isSaving = false;
                    });
                    _showValidationDialog(res['message'] ?? 'Failed to save availability');
                  }
                }
              } catch (e) {
                if (mounted) {
                  setState(() {
                    _isSaving = false;
                  });
                  _showValidationDialog('An error occurred: $e');
                }
              }
            },
            child: _isSaving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Color(0xFF8B3A62),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'When are you Available?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Let Clients Know your services',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Days of the week
              ..._availability.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _DayAvailabilityWidget(
                    day: entry.key,
                    availability: entry.value,
                    onChanged: () => setState(() {}),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayAvailabilityWidget extends StatelessWidget {
  final String day;
  final DayAvailability availability;
  final VoidCallback onChanged;

  const _DayAvailabilityWidget({
    required this.day,
    required this.availability,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        
        // Start and End time fields
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Start',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _selectTime(context, availability.startController),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            availability.startController.text.isEmpty
                                ? ''
                                : availability.startController.text,
                            style: TextStyle(
                              fontSize: 15,
                              color: availability.startController.text.isEmpty
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'End',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _selectTime(context, availability.endController),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            availability.endController.text.isEmpty
                                ? ''
                                : availability.endController.text,
                            style: TextStyle(
                              fontSize: 15,
                              color: availability.endController.text.isEmpty
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Holiday checkbox
        Row(
          children: [
            InkWell(
              onTap: () {
                availability.isHoliday = !availability.isHoliday;
                onChanged();
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: Checkbox(
                      value: availability.isHoliday,
                      onChanged: (value) {
                        availability.isHoliday = value ?? false;
                        onChanged();
                      },
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Holiday',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectTime(BuildContext context, TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B3A62),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Convert to 24-hour format for database (HH:mm:ss)
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      final time24 = '$hour:$minute:00';
      
      // Store in 24-hour format but display in 12-hour format
      controller.text = picked.format(context); // Display format (12-hour)
      controller.tag = time24; // Store 24-hour format for database
      onChanged();
    }
  }
}

// Extension to add tag property to TextEditingController
extension TextEditingControllerExtension on TextEditingController {
  static final Map<TextEditingController, String> _tags = {};
  
  String? get tag => _tags[this];
  set tag(String? value) {
    if (value == null) {
      _tags.remove(this);
    } else {
      _tags[this] = value;
    }
  }
}
