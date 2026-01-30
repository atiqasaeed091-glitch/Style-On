import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/conversation_model.dart';
import 'package:myapp/models/message_model.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/notification_service.dart';

class ChatService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserService _userService = UserService();
  final NotificationService _notificationService = NotificationService();
  
  // Real-time subscriptions
  RealtimeChannel? _messagesChannel;
  RealtimeChannel? _conversationsChannel;
  RealtimeChannel? _globalMessagesChannel; // For global background notifications
  
  // Track if app is in foreground
  bool _isAppInForeground = true;

  /// Create or get existing conversation between customer and salon
  Future<ConversationModel?> createOrGetConversation({
    required String customerId,
    required String salonId,
  }) async {
    try {
      // Try to get existing conversation
      final existing = await _supabase
          .from('conversations')
          .select()
          .eq('customer_id', customerId)
          .eq('salon_id', salonId)
          .maybeSingle();

      if (existing != null) {
        return ConversationModel.fromJson(existing);
      }

      // Create new conversation
      final response = await _supabase.from('conversations').insert({
        'customer_id': customerId,
        'salon_id': salonId,
      }).select().single();

      return ConversationModel.fromJson(response);
    } catch (e) {
      print('Error creating/getting conversation: $e');
      return null;
    }
  }

  /// Get all conversations for a customer
  Future<List<ConversationModel>> getCustomerConversations(String customerId) async {
    try {
      final response = await _supabase
          .from('conversations')
          .select()
          .eq('customer_id', customerId)
          .order('last_message_at', ascending: false);

      return (response as List)
          .map((conv) => ConversationModel.fromJson(conv))
          .toList();
    } catch (e) {
      print('Error getting customer conversations: $e');
      return [];
    }
  }

  /// Get all conversations for a salon
  Future<List<ConversationModel>> getSalonConversations(String salonId) async {
    try {
      final response = await _supabase
          .from('conversations')
          .select()
          .eq('salon_id', salonId)
          .order('last_message_at', ascending: false);

      return (response as List)
          .map((conv) => ConversationModel.fromJson(conv))
          .toList();
    } catch (e) {
      print('Error getting salon conversations: $e');
      return [];
    }
  }

  /// Get messages for a conversation
  Future<List<MessageModel>> getConversationMessages(String conversationId) async {
    try {
      final response = await _supabase
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((msg) => MessageModel.fromJson(msg))
          .toList();
    } catch (e) {
      print('Error getting conversation messages: $e');
      return [];
    }
  }

  /// Send a message
  Future<MessageModel?> sendMessage({
    required String conversationId,
    required String messageText,
  }) async {
    try {
      print('📤 [ChatService] Sending message...');
      print('   Conversation ID: $conversationId');
      print('   Message: $messageText');
      
      final userId = await _userService.getCurrentUserId();
      print('   User ID: $userId');
      
      if (userId == null) {
        print('❌ [ChatService] No user logged in');
        return null;
      }

      print('💾 [ChatService] Inserting message into database...');
      final response = await _supabase.from('messages').insert({
        'conversation_id': conversationId,
        'sender_id': userId,
        'message_text': messageText,
        'is_read': false,
      }).select().single();

      print('✅ [ChatService] Message sent successfully');
      return MessageModel.fromJson(response);
    } catch (e) {
      print('❌ [ChatService] Error sending message: $e');
      return null;
    }
  }

  /// Mark messages as read
  Future<bool> markMessagesAsRead({
    required String conversationId,
    required String userId,
  }) async {
    try {
      await _supabase
          .from('messages')
          .update({'is_read': true})
          .eq('conversation_id', conversationId)
          .neq('sender_id', userId);

      return true;
    } catch (e) {
      print('Error marking messages as read: $e');
      return false;
    }
  }

  /// Get unread message count for a conversation
  Future<int> getUnreadMessageCount({
    required String conversationId,
    required String userId,
  }) async {
    try {
      final response = await _supabase
          .from('messages')
          .select('id')
          .eq('conversation_id', conversationId)
          .eq('is_read', false)
          .neq('sender_id', userId);

      return (response as List).length;
    } catch (e) {
      print('Error getting unread message count: $e');
      return 0;
    }
  }

  /// Subscribe to new messages in a conversation (Real-time)
  void subscribeToMessages({
    required String conversationId,
    required Function(MessageModel) onMessageReceived,
  }) {
    // Unsubscribe from previous channel if exists
    unsubscribeFromMessages();

    print('🔔 Setting up real-time subscription for conversation: $conversationId');

    _messagesChannel = _supabase
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) async {
            print('📨 Real-time message received!');
            print('Payload: ${payload.newRecord}');
            try {
              final message = MessageModel.fromJson(payload.newRecord);
              print('✅ Message parsed successfully: ${message.messageText}');
              
              // Just call the callback - FCM handles background notifications
              onMessageReceived(message);
            } catch (e) {
              print('❌ Error parsing message: $e');
            }
          },
        )
        .subscribe((status, error) {
          print('📡 Subscription status: $status');
          if (error != null) {
            print('❌ Subscription error: $error');
          }
        });

    print('✅ Subscribed to messages for conversation: $conversationId');
  }

  /// Subscribe to message updates (for read receipts)
  RealtimeChannel? _messageUpdatesChannel;
  
  void subscribeToMessageUpdates({
    required String conversationId,
    required Function(MessageModel) onMessageUpdated,
  }) {
    // Unsubscribe from previous channel if exists
    if (_messageUpdatesChannel != null) {
      _supabase.removeChannel(_messageUpdatesChannel!);
      _messageUpdatesChannel = null;
    }

    print('🔔 Setting up real-time subscription for message updates: $conversationId');

    _messageUpdatesChannel = _supabase
        .channel('message_updates:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            print('📨 Message updated in real-time!');
            print('Payload: ${payload.newRecord}');
            try {
              final message = MessageModel.fromJson(payload.newRecord);
              print('✅ Message update parsed successfully');
              onMessageUpdated(message);
            } catch (e) {
              print('❌ Error parsing message update: $e');
            }
          },
        )
        .subscribe((status, error) {
          print('📡 Message updates subscription status: $status');
          if (error != null) {
            print('❌ Subscription error: $error');
          }
        });

    print('✅ Subscribed to message updates for conversation: $conversationId');
  }

  /// Subscribe to conversation updates (Real-time)
  void subscribeToConversations({
    String? customerId,
    String? salonId,
    required Function(ConversationModel) onConversationUpdated,
  }) {
    // Unsubscribe from previous channel if exists
    unsubscribeFromConversations();

    String channelName = 'conversations';
    if (customerId != null) {
      channelName += ':customer:$customerId';
    } else if (salonId != null) {
      channelName += ':salon:$salonId';
    }

    _conversationsChannel = _supabase
        .channel(channelName)
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversations',
          callback: (payload) {
            if (payload.newRecord.isNotEmpty) {
              final conversation = ConversationModel.fromJson(payload.newRecord);
              
              // Filter by customer or salon if specified
              if (customerId != null && conversation.customerId == customerId) {
                onConversationUpdated(conversation);
              } else if (salonId != null && conversation.salonId == salonId) {
                onConversationUpdated(conversation);
              } else if (customerId == null && salonId == null) {
                onConversationUpdated(conversation);
              }
            }
          },
        )
        .subscribe();

    print('Subscribed to conversations: $channelName');
  }

  /// Subscribe to ALL messages for current user (for background notifications)
  /// This works from any screen, not just when a specific chat is open
  void subscribeToAllMessagesForNotifications(String userId) {
    // Unsubscribe from previous global channel if exists
    if (_globalMessagesChannel != null) {
      _supabase.removeChannel(_globalMessagesChannel!);
      _globalMessagesChannel = null;
    }

    print('🔔 [Global Notifications] Setting up subscription for user: $userId');

    _globalMessagesChannel = _supabase
        .channel('global_messages_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            print('📨 [Global] New message received!');
            try {
              final message = MessageModel.fromJson(payload.newRecord);
              
              // Only show notification if:
              // 1. App is in background
              // 2. Message is from another user (not sent by current user)
              final isFromOtherUser = message.senderId != userId;
              
              print('🔍 [Global Notification Check]');
              print('   Message from: ${message.senderId}');
              print('   Current user: $userId');
              print('   Is from other user: $isFromOtherUser');
              print('   App in foreground: $_isAppInForeground');
              print('   Should show notification: ${!_isAppInForeground && isFromOtherUser}');
              
              if (!_isAppInForeground && isFromOtherUser) {
                print('🔔 [Global] Showing notification...');
                await _showMessageNotification(message, message.conversationId);
              } else {
                print('❌ [Global] Skipping notification (foreground or self-message)');
              }
            } catch (e) {
              print('❌ [Global] Error processing message: $e');
            }
          },
        )
        .subscribe((status, error) {
          print('📡 [Global] Subscription status: $status');
          if (error != null) {
            print('❌ [Global] Subscription error: $error');
          }
        });

    print('✅ [Global] Subscribed to all messages for user: $userId');
  }

  /// Unsubscribe from messages
  void unsubscribeFromMessages() {
    if (_messagesChannel != null) {
      _supabase.removeChannel(_messagesChannel!);
      _messagesChannel = null;
      print('Unsubscribed from messages');
    }
    if (_messageUpdatesChannel != null) {
      _supabase.removeChannel(_messageUpdatesChannel!);
      _messageUpdatesChannel = null;
      print('Unsubscribed from message updates');
    }
  }

  /// Unsubscribe from conversations
  void unsubscribeFromConversations() {
    if (_conversationsChannel != null) {
      _supabase.removeChannel(_conversationsChannel!);
      _conversationsChannel = null;
      print('Unsubscribed from conversations');
    }
  }

  /// Unsubscribe from all real-time updates
  void unsubscribeAll() {
    unsubscribeFromMessages();
    unsubscribeFromConversations();
  }
  
  /// Set app foreground state
  void setAppForegroundState(bool isForeground) {
    _isAppInForeground = isForeground;
    print('📱 [ChatService] App foreground state: $isForeground');
  }
  
  /// Show notification for new message
  Future<void> _showMessageNotification(MessageModel message, String conversationId) async {
    try {
      // Get conversation details to show salon name
      final conversation = await _supabase
          .from('conversations')
          .select('*, salons(name)')
          .eq('id', conversationId)
          .single();
      
      final salonName = conversation['salons']?['name'] ?? 'Salon';
      
      await _notificationService.showChatNotification(
        conversationId: conversationId,
        salonName: salonName,
        message: message.messageText,
        senderName: salonName,
      );
      
      print('✅ [ChatService] Notification shown for message from $salonName');
    } catch (e) {
      print('❌ [ChatService] Error showing notification: $e');
    }
  }

  /// Dispose and cleanup all subscriptions
  void dispose() {
    unsubscribeFromMessages();
    unsubscribeFromConversations();
  }
}
