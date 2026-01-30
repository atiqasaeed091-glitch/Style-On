
import 'package:flutter/material.dart';

class AboutSection extends StatelessWidget {
  final String description;
  final List<Map<String, dynamic>> workingHours;

  const AboutSection({
    super.key,
    this.description = 'Welcome to our Salon. We offer professional services to make you look and feel your best.',
    this.workingHours = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description.isNotEmpty 
                ? description 
                : 'Welcome to our Salon. We offer professional services to make you look and feel your best.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF333333), height: 1.5, fontSize: 15),
          ),
          const SizedBox(height: 30),
          const Text(
            'Opening hours',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 15),
          if (workingHours.isEmpty)
            const Text('No opening hours available', style: TextStyle(color: Colors.grey))
          else
            ..._buildWorkingHoursList(),
        ],
      ),
    );
  }

  List<Widget> _buildWorkingHoursList() {
    final dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    
    // Sort by day_of_week just in case
    final sortedHours = List<Map<String, dynamic>>.from(workingHours);
    sortedHours.sort((a, b) => (a['day_of_week'] as int).compareTo(b['day_of_week'] as int));

    return sortedHours.map((hour) {
      final dayIndex = hour['day_of_week'] as int;
      final dayName = dayNames[dayIndex];
      final isOpen = hour['is_open'] as bool? ?? true;
      final openTime = hour['opening_time'];
      final closeTime = hour['closing_time'];

      String timeText;
      if (!isOpen) {
        timeText = 'Closed';
      } else if (openTime != null && closeTime != null) {
        // Format time if needed, assuming HH:mm:ss or HH:mm
        final open = _formatTime(openTime);
        final close = _formatTime(closeTime);
        timeText = '$open - $close';
      } else {
        timeText = 'Closed';
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dayName, style: const TextStyle(color: Color(0xFF333333), fontSize: 16)),
            Text(timeText, style: const TextStyle(color: Color(0xFF333333), fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }).toList();
  }

  String _formatTime(String time) {
    // Simple formatter, takes "14:30:00" or "14:30" and returns "2:30 PM"
    try {
      final parts = time.split(':');
      int hour = int.parse(parts[0]);
      final minute = parts[1];
      
      final period = hour >= 12 ? 'PM' : 'AM';
      if (hour > 12) hour -= 12;
      if (hour == 0) hour = 12;
      
      return '$hour:$minute $period';
    } catch (e) {
      return time;
    }
  }
}
