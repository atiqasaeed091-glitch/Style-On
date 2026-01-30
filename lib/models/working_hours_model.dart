class WorkingHoursModel {
  final String id;
  final String salonId;
  final int dayOfWeek; // 0=Sunday, 1=Monday, ..., 6=Saturday
  final bool isOpen;
  final String? openingTime; // Format: "HH:mm:ss"
  final String? closingTime; // Format: "HH:mm:ss"
  final DateTime createdAt;

  WorkingHoursModel({
    required this.id,
    required this.salonId,
    required this.dayOfWeek,
    this.isOpen = true,
    this.openingTime,
    this.closingTime,
    required this.createdAt,
  });

  // Factory constructor to create WorkingHoursModel from JSON
  factory WorkingHoursModel.fromJson(Map<String, dynamic> json) {
    return WorkingHoursModel(
      id: json['id'] as String,
      salonId: json['salon_id'] as String,
      dayOfWeek: json['day_of_week'] as int,
      isOpen: json['is_open'] as bool? ?? true,
      openingTime: json['opening_time'] as String?,
      closingTime: json['closing_time'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Convert WorkingHoursModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salon_id': salonId,
      'day_of_week': dayOfWeek,
      'is_open': isOpen,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Get day name
  String getDayName() {
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    return days[dayOfWeek];
  }

  // Get formatted time range
  String getFormattedTimeRange() {
    if (!isOpen) {
      return 'Closed';
    }
    if (openingTime == null || closingTime == null) {
      return 'Not set';
    }
    
    // Convert 24hr format to 12hr format
    final opening = _formatTime(openingTime!);
    final closing = _formatTime(closingTime!);
    
    return '$opening - $closing';
  }

  String _formatTime(String time24) {
    final parts = time24.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    
    if (hour == 0) {
      return '12:$minute AM';
    } else if (hour < 12) {
      return '$hour:$minute AM';
    } else if (hour == 12) {
      return '12:$minute PM';
    } else {
      return '${hour - 12}:$minute PM';
    }
  }

  // CopyWith method
  WorkingHoursModel copyWith({
    String? id,
    String? salonId,
    int? dayOfWeek,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
    DateTime? createdAt,
  }) {
    return WorkingHoursModel(
      id: id ?? this.id,
      salonId: salonId ?? this.salonId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      isOpen: isOpen ?? this.isOpen,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'WorkingHoursModel(${getDayName()}: ${getFormattedTimeRange()})';
  }
}
