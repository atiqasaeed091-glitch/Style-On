import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/models/app_notification.dart';
import 'package:uuid/uuid.dart';

class AppNotificationService {
  static final AppNotificationService _instance = AppNotificationService._internal();
  factory AppNotificationService() => _instance;
  AppNotificationService._internal();

  static const String _notificationsKey = 'app_notifications';
  static const String _unreadCountKey = 'unread_notifications_count';
  
  final _uuid = const Uuid();
  
  // Stream controller for real-time updates
  final List<Function(List<AppNotification>)> _listeners = [];

  // Add a listener for notification updates
  void addListener(Function(List<AppNotification>) listener) {
    _listeners.add(listener);
  }

  // Remove a listener
  void removeListener(Function(List<AppNotification>) listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners(List<AppNotification> notifications) {
    for (var listener in _listeners) {
      listener(notifications);
    }
  }

  // Add a new notification
  Future<void> addNotification({
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) async {
    final notification = AppNotification(
      id: _uuid.v4(),
      title: title,
      body: body,
      type: type,
      timestamp: DateTime.now(),
      isRead: false,
      relatedId: relatedId,
    );

    final notifications = await getNotifications();
    notifications.insert(0, notification); // Add to beginning
    
    await _saveNotifications(notifications);
    await _updateUnreadCount();
    _notifyListeners(notifications);
  }

  // Get all notifications
  Future<List<AppNotification>> getNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getString(_notificationsKey);
      
      if (notificationsJson == null) {
        return [];
      }

      final List<dynamic> decoded = json.decode(notificationsJson);
      return decoded.map((json) => AppNotification.fromJson(json)).toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  // Get unread notifications count
  Future<int> getUnreadCount() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => !n.isRead).length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final notifications = await getNotifications();
    final index = notifications.indexWhere((n) => n.id == notificationId);
    
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      await _saveNotifications(notifications);
      await _updateUnreadCount();
      _notifyListeners(notifications);
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    final notifications = await getNotifications();
    final updatedNotifications = notifications.map((n) => n.copyWith(isRead: true)).toList();
    
    await _saveNotifications(updatedNotifications);
    await _updateUnreadCount();
    _notifyListeners(updatedNotifications);
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationsKey);
    await prefs.setInt(_unreadCountKey, 0);
    _notifyListeners([]);
  }

  // Delete a specific notification
  Future<void> deleteNotification(String notificationId) async {
    final notifications = await getNotifications();
    notifications.removeWhere((n) => n.id == notificationId);
    
    await _saveNotifications(notifications);
    await _updateUnreadCount();
    _notifyListeners(notifications);
  }

  // Private helper to save notifications
  Future<void> _saveNotifications(List<AppNotification> notifications) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = json.encode(
        notifications.map((n) => n.toJson()).toList(),
      );
      await prefs.setString(_notificationsKey, notificationsJson);
    } catch (e) {
      print('Error saving notifications: $e');
    }
  }

  // Private helper to update unread count
  Future<void> _updateUnreadCount() async {
    try {
      final count = await getUnreadCount();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_unreadCountKey, count);
    } catch (e) {
      print('Error updating unread count: $e');
    }
  }
}
