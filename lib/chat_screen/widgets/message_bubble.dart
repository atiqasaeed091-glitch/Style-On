import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final DateTime time;
  final bool isSent;
  final bool isRead;
  final String? senderImageUrl;

  const MessageBubble({
    super.key,
    required this.message,
    required this.time,
    required this.isSent,
    this.isRead = false,
    this.senderImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSent) ...[
            CircleAvatar(
              backgroundImage: senderImageUrl != null &&
                      senderImageUrl!.isNotEmpty &&
                      (senderImageUrl!.startsWith('http://') ||
                          senderImageUrl!.startsWith('https://'))
                  ? NetworkImage(senderImageUrl!) as ImageProvider
                  : senderImageUrl != null && senderImageUrl!.isNotEmpty
                      ? AssetImage(senderImageUrl!) as ImageProvider
                      : null,
              backgroundColor: const Color(0xFFE8B4D4),
              radius: 16,
              child: senderImageUrl == null || senderImageUrl!.isEmpty
                  ? const Icon(Icons.person, size: 16, color: Color(0xFF6D214F))
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSent
                    ? const Color(0xFF6D214F)
                    : const Color(0xFF2C3E50),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('h:mm a').format(time),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      // Show read receipt only for sent messages
                      if (isSent) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.done_all,
                          size: 14,
                          color: isRead ? Colors.lightBlueAccent : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
