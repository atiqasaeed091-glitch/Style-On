import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String name;
  final String imageUrl;
  final String? phoneNumber;
  final bool showCallButton;

  const ChatAppBar({
    super.key,
    required this.name,
    required this.imageUrl,
    this.phoneNumber,
    this.showCallButton = true,
  });

  Future<void> _makePhoneCall() async {
    if (phoneNumber == null || phoneNumber!.isEmpty) {
      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    
    try {
      await launchUrl(
        phoneUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      print('Error launching phone dialer: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF6D214F),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          CircleAvatar(
            backgroundImage: imageUrl.isNotEmpty &&
                    (imageUrl.startsWith('http://') ||
                        imageUrl.startsWith('https://'))
                ? NetworkImage(imageUrl) as ImageProvider
                : imageUrl.isNotEmpty
                    ? AssetImage(imageUrl) as ImageProvider
                    : null,
            backgroundColor: Colors.grey[200],
            radius: 20,
            child: imageUrl.isEmpty
                ? const Icon(Icons.person, size: 20, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: showCallButton
          ? [
              IconButton(
                icon: const Icon(Icons.call, color: Colors.white),
                onPressed: phoneNumber != null && phoneNumber!.isNotEmpty 
                    ? _makePhoneCall 
                    : null,
              ),
            ]
          : [],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
