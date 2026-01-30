
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/booking/booking_service.dart';

class TimeSelector extends StatefulWidget {
  final String salonId;
  final String? selectedDate;
  final Function(String)? onTimeSelected;
  
  const TimeSelector({super.key, required this.salonId, this.selectedDate, this.onTimeSelected});

  @override
  State<TimeSelector> createState() => _TimeSelectorState();
}

class _TimeSelectorState extends State<TimeSelector> {
  int? _selectedIndex;
  List<String> _timeSlots = [];
  List<String> _bookedSlots = []; // Track booked time slots
  bool _isLoading = true;
  final SalonService _salonService = SalonService();
  final BookingService _bookingService = BookingService();
  Map<int, Map<String, dynamic>> _workingHoursMap = {};

  @override
  void initState() {
    super.initState();
    _loadWorkingHoursAndGenerateSlots();
  }

  @override
  void didUpdateWidget(TimeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _loadWorkingHoursAndGenerateSlots();
    }
  }

  Future<void> _loadWorkingHoursAndGenerateSlots() async {
    print('\n⏰ [TimeSelector] ========== LOAD TIME SLOTS START ==========');
    setState(() => _isLoading = true);
    
    try {
      print('   Fetching working hours for salon: ${widget.salonId}');
      
      final hours = await _salonService.getWorkingHours(widget.salonId);
      print('   Fetched ${hours.length} working hour entries');
      
      // Build working hours map
      _workingHoursMap.clear();
      for (var dayInfo in hours) {
        final dayOfWeek = dayInfo['day_of_week'] as int?;
        if (dayOfWeek != null) {
          _workingHoursMap[dayOfWeek] = dayInfo;
        }
      }
      
      _generateTimeSlots();
      
      // Fetch booked time slots for the selected date
      await _fetchBookedSlots();
      
      setState(() => _isLoading = false);
      
      // Notify parent of initial selection (select first available slot)
      if (_timeSlots.isNotEmpty) {
        // Find first non-booked slot
        int firstAvailableIndex = _timeSlots.indexWhere(
          (slot) => !_bookedSlots.contains(slot)
        );
        
        if (firstAvailableIndex != -1) {
          _selectedIndex = firstAvailableIndex;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (widget.onTimeSelected != null) {
              widget.onTimeSelected!(_timeSlots[firstAvailableIndex]);
            }
          });
        }
      }
      
      print('✅ [TimeSelector] Time slots loaded successfully');
      print('========== LOAD TIME SLOTS END ==========\n');
    } catch (e) {
      print('❌ [TimeSelector] Error loading time slots: $e');
      setState(() => _isLoading = false);
    }
  }

  void _generateTimeSlots() {
    _timeSlots.clear();
    
    if (widget.selectedDate == null || widget.selectedDate!.isEmpty) {
      print('   No date selected yet');
      return;
    }
    
    try {
      // Parse the selected date (format: dd-MM-yy)
      final DateFormat formatter = DateFormat('dd-MM-yy');
      final selectedDate = formatter.parse(widget.selectedDate!);
      
      // Get day of week (convert Flutter to database format)
      int dayOfWeek = selectedDate.weekday == 7 ? 0 : selectedDate.weekday;
      
      final dayInfo = _workingHoursMap[dayOfWeek];
      if (dayInfo == null || dayInfo['is_open'] != true) {
        print('   Day $dayOfWeek is not open');
        return;
      }
      
      final openingTime = dayInfo['opening_time'] as String?;
      final closingTime = dayInfo['closing_time'] as String?;
      
      if (openingTime == null || closingTime == null) {
        print('   Missing opening/closing time');
        return;
      }
      
      print('   Opening: $openingTime, Closing: $closingTime');
      
      // Parse times (format: HH:mm:ss)
      final openParts = openingTime.split(':');
      final closeParts = closingTime.split(':');
      
      int openHour = int.parse(openParts[0]);
      int openMinute = int.parse(openParts[1]);
      int closeHour = int.parse(closeParts[0]);
      int closeMinute = int.parse(closeParts[1]);
      
      // Generate time slots with 1 hour intervals
      DateTime currentSlot = DateTime(2000, 1, 1, openHour, openMinute);
      DateTime endTime = DateTime(2000, 1, 1, closeHour, closeMinute);
      
      while (currentSlot.isBefore(endTime)) {
        final timeStr = DateFormat('hh:mm a').format(currentSlot);
        _timeSlots.add(timeStr);
        print('   ✅ Added time slot: $timeStr');
        
        // Add 1 hour
        currentSlot = currentSlot.add(const Duration(hours: 1));
      }
      
      print('   Total time slots: ${_timeSlots.length}');
    } catch (e) {
      print('   Error generating time slots: $e');
    }
  }

  Future<void> _fetchBookedSlots() async {
    if (widget.selectedDate == null || widget.selectedDate!.isEmpty) {
      _bookedSlots = [];
      return;
    }
    
    try {
      // Convert date from dd-MM-yy to YYYY-MM-DD format
      final DateFormat inputFormatter = DateFormat('dd-MM-yy');
      final DateFormat outputFormatter = DateFormat('yyyy-MM-dd');
      final selectedDate = inputFormatter.parse(widget.selectedDate!);
      final formattedDate = outputFormatter.format(selectedDate);
      
      print('   Fetching booked slots for date: $formattedDate');
      
      final bookedSlotsRaw = await _bookingService.getBookedTimeSlots(
        salonId: widget.salonId,
        date: formattedDate,
      );
      
      // Convert booked slots from 24-hour format (HH:mm:ss) to 12-hour format (hh:mm a)
      _bookedSlots = bookedSlotsRaw.map((timeStr) {
        try {
          // Parse 24-hour format (e.g., "13:48:00")
          final parts = timeStr.split(':');
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          
          // Create DateTime and format to 12-hour with AM/PM
          final dateTime = DateTime(2000, 1, 1, hour, minute);
          return DateFormat('hh:mm a').format(dateTime);
        } catch (e) {
          print('   Error converting time format: $timeStr - $e');
          return timeStr; // Return as-is if conversion fails
        }
      }).toList();
      
      print('   Booked slots (converted): $_bookedSlots');
    } catch (e) {
      print('   Error fetching booked slots: $e');
      _bookedSlots = [];
    }
  }

  bool _isPastTimeSlot(String timeSlot) {
    if (widget.selectedDate == null || widget.selectedDate!.isEmpty) {
      return false;
    }
    
    try {
      // Parse selected date
      final DateFormat dateFormatter = DateFormat('dd-MM-yy');
      final selectedDate = dateFormatter.parse(widget.selectedDate!);
      
      // Check if selected date is today
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final selected = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
      
      // Only filter past times if the selected date is today
      if (selected.isAfter(today)) {
        return false; // Future date, all slots are valid
      } else if (selected.isBefore(today)) {
        return true; // Past date, all slots are in the past
      }
      
      // Selected date is today, check if time slot has passed
      final DateFormat timeFormatter = DateFormat('hh:mm a');
      final slotTime = timeFormatter.parse(timeSlot);
      final slotDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        slotTime.hour,
        slotTime.minute,
      );
      
      return slotDateTime.isBefore(now);
    } catch (e) {
      print('   Error checking past time slot: $e');
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator(color: Color(0xFFC92C6D))),
      );
    }
    
    if (_timeSlots.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Text(
            'No available time slots for this date',
            style: GoogleFonts.lexend(
              textStyle: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ),
        ),
      );
    }
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.5,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
      ),
      itemCount: _timeSlots.length,
      itemBuilder: (context, index) {
        bool isSelected = _selectedIndex == index;
        bool isBooked = _bookedSlots.contains(_timeSlots[index]);
        bool isPast = _isPastTimeSlot(_timeSlots[index]);
        bool isDisabled = isBooked || isPast;

        return GestureDetector(
          onTap: isDisabled ? null : () {
            setState(() => _selectedIndex = index);
            if (widget.onTimeSelected != null) {
              widget.onTimeSelected!(_timeSlots[index]);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isDisabled ? Colors.grey[200] : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDisabled 
                    ? Colors.grey[300]! 
                    : (isSelected ? const Color(0xFFC92C6D) : Colors.grey[300]!),
                width: 1.5,
              ),
               boxShadow: (isSelected && !isDisabled) ? [
                  BoxShadow(
                    color: const Color(0xFFC92C6D).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4)
                  )
                ] : [],
            ),
            child: Center(
              child: Text(
                _timeSlots[index],
                style: GoogleFonts.lexend(textStyle: TextStyle(
                  color: isDisabled 
                      ? Colors.grey[400]! 
                      : (isSelected ? const Color(0xFFC92C6D) : Colors.black87),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  decoration: isDisabled ? TextDecoration.lineThrough : null,
                ))
              ),
            ),
          ),
        );
      },
    );
  }
}
