class SalonModel {
  final String id;
  final String ownerId;
  final String name;
  final String? tagline;
  final String? description;
  final String? salonImageUrl;
  final String? coverImageUrl;

  // Location details
  final String address;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final double? latitude;
  final double? longitude;

  // Business details
  final String? phoneNumber;
  final String? email;
  final String? website;

  // Ratings
  final double averageRating;
  final int totalReviews;

  // Status
  final bool isActive;
  final bool isVerified;

  // Service availability
  final bool offersHomeService;
  final int homeServiceRadiusKm;

  final DateTime createdAt;
  final DateTime updatedAt;

  SalonModel({
    required this.id,
    required this.ownerId,
    required this.name,
    this.tagline,
    this.description,
    this.salonImageUrl,
    this.coverImageUrl,
    required this.address,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.phoneNumber,
    this.email,
    this.website,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.isActive = true,
    this.isVerified = false,
    this.offersHomeService = false,
    this.homeServiceRadiusKm = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create SalonModel from JSON
  factory SalonModel.fromJson(Map<String, dynamic> json) {
    return SalonModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      tagline: json['tagline'] as String?,
      description: json['description'] as String?,
      salonImageUrl: json['salon_image_url'] as String?,
      coverImageUrl: json['cover_image_url'] as String?,
      address: json['address'] as String,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      postalCode: json['postal_code'] as String?,
      latitude: json['latitude'] != null 
          ? double.parse(json['latitude'].toString()) 
          : null,
      longitude: json['longitude'] != null 
          ? double.parse(json['longitude'].toString()) 
          : null,
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      averageRating: json['average_rating'] != null
          ? double.parse(json['average_rating'].toString())
          : 0.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      offersHomeService: json['offers_home_service'] as bool? ?? false,
      homeServiceRadiusKm: json['home_service_radius_km'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // Convert SalonModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'tagline': tagline,
      'description': description,
      'salon_image_url': salonImageUrl,
      'cover_image_url': coverImageUrl,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'postal_code': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'phone_number': phoneNumber,
      'email': email,
      'website': website,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'is_active': isActive,
      'is_verified': isVerified,
      'offers_home_service': offersHomeService,
      'home_service_radius_km': homeServiceRadiusKm,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // CopyWith method
  SalonModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? tagline,
    String? description,
    String? salonImageUrl,
    String? coverImageUrl,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    double? latitude,
    double? longitude,
    String? phoneNumber,
    String? email,
    String? website,
    double? averageRating,
    int? totalReviews,
    bool? isActive,
    bool? isVerified,
    bool? offersHomeService,
    int? homeServiceRadiusKm,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SalonModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      salonImageUrl: salonImageUrl ?? this.salonImageUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      offersHomeService: offersHomeService ?? this.offersHomeService,
      homeServiceRadiusKm: homeServiceRadiusKm ?? this.homeServiceRadiusKm,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'SalonModel(id: $id, name: $name, owner: $ownerId, rating: $averageRating)';
  }
}
