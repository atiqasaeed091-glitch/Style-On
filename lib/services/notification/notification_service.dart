import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    print('🔔 [NotificationService] Initializing...');

    // Android initialization settings
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings (for future use)
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize with callback for when notification is tapped
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for chat messages
    await _createNotificationChannels();

    _isInitialized = true;
    print('✅ [NotificationService] Initialized successfully');
  }

  /// Create notification channels
  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel chatChannel = AndroidNotificationChannel(
      'chat_messages', // Channel ID
      'Chat Messages', // Channel name
      description: 'Notifications for new chat messages',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    const AndroidNotificationChannel bookingChannel = AndroidNotificationChannel(
      'booking_notifications', // Channel ID
      'Booking Notifications', // Channel name
      description: 'Notifications for new bookings and orders',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    final androidImplementation = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.createNotificationChannel(chatChannel);
    await androidImplementation?.createNotificationChannel(bookingChannel);

    print('✅ [NotificationService] Notification channels created');
  }

  /// Request notification permissions (Android 13+)
  Future<bool> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      print('🔔 [NotificationService] Permission granted: $granted');
      return granted ?? false;
    }

    return true; // For older Android versions
  }

  /// Show chat message notification
  Future<void> showChatNotification({
    required String conversationId,
    required String salonName,
    required String message,
    required String senderName,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    print('🔔 [NotificationService] Showing notification for: $salonName');

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(''),
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    // Use conversation ID as notification ID to group messages from same conversation
    final int notificationId = conversationId.hashCode;

    await _notifications.show(
      notificationId,
      salonName, // Title
      message, // Body
      notificationDetails,
      payload: conversationId, // Pass conversation ID for navigation
    );

    print('✅ [NotificationService] Notification shown');
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    final String? conversationId = response.payload;
    
    if (conversationId != null) {
      print('🔔 [NotificationService] Notification tapped, conversation: $conversationId');
      
      // Navigate to chat screen
      // We'll use GetX navigation to open the chat
      Get.toNamed('/chat', arguments: {'conversationId': conversationId});
    }
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    print('🔔 [NotificationService] All notifications cancelled');
  }

  /// Cancel specific notification
  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
    print('🔔 [NotificationService] Notification $id cancelled');
  }
}
