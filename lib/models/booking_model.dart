class BookingModel {
  final String id;
  final String customerId;
  final String salonId;
  
  // Booking details
  final DateTime bookingDate;
  final String bookingTime; // Format: "HH:mm:ss"
  final String serviceType; // 'in_salon' or 'at_home'
  
  // Customer location (for at_home services)
  final String? customerAddress;
  final double? customerLatitude;
  final double? customerLongitude;
  final double? distanceKm;
  
  // Pricing
  final int subtotal;
  final int taxPercentage;
  final int taxAmount;
  final int totalAmount;
  final String? paymentMethod; // 'cash', 'card', 'online'
  final String paymentStatus; // 'pending', 'paid', 'refunded'
  
  // Status
  final String status; // 'pending', 'confirmed', 'in_progress', 'completed', 'cancelled'
  final String? cancellationReason;
  final String? cancelledBy;
  
  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  
  // Additional info (not from DB, populated separately)
  final List<BookingServiceModel>? services;
  final String? salonName;
  final String? salonAddress;
  final double? salonLatitude;
  final double? salonLongitude;
  final String? customerName;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.salonId,
    required this.bookingDate,
    required this.bookingTime,
    required this.serviceType,
    this.customerAddress,
    this.customerLatitude,
    this.customerLongitude,
    this.distanceKm,
    required this.subtotal,
    this.taxPercentage = 0,
    this.taxAmount = 0,
    required this.totalAmount,
    this.paymentMethod,
    this.paymentStatus = 'pending',
    this.status = 'pending',
    this.cancellationReason,
    this.cancelledBy,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.cancelledAt,
    this.services,
    this.salonName,
    this.salonAddress,
    this.salonLatitude,
    this.salonLongitude,
    this.customerName,
  });


  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      salonId: json['salon_id'] as String,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      bookingTime: json['booking_time'] as String,
      serviceType: json['service_type'] as String,
      customerAddress: json['customer_address'] as String?,
      customerLatitude: json['customer_latitude'] != null
          ? double.parse(json['customer_latitude'].toString())
          : null,
      customerLongitude: json['customer_longitude'] != null
          ? double.parse(json['customer_longitude'].toString())
          : null,
      distanceKm: json['distance_km'] != null
          ? double.parse(json['distance_km'].toString())
          : null,
      subtotal: json['subtotal'] as int,
      taxPercentage: json['tax_percentage'] as int? ?? 0,
      taxAmount: json['tax_amount'] as int? ?? 0,
      totalAmount: json['total_amount'] as int,
      paymentMethod: json['payment_method'] as String?,
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      status: json['status'] as String? ?? 'pending',
      cancellationReason: json['cancellation_reason'] as String?,
      cancelledBy: json['cancelled_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
      salonName: json['salon_name'] as String?,
      customerName: json['customer_name'] as String? ?? 
          (json['users'] != null ? json['users']['name'] as String? : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'salon_id': salonId,
      'booking_date': bookingDate.toIso8601String().split('T')[0],
      'booking_time': bookingTime,
      'service_type': serviceType,
      'customer_address': customerAddress,
      'customer_latitude': customerLatitude,
      'customer_longitude': customerLongitude,
      'distance_km': distanceKm,
      'subtotal': subtotal,
      'tax_percentage': taxPercentage,
      'tax_amount': taxAmount,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'status': status,
      'cancellation_reason': cancellationReason,
      'cancelled_by': cancelledBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
    };
  }

  String getFormattedTotal({String currency = 'Rs'}) {
    if (currency == 'Rs' || currency == '₨') {
      return '₨$totalAmount';
    } else {
      final dollars = totalAmount / 100;
      return '\$${dollars.toStringAsFixed(2)}';
    }
  }

  BookingModel copyWith({
    String? id,
    String? customerId,
    String? salonId,
    DateTime? bookingDate,
    String? bookingTime,
    String? serviceType,
    String? customerAddress,
    double? customerLatitude,
    double? customerLongitude,
    double? distanceKm,
    int? subtotal,
    int? taxPercentage,
    int? taxAmount,
    int? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    String? status,
    String? cancellationReason,
    String? cancelledBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    List<BookingServiceModel>? services,
    String? salonName,
    String? salonAddress,
    double? salonLatitude,
    double? salonLongitude,
    String? customerName,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      salonId: salonId ?? this.salonId,
      bookingDate: bookingDate ?? this.bookingDate,
      bookingTime: bookingTime ?? this.bookingTime,
      serviceType: serviceType ?? this.serviceType,
      customerAddress: customerAddress ?? this.customerAddress,
      customerLatitude: customerLatitude ?? this.customerLatitude,
      customerLongitude: customerLongitude ?? this.customerLongitude,
      distanceKm: distanceKm ?? this.distanceKm,
      subtotal: subtotal ?? this.subtotal,
      taxPercentage: taxPercentage ?? this.taxPercentage,
      taxAmount: taxAmount ?? this.taxAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      services: services ?? this.services,
      salonName: salonName ?? this.salonName,
      salonAddress: salonAddress ?? this.salonAddress,
      salonLatitude: salonLatitude ?? this.salonLatitude,
      salonLongitude: salonLongitude ?? this.salonLongitude,
      customerName: customerName ?? this.customerName,
    );
  }

}

// Booking Service Model
class BookingServiceModel {
  final String id;
  final String bookingId;
  final String? serviceId;
  final String serviceName;
  final int price;
  final int quantity;
  final DateTime createdAt;

  BookingServiceModel({
    required this.id,
    required this.bookingId,
    this.serviceId,
    required this.serviceName,
    required this.price,
    this.quantity = 1,
    required this.createdAt,
  });

  factory BookingServiceModel.fromJson(Map<String, dynamic> json) {
    return BookingServiceModel(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      serviceId: json['service_id'] as String?,
      serviceName: json['service_name'] as String,
      price: json['price'] as int,
      quantity: json['quantity'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'service_id': serviceId,
      'service_name': serviceName,
      'price': price,
      'quantity': quantity,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
