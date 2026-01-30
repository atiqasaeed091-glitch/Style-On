class FavoriteModel {
  final String userId;
  final String salonId;
  final DateTime createdAt;

  FavoriteModel({
    required this.userId,
    required this.salonId,
    required this.createdAt,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      userId: json['user_id'] as String,
      salonId: json['salon_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'salon_id': salonId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
