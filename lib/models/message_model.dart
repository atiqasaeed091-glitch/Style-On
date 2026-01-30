class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String messageText;
  final bool isRead;
  final DateTime createdAt;
  
  // Additional info (not from DB, populated separately)
  final String? senderName;
  final String? senderImageUrl;
  final bool? isSentByMe;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.messageText,
    this.isRead = false,
    required this.createdAt,
    this.senderName,
    this.senderImageUrl,
    this.isSentByMe,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      messageText: json['message_text'] as String,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(), // Convert to local time
      senderName: json['sender_name'] as String?,
      senderImageUrl: json['sender_image_url'] as String?,
      isSentByMe: json['is_sent_by_me'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'message_text': messageText,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  MessageModel copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? messageText,
    bool? isRead,
    DateTime? createdAt,
    String? senderName,
    String? senderImageUrl,
    bool? isSentByMe,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      messageText: messageText ?? this.messageText,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      senderName: senderName ?? this.senderName,
      senderImageUrl: senderImageUrl ?? this.senderImageUrl,
      isSentByMe: isSentByMe ?? this.isSentByMe,
    );
  }
}
