class ReviewModel {
  final String id;
  final String salonId;
  final String customerId;
  final String? bookingId;
  final int rating;
  final String? comment;
  final String? reply;
  final DateTime? replyAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReviewModel({
    required this.id,
    required this.salonId,
    required this.customerId,
    this.bookingId,
    required this.rating,
    this.comment,
    this.reply,
    this.replyAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      salonId: json['salon_id'] as String,
      customerId: json['customer_id'] as String,
      bookingId: json['booking_id'] as String?,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      reply: json['reply'] as String?,
      replyAt: json['reply_at'] != null 
          ? DateTime.parse(json['reply_at'] as String) 
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salon_id': salonId,
      'customer_id': customerId,
      'booking_id': bookingId,
      'rating': rating,
      'comment': comment,
      'reply': reply,
      'reply_at': replyAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ReviewModel copyWith({
    String? id,
    String? salonId,
    String? customerId,
    String? bookingId,
    int? rating,
    String? comment,
    String? reply,
    DateTime? replyAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      salonId: salonId ?? this.salonId,
      customerId: customerId ?? this.customerId,
      bookingId: bookingId ?? this.bookingId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      reply: reply ?? this.reply,
      replyAt: replyAt ?? this.replyAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
