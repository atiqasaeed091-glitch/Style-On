import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/chat_conversation.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_chat_screen.dart';

class OwnerChatTile extends StatelessWidget {
  final ChatConversation conversation;
  final String salonId;
  final VoidCallback? onReturn;

  const OwnerChatTile({
    super.key,
    required this.conversation,
    required this.salonId,
    this.onReturn,
  });

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays == 0) {
      // Today - show time
      return DateFormat('h:mm a').format(time);
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      return DateFormat('EEEE').format(time);
    } else {
      // Older - show date
      return DateFormat('dd/MM/yy').format(time);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Get.to(
          () => OwnerChatScreen(
            customerId: conversation.salonId, // This is actually customerId
            customerName: conversation.name,
            customerImageUrl: conversation.imageUrl,
            salonId: salonId,
          ),
          transition: Transition.rightToLeft,
          duration: const Duration(milliseconds: 300),
        );
        // Call refresh callback when returning
        if (onReturn != null) {
          onReturn!();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Profile image with online indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: conversation.imageUrl.isNotEmpty &&
                          (conversation.imageUrl.startsWith('http://') ||
                              conversation.imageUrl.startsWith('https://'))
                      ? NetworkImage(conversation.imageUrl) as ImageProvider
                      : conversation.imageUrl.isNotEmpty
                          ? AssetImage(conversation.imageUrl) as ImageProvider
                          : null,
                  backgroundColor: Colors.grey[200],
                  child: conversation.imageUrl.isEmpty
                      ? const Icon(Icons.person, size: 30, color: Colors.grey)
                      : null,
                ),
                if (conversation.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // Message details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        conversation.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: conversation.unreadCount > 0
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        _formatTime(conversation.time),
                        style: TextStyle(
                          fontSize: 12,
                          color: conversation.unreadCount > 0
                              ? const Color(0xFF6D214F)
                              : Colors.grey,
                          fontWeight: conversation.unreadCount > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          conversation.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: conversation.unreadCount > 0
                                ? Colors.black87
                                : Colors.grey,
                            fontWeight: conversation.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (conversation.unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF6D214F),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 20,
                            minHeight: 20,
                          ),
                          child: Center(
                            child: Text(
                              conversation.unreadCount > 99
                                  ? '99+'
                                  : conversation.unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
