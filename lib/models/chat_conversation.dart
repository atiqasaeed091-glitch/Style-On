class ChatConversation {
  final String id;
  final String salonId; // Added for real-time chat
  final String name;
  final String imageUrl;
  final String lastMessage;
  final DateTime time;
  final int unreadCount;
  final bool isOnline;

  ChatConversation({
    required this.id,
    required this.salonId,
    required this.name,
    required this.imageUrl,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
  });
}
