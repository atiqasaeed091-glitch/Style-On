class Booking {
  final String id;
  final String? salonId; // Added for review creation
  final String salonName;
  final String location;
  final double distance;
  final List<String> services;
  final DateTime date;
  final String? bookingTime; // HH:mm:ss format
  final int price;
  final String serviceType; // 'AT HOME' or 'IN SALON'
  final String estimatedTime; // e.g., 'In 30 mins'
  final BookingStatus status;
  final double? salonLatitude;
  final double? salonLongitude;
  final double? customerLatitude;
  final double? customerLongitude;
  final String? cancellationReason;
  final String? cancelledByLabel; // 'You' or 'Salon'
  final int? reviewRating; // Review rating (1-5)
  final String? reviewComment; // Review comment

  Booking({
    required this.id,
    this.salonId,
    required this.salonName,
    required this.location,
    required this.distance,
    required this.services,
    required this.date,
    this.bookingTime,
    required this.price,
    required this.serviceType,
    required this.estimatedTime,
    required this.status,
    this.salonLatitude,
    this.salonLongitude,
    this.customerLatitude,
    this.customerLongitude,
    this.cancellationReason,
    this.cancelledByLabel,
    this.reviewRating,
    this.reviewComment,
  });

  Booking copyWith({
    String? id,
    String? salonId,
    String? salonName,
    String? location,
    double? distance,
    List<String>? services,
    DateTime? date,
    String? bookingTime,
    int? price,
    String? serviceType,
    String? estimatedTime,
    BookingStatus? status,
    double? salonLatitude,
    double? salonLongitude,
    double? customerLatitude,
    double? customerLongitude,
    String? cancellationReason,
    String? cancelledByLabel,
    int? reviewRating,
    String? reviewComment,
  }) {
    return Booking(
      id: id ?? this.id,
      salonId: salonId ?? this.salonId,
      salonName: salonName ?? this.salonName,
      location: location ?? this.location,
      distance: distance ?? this.distance,
      services: services ?? this.services,
      date: date ?? this.date,
      bookingTime: bookingTime ?? this.bookingTime,
      price: price ?? this.price,
      serviceType: serviceType ?? this.serviceType,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      status: status ?? this.status,
      salonLatitude: salonLatitude ?? this.salonLatitude,
      salonLongitude: salonLongitude ?? this.salonLongitude,
      customerLatitude: customerLatitude ?? this.customerLatitude,
      customerLongitude: customerLongitude ?? this.customerLongitude,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledByLabel: cancelledByLabel ?? this.cancelledByLabel,
      reviewRating: reviewRating ?? this.reviewRating,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }
}

enum BookingStatus {
  upcoming,
  completed,
  past,
  favorite,
  cancelled, // Added cancelled status
}
