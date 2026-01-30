import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:myapp/services/notification/notification_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/services/notification/app_notification_service.dart';
import 'package:get_storage/get_storage.dart';

/// Handle background messages (when app is terminated)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 [FCM Background] Handling background message: ${message.messageId}');
  print('📨 [FCM Background] Title: ${message.notification?.title}');
  print('📨 [FCM Background] Body: ${message.notification?.body}');
}

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final SupabaseClient _supabase = Supabase.instance.client;
  final GetStorage _storage = GetStorage();

  bool _isInitialized = false;
  String? _fcmToken;
  String? _activeConversationId; // Track which conversation user is currently viewing
  
  static const String _fcmTokenKey = 'fcm_token';

  /// Initialize FCM
  Future<void> initialize() async {
    if (_isInitialized) return;

    print('🔔 [FCM] Initializing Firebase Cloud Messaging...');

    // Request permission for iOS (Android auto-grants)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 [FCM] Permission status: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ [FCM] User granted permission');
      
      // Check if we have a cached token
      String? cachedToken = _storage.read(_fcmTokenKey);
      
      // Get FCM token
      _fcmToken = await _firebaseMessaging.getToken();
      print('🔑 [FCM] Token: $_fcmToken');
      
      // Cache the token locally
      if (_fcmToken != null) {
        _storage.write(_fcmTokenKey, _fcmToken);
        print('💾 [FCM] Token cached locally');
      }

      // Save token to Supabase if it's new or different from cached
      if (_fcmToken != null && _fcmToken != cachedToken) {
        print('🔄 [FCM] Token changed, updating Supabase...');
        await _saveFCMTokenToSupabase(_fcmToken!);
      } else if (_fcmToken != null) {
        print('✅ [FCM] Using cached token');
      }

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        print('🔄 [FCM] Token refreshed: $newToken');
        _fcmToken = newToken;
        // Update cache
        _storage.write(_fcmTokenKey, newToken);
        // Update Supabase
        _saveFCMTokenToSupabase(newToken);
      });

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Check if app was opened from a notification
      RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        print('🔔 [FCM] App opened from notification');
        _handleNotificationTap(initialMessage);
      }

      _isInitialized = true;
      print('✅ [FCM] Initialized successfully');
    } else {
      print('❌ [FCM] User declined permission');
    }
  }

  /// Save FCM token to Supabase
  Future<void> _saveFCMTokenToSupabase(String token) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        print('❌ [FCM] No user logged in, cannot save token');
        return;
      }

      print('💾 [FCM] Saving token to Supabase for user: $userId');

      await _supabase.from('users').update({
        'fcm_token': token,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      print('✅ [FCM] Token saved to Supabase');
    } catch (e) {
      print('❌ [FCM] Error saving token: $e');
    }
  }

  /// Refresh FCM token for logged-in user
  /// Call this after login to ensure token is saved
  Future<void> refreshToken() async {
    try {
      print('🔄 [FCM] Refreshing token for logged-in user...');
      
      // Get current FCM token
      final token = await _firebaseMessaging.getToken();
      
      if (token != null) {
        _fcmToken = token;
        print('🔑 [FCM] Token retrieved: $token');
        
        // Save to Supabase
        await _saveFCMTokenToSupabase(token);
        
        // Update cache
        _storage.write(_fcmTokenKey, token);
      } else {
        print('❌ [FCM] Failed to get token');
      }
    } catch (e) {
      print('❌ [FCM] Error refreshing token: $e');
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('📨 Foreground message received: ${message.notification?.title}');
    
    final notificationType = message.data['type'] ?? 'general';
    final relatedId = message.data['booking_id'] ?? message.data['conversation_id'];
    
    // Save notification to cache
    final appNotificationService = AppNotificationService();
    appNotificationService.addNotification(
      title: message.notification?.title ?? 'New Notification',
      body: message.notification?.body ?? '',
      type: notificationType,
      relatedId: relatedId,
    );
    
    // Check if this is a booking notification
    if (notificationType == 'booking') {
      final bookingId = message.data['booking_id'];
      print('🎉 New booking notification! Booking ID: $bookingId');
      
      // Show local notification for booking
      _showLocalNotification(
        title: message.notification?.title ?? 'New Booking',
        body: message.notification?.body ?? 'You have a new booking',
        payload: bookingId,
        isBooking: true,
      );
    } else {
      // Handle message notifications
      final conversationId = message.data['conversation_id'];
      
      // Only show notification if not in active conversation
      if (_activeConversationId == null || _activeConversationId != conversationId) {
        _showLocalNotification(
          title: message.notification?.title ?? 'New Message',
          body: message.notification?.body ?? '',
          payload: conversationId,
          isBooking: false,
        );
      } else {
        print('🔕 Suppressing notification - user is in active conversation');
      }
    }
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('👆 [FCM] Notification tapped');
    print('   Data: ${message.data}');

    final notificationType = message.data['type'] ?? 'message';
    
    if (notificationType == 'booking') {
      final bookingId = message.data['booking_id'];
      if (bookingId != null) {
        print('🎉 [FCM] Opening booking details: $bookingId');
        // TODO: Navigate to salon owner bookings screen
        // Get.toNamed('/salon-bookings', arguments: {'bookingId': bookingId});
      }
    } else {
      final conversationId = message.data['conversation_id'];
      if (conversationId != null) {
        print('🔔 [FCM] Opening conversation: $conversationId');
        // TODO: Navigate to chat screen
        // Get.toNamed('/chat', arguments: {'conversationId': conversationId});
      }
    }
  }

  /// Set the currently active conversation
  /// Call this when user opens a chat to suppress notifications for that conversation
  void setActiveConversation(String? conversationId) {
    _activeConversationId = conversationId;
    if (conversationId != null) {
      print('🔔 [FCM] Active conversation set: $conversationId');
    } else {
      print('🔔 [FCM] Active conversation cleared');
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
    bool isBooking = false,
  }) async {
    // Use different channel based on notification type
    final channelId = isBooking ? 'booking_notifications' : 'chat_messages';
    final channelName = isBooking ? 'Booking Notifications' : 'Chat Messages';
    final channelDescription = isBooking 
        ? 'Notifications for new bookings and orders'
        : 'Notifications for new chat messages';
    
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: isBooking ? '@mipmap/ic_launcher' : '@mipmap/ic_launcher',
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Get current FCM token
  String? get fcmToken => _fcmToken;

  /// Delete FCM token from Supabase and cache (on logout)
  Future<void> deleteFCMToken() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      print('🗑️ [FCM] Deleting FCM token...');

      // Delete from Supabase
      await _supabase.from('users').update({
        'fcm_token': null,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      // Clear cached token
      _storage.remove(_fcmTokenKey);
      
      // Reset local token
      _fcmToken = null;
      
      // Delete FCM token from Firebase
      await _firebaseMessaging.deleteToken();

      print('✅ [FCM] Token deleted from Supabase and cache');
    } catch (e) {
      print('❌ [FCM] Error deleting token: $e');
    }
  }
}
