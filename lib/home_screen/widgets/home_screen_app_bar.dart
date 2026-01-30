
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/home_controller.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/app_notification_service.dart';
import 'package:myapp/models/app_notification.dart';
import 'package:myapp/saloon_owner_dashboard/notifications_screen.dart';

class HomeScreenAppBar extends StatefulWidget implements PreferredSizeWidget {
  const HomeScreenAppBar({super.key});

  @override
  State<HomeScreenAppBar> createState() => _HomeScreenAppBarState();
  
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HomeScreenAppBarState extends State<HomeScreenAppBar> {
  final UserService _userService = UserService();
  final AppNotificationService _notificationService = AppNotificationService();
  String _userName = 'User';
  String _greeting = 'Good Morning';
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _updateGreeting();
    _loadUnreadCount();
    _notificationService.addListener(_onNotificationsUpdated);
  }

  @override
  void dispose() {
    _notificationService.removeListener(_onNotificationsUpdated);
    super.dispose();
  }

  void _onNotificationsUpdated(List<AppNotification> notifications) {
    if (mounted) {
      _loadUnreadCount();
    }
  }

  Future<void> _loadUnreadCount() async {
    final count = await _notificationService.getUnreadCount();
    if (mounted) {
      setState(() {
        _unreadCount = count;
      });
    }
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      _greeting = 'Good Morning';
    } else if (hour < 17) {
      _greeting = 'Good Afternoon';
    } else {
      _greeting = 'Good Evening';
    }
  }

  Future<void> _loadUserName() async {
    try {
      final userId = await _userService.getCurrentUserId();
      if (userId != null) {
        final userProfile = await _userService.getUserProfile(userId);
        if (userProfile != null && mounted) {
          setState(() {
            _userName = userProfile.name ?? 'User';
          });
        }
      }
    } catch (e) {
      print('Error loading user name: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.put(HomeController());

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _greeting,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _userName,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Chip(
            avatar: const Icon(Icons.location_on, color: Colors.white, size: 16),
            label: Obx(() => Text(
              homeController.userLocation.value, 
              style: const TextStyle(color: Colors.white)
            )),
            backgroundColor: const Color(0xFFB8296D),
            shape: const StadiumBorder(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFB8296D),
                  child: Icon(Icons.notifications, color: Colors.white),
                ),
                if (_unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Center(
                        child: Text(
                          _unreadCount > 99 ? '99+' : _unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
