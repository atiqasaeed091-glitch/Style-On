class ServiceModel {
  final String id;
  final String salonId;
  final String? categoryId;
  final String name;
  final String? description;
  final String? imageUrl;
  final int price; // Price in smallest currency unit (e.g., cents, paisa)
  final int durationMinutes;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceModel({
    required this.id,
    required this.salonId,
    this.categoryId,
    required this.name,
    this.description,
    this.imageUrl,
    required this.price,
    required this.durationMinutes,
    this.isAvailable = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create ServiceModel from JSON
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String,
      salonId: json['salon_id'] as String,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      price: json['price'] as int,
      durationMinutes: json['duration_minutes'] as int,
      isAvailable: json['is_available'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // Convert ServiceModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salon_id': salonId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'price': price,
      'duration_minutes': durationMinutes,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Get formatted price (e.g., ₨500 or $5.00)
  String getFormattedPrice({String currency = 'Rs'}) {
    if (currency == 'Rs' || currency == '₨') {
      return '₨${price}';
    } else {
      // Assuming cents for other currencies
      final dollars = price / 100;
      return '\$${dollars.toStringAsFixed(2)}';
    }
  }

  // Get formatted duration
  String getFormattedDuration() {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    } else {
      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;
      if (minutes == 0) {
        return '$hours hr';
      }
      return '$hours hr $minutes min';
    }
  }

  // CopyWith method
  ServiceModel copyWith({
    String? id,
    String? salonId,
    String? categoryId,
    String? name,
    String? description,
    String? imageUrl,
    int? price,
    int? durationMinutes,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      salonId: salonId ?? this.salonId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ServiceModel(id: $id, name: $name, price: $price, duration: $durationMinutes min)';
  }
}

// Service Category Model
class ServiceCategoryModel {
  final String id;
  final String name;
  final String? description;
  final String? icon;
  final int displayOrder;
  final DateTime createdAt;

  ServiceCategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.displayOrder = 0,
    required this.createdAt,
  });

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
