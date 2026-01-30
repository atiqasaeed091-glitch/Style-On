class ConversationModel {
  final String id;
  final String customerId;
  final String salonId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Additional info (not from DB, populated separately)
  final String? salonName;
  final String? salonImageUrl;
  final String? customerName;
  final String? customerImageUrl;
  final int? unreadCount;

  ConversationModel({
    required this.id,
    required this.customerId,
    required this.salonId,
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
    this.salonName,
    this.salonImageUrl,
    this.customerName,
    this.customerImageUrl,
    this.unreadCount,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      salonId: json['salon_id'] as String,
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String).toLocal()
          : null,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
      salonName: json['salon_name'] as String?,
      salonImageUrl: json['salon_image_url'] as String?,
      customerName: json['customer_name'] as String?,
      customerImageUrl: json['customer_image_url'] as String?,
      unreadCount: json['unread_count'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'salon_id': salonId,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ConversationModel copyWith({
    String? id,
    String? customerId,
    String? salonId,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? salonName,
    String? salonImageUrl,
    String? customerName,
    String? customerImageUrl,
    int? unreadCount,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      salonId: salonId ?? this.salonId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      salonName: salonName ?? this.salonName,
      salonImageUrl: salonImageUrl ?? this.salonImageUrl,
      customerName: customerName ?? this.customerName,
      customerImageUrl: customerImageUrl ?? this.customerImageUrl,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
