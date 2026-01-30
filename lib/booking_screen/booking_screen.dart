import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/services/salon/salon_service.dart';

class BookingScreen extends StatefulWidget {
  final String salonId;
  final List<Map<String, dynamic>>? workingHours;
  final List<Map<String, dynamic>> services;

  const BookingScreen({
    super.key,
    required this.salonId,
    this.workingHours,
    required this.services,
  });

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Map<String, dynamic>? _selectedService;
  
  final SalonService _salonService = SalonService();
  bool _isLoading = true;

  // Map of day_of_week to working hours info
  Map<int, Map<String, dynamic>> _workingHoursMap = {};
  
  // Cache available dates
  List<DateTime> _availableDates = [];

  @override
  void initState() {
    super.initState();
    _loadWorkingHours();
  }

  Future<void> _loadWorkingHours() async {
    print('\n📅 [BookingScreen] ========== LOAD WORKING HOURS START ==========');
    try {
      List<Map<String, dynamic>> hours;
      
      if (widget.workingHours != null && widget.workingHours!.isNotEmpty) {
        print('   Using provided working hours');
        hours = widget.workingHours!;
      } else {
        print('   Fetching working hours from database for salon: ${widget.salonId}');
        hours = await _salonService.getWorkingHours(widget.salonId);
        print('   Fetched ${hours.length} working hour entries');
      }
      
      _buildWorkingHoursMap(hours);
      _calculateAvailableDates();
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      print('✅ [BookingScreen] Working hours loaded successfully');
      print('========== LOAD WORKING HOURS END ==========\n');
    } catch (e) {
      print('❌ [BookingScreen] Error loading working hours: $e');
      print('========== LOAD WORKING HOURS END (ERROR) ==========\n');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _buildWorkingHoursMap(List<Map<String, dynamic>> hours) {
    // Build a map for quick lookup: day_of_week -> working hours data
    _workingHoursMap.clear();
    
    for (var dayInfo in hours) {
      final dayOfWeek = dayInfo['day_of_week'] as int?;
      if (dayOfWeek != null) {
        _workingHoursMap[dayOfWeek] = dayInfo;
        print('   Day $dayOfWeek: is_open=${dayInfo['is_open']}, opening=${dayInfo['opening_time']}, closing=${dayInfo['closing_time']}');
      }
    }
    print('   Working hours map built with ${_workingHoursMap.length} days');
  }

  // Check if a date is a valid working day (not a holiday and salon is open)
  bool _isDateAvailable(DateTime date) {
    // Convert Flutter weekday to database format
    // Flutter: 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat, 7=Sun
    // Database: 0=Sun, 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat
    int dayOfWeek = date.weekday == 7 ? 0 : date.weekday; // Convert Sunday from 7 to 0
    
    print('   Checking date ${date.day}/${date.month}: Flutter weekday=${date.weekday}, DB day_of_week=$dayOfWeek');
    
    final dayInfo = _workingHoursMap[dayOfWeek];
    if (dayInfo == null) {
      print('   ❌ No working hours found for day_of_week=$dayOfWeek');
      return false;
    }
    
    // Check if salon is open on this day
    final isOpen = dayInfo['is_open'] as bool? ?? false;
    print('   is_open=$isOpen');
    if (!isOpen) {
      print('   ❌ Salon is closed on this day');
      return false;
    }
    
    // Check if it has valid opening hours
    final openingTime = dayInfo['opening_time'];
    final closingTime = dayInfo['closing_time'];
    if (openingTime == null || closingTime == null) {
      print('   ❌ No opening/closing times set');
      return false;
    }
    
    print('   ✅ Day is available: $openingTime - $closingTime');
    return true;
  }

  // Helper to check if selected time falls within working hours for the selected day
  bool _isTimeWithinWorkingHours() {
    if (_selectedDate == null || _selectedTime == null) return false;
    
    // Convert Flutter weekday to database format
    int dayOfWeek = _selectedDate!.weekday == 7 ? 0 : _selectedDate!.weekday;
    final dayInfo = _workingHoursMap[dayOfWeek];
    
    if (dayInfo == null) return false;
    
    final isOpen = dayInfo['is_open'] as bool? ?? false;
    if (!isOpen) return false;
    
    // Parse opening and closing times (assumed format "HH:mm:ss" or "HH:mm")
    String? openStr = dayInfo['opening_time'];
    String? closeStr = dayInfo['closing_time'];
    
    if (openStr == null || closeStr == null) return false;
    
    TimeOfDay open = _parseTime(openStr);
    TimeOfDay close = _parseTime(closeStr);
    final selected = _selectedTime!;
    
    // Simple comparison using minutes since midnight
    int selectedMins = selected.hour * 60 + selected.minute;
    int openMins = open.hour * 60 + open.minute;
    int closeMins = close.hour * 60 + close.minute;
    return selectedMins >= openMins && selectedMins <= closeMins;
  }

  TimeOfDay _parseTime(String timeStr) {
    // Accept "HH:mm" or "HH:mm:ss"
    final parts = timeStr.split(':');
    int hour = int.parse(parts[0]);
    int minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Calculate available dates based on working hours
  void _calculateAvailableDates() {
    print('\n🗓️ [BookingScreen] ========== CALCULATE AVAILABLE DATES START ==========');
    _availableDates.clear();
    DateTime now = DateTime.now();
    
    print('   Working hours map has ${_workingHoursMap.length} entries');
    _workingHoursMap.forEach((dayOfWeek, info) {
      print('   Day $dayOfWeek: is_open=${info['is_open']}');
    });
    
    // Look ahead 30 days
    for (int i = 0; i < 30; i++) {
      DateTime date = now.add(Duration(days: i));
      if (_isDateAvailable(date)) {
        _availableDates.add(date);
        print('   ✅ Added ${date.day}/${date.month} (${_getDayName(date)})');
      } else {
        print('   ❌ Skipped ${date.day}/${date.month} (${_getDayName(date)})');
      }
    }
    
    print('   Total available dates: ${_availableDates.length}');
    print('========== CALCULATE AVAILABLE DATES END ==========\n');
  }

  String _getDayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1]; // Flutter weekday is 1-7
  }

  void _pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  void _continue() {
    if (_selectedDate == null || _selectedTime == null || _selectedService == null) {
      Get.snackbar('Missing', 'Please select date, time and service');
      return;
    }
    if (!_isTimeWithinWorkingHours()) {
      Get.snackbar('Invalid Time', 'Selected time is outside salon working hours');
      return;
    }
    // For now just print the selection; replace with real navigation/booking logic.
    print('Booking -> Salon: ${widget.salonId}, Date: $_selectedDate, Time: $_selectedTime, Service: ${_selectedService!['name']}');
    Get.snackbar('Success', 'Booking details captured');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Service')),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Service', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  DropdownButton<Map<String, dynamic>>(
                    hint: const Text('Choose a service'),
                    value: _selectedService,
                    isExpanded: true,
                    items: widget.services.map((svc) {
                      return DropdownMenuItem<Map<String, dynamic>>(
                        value: svc,
                        child: Text(svc['name'] ?? ''),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedService = val),
                  ),
            const SizedBox(height: 20),
            const Text('Select Date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue[700],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Only available working days are shown. Holidays are excluded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: _availableDates.isEmpty
                  ? Center(
                      child: Text(
                        'No available dates',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _availableDates.length,
                      itemBuilder: (context, index) {
                        final date = _availableDates[index];
                        final isSelected = _selectedDate != null &&
                            date.year == _selectedDate!.year &&
                            date.month == _selectedDate!.month &&
                            date.day == _selectedDate!.day;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                      });
                    },
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF8B3A62) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF8B3A62) : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _getDayName(date),
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected ? Colors.white : Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            date.day.toString(),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                      },
                    ),
            ),
            const SizedBox(height: 20),
            const Text('Select Time', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton(onPressed: _pickTime, child: Text(_selectedTime == null ? 'Choose Time' : _selectedTime!.format(context))),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _continue,
                child: const Text('Continue'),
              ),
            ),
                ],
              ),
            ),
    );
  }
}
