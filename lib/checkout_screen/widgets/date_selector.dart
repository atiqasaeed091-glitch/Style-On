
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/services/salon/salon_service.dart';

class DateSelector extends StatefulWidget {
  final String salonId;
  final Function(String)? onDateSelected;
  
  const DateSelector({super.key, required this.salonId, this.onDateSelected});

  @override
  State<DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<DateSelector> {
  int? _selectedIndex;
  final List<DateTime> _availableDates = [];
  final DateFormat _dayFormat = DateFormat.E();
  final SalonService _salonService = SalonService();
  
  bool _isLoading = true;
  Map<int, Map<String, dynamic>> _workingHoursMap = {};

  @override
  void initState() {
    super.initState();
    _loadWorkingHoursAndDates();
  }

  Future<void> _loadWorkingHoursAndDates() async {
    print('\n📅 [DateSelector] ========== LOAD WORKING HOURS START ==========');
    try {
      print('   Fetching working hours for salon: ${widget.salonId}');
      
      final hours = await _salonService.getWorkingHours(widget.salonId);
      print('   Fetched ${hours.length} working hour entries');
      
      // Build working hours map
      for (var dayInfo in hours) {
        final dayOfWeek = dayInfo['day_of_week'] as int?;
        if (dayOfWeek != null) {
          _workingHoursMap[dayOfWeek] = dayInfo;
          print('   Day $dayOfWeek: is_open=${dayInfo['is_open']}');
        }
      }
      
      // Calculate available dates
      _calculateAvailableDates();
      
      setState(() {
        _isLoading = false;
      });
      
      // Notify parent of initial selection
      if (_availableDates.isNotEmpty) {
        _selectedIndex = 0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (widget.onDateSelected != null) {
            final DateFormat formatter = DateFormat('dd-MM-yy');
            widget.onDateSelected!(formatter.format(_availableDates[0]));
          }
        });
      }
      
      print('✅ [DateSelector] Working hours loaded successfully');
      print('========== LOAD WORKING HOURS END ==========\n');
    } catch (e) {
      print('❌ [DateSelector] Error loading working hours: $e');
      setState(() => _isLoading = false);
    }
  }

  void _calculateAvailableDates() {
    _availableDates.clear();
    final today = DateTime.now();
    
    // Look ahead 30 days
    for (int i = 0; i < 30; i++) {
      final date = today.add(Duration(days: i));
      if (_isDateAvailable(date)) {
        _availableDates.add(date);
        print('   ✅ Added ${date.day}/${date.month} (${_dayFormat.format(date)})');
      }
    }
    
    print('   Total available dates: ${_availableDates.length}');
  }

  bool _isDateAvailable(DateTime date) {
    // Convert Flutter weekday to database format
    // Flutter: 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat, 7=Sun
    // Database: 0=Sun, 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat
    int dayOfWeek = date.weekday == 7 ? 0 : date.weekday;
    
    final dayInfo = _workingHoursMap[dayOfWeek];
    if (dayInfo == null) return false;
    
    final isOpen = dayInfo['is_open'] as bool? ?? false;
    if (!isOpen) return false;
    
    final openingTime = dayInfo['opening_time'];
    final closingTime = dayInfo['closing_time'];
    if (openingTime == null || closingTime == null) return false;
    
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator(color: Color(0xFFC92C6D))),
      );
    }
    
    if (_availableDates.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'No available dates found',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }
    
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _availableDates.length,
        itemBuilder: (context, index) {
          final date = _availableDates[index];
          final dayName = _dayFormat.format(date);

          bool isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedIndex = index);
              if (widget.onDateSelected != null) {
                final DateFormat formatter = DateFormat('dd-MM-yy');
                widget.onDateSelected!(formatter.format(date));
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 65,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected ? const Color(0xFFC92C6D) : Colors.grey[300]!,
                  width: 1.5,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: const Color(0xFFC92C6D).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4)
                  )
                ] : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFC92C6D) : Colors.black54,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFC92C6D) : Colors.black87,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
