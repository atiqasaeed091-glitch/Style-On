import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/messages_screen/widgets/messages_app_bar.dart';
import 'package:myapp/messages_screen/widgets/empty_messages_view.dart';
import 'package:myapp/models/chat_conversation.dart';
import 'package:myapp/models/conversation_model.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_chat_tile.dart';

class SalonOwnerMessagesScreen extends StatefulWidget {
  const SalonOwnerMessagesScreen({super.key});

  @override
  State<SalonOwnerMessagesScreen> createState() => _SalonOwnerMessagesScreenState();
}

class _SalonOwnerMessagesScreenState extends State<SalonOwnerMessagesScreen> with WidgetsBindingObserver {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();
  final SalonService _salonService = SalonService();
  
  List<ChatConversation> _conversations = [];
  bool _isLoading = true;
  String? _salonId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAndLoadConversations();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refresh when app comes to foreground
    if (state == AppLifecycleState.resumed) {
      print('🔄 App resumed - refreshing salon conversations');
      _loadConversations();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chatService.unsubscribeFromConversations();
    super.dispose();
  }

  void _refreshConversations() {
    print('🔄 Refreshing salon conversations after returning from chat');
    _loadConversations();
  }

  Future<void> _initializeAndLoadConversations() async {
    // First get the salon ID
    final userId = _userService.currentUserId;
    if (userId == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final salon = await _salonService.getSalonByOwnerId(userId);
    if (salon == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _salonId = salon.id;
    });

    await _loadConversations();
    _subscribeToConversationUpdates();
  }

  Future<void> _loadConversations() async {
    if (_salonId == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get all conversations for this salon
      final conversationModels = await _chatService.getSalonConversations(_salonId!);
      
      // Convert ConversationModel to ChatConversation (UI model)
      final conversations = await Future.wait(
        conversationModels.map((conv) async {
          // Get customer details
          final customerDetails = await _getCustomerDetails(conv.customerId);
          
          // Get unread count (messages from customer that salon hasn't read)
          final unreadCount = await _chatService.getUnreadMessageCount(
            conversationId: conv.id,
            userId: _userService.currentUserId!,
          );

          return ChatConversation(
            id: conv.id,
            salonId: conv.customerId, // Using customerId as identifier for navigation
            name: customerDetails['name'] ?? 'Unknown Customer',
            imageUrl: customerDetails['image_url'] ?? 'assets/images/default_avatar.png',
            lastMessage: conv.lastMessage ?? 'No messages yet',
            time: conv.lastMessageAt ?? conv.createdAt,
            unreadCount: unreadCount,
            isOnline: false, // Can be enhanced with online status tracking
          );
        }),
      );

      setState(() {
        _conversations = conversations;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading salon conversations: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _getCustomerDetails(String customerId) async {
    try {
      print('🔍 [Messages] Fetching customer details for: $customerId');
      final supabase = Supabase.instance.client;
      
      final response = await supabase
          .from('users')
          .select('name, profile_image_url')
          .eq('id', customerId)
          .maybeSingle();

      print('📋 [Messages] Customer query response: $response');

      if (response != null) {
        final result = {
          'name': response['name'] ?? 'Unknown Customer',
          'image_url': response['profile_image_url'],
        };
        print('✅ [Messages] Customer details: ${result['name']}, image: ${result['image_url'] != null ? 'has image' : 'no image'}');
        return result;
      } else {
        print('⚠️ [Messages] No customer found with ID: $customerId');
      }
    } catch (e) {
      print('❌ [Messages] Error getting customer details: $e');
    }
    
    return {
      'name': 'Unknown Customer',
      'image_url': null,
    };
  }

  void _subscribeToConversationUpdates() {
    if (_salonId == null) return;

    print('🔔 Setting up salon owner conversation list real-time updates');

    _chatService.subscribeToConversations(
      salonId: _salonId,
      onConversationUpdated: (conversation) {
        print('📨 Salon conversation updated in real-time');
        // Update the specific conversation without full reload
        _updateConversationInList(conversation);
      },
    );
  }

  Future<void> _updateConversationInList(ConversationModel conversation) async {
    try {
      final userId = _userService.currentUserId;
      if (userId == null) return;

      // Get customer details
      final customerDetails = await _getCustomerDetails(conversation.customerId);
      
      // Get unread count
      final unreadCount = await _chatService.getUnreadMessageCount(
        conversationId: conversation.id,
        userId: userId,
      );

      final updatedConversation = ChatConversation(
        id: conversation.id,
        salonId: conversation.customerId,
        name: customerDetails['name'] ?? 'Unknown Customer',
        imageUrl: customerDetails['image_url'] ?? 'assets/images/default_avatar.png',
        lastMessage: conversation.lastMessage ?? 'No messages yet',
        time: conversation.lastMessageAt ?? conversation.createdAt,
        unreadCount: unreadCount,
        isOnline: false,
      );

      setState(() {
        final index = _conversations.indexWhere((c) => c.id == conversation.id);
        if (index != -1) {
          // Update existing conversation
          _conversations[index] = updatedConversation;
          // Sort by most recent
          _conversations.sort((a, b) => b.time.compareTo(a.time));
        } else {
          // New conversation - add it
          _conversations.insert(0, updatedConversation);
        }
      });
    } catch (e) {
      print('Error updating salon conversation: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: const MessagesAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B3A62),
              ),
            )
          : _conversations.isEmpty
              ? const EmptyMessagesView()
              : RefreshIndicator(
                  onRefresh: _loadConversations,
                  color: const Color(0xFF8B3A62),
                  child: ListView.separated(
                    padding: EdgeInsets.only(top: kToolbarHeight + MediaQuery.of(context).padding.top),
                    itemCount: _conversations.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 76,
                      color: Colors.grey[200],
                    ),
                    itemBuilder: (context, index) {
                      return OwnerChatTile(
                        conversation: _conversations[index],
                        salonId: _salonId!,
                        onReturn: _refreshConversations,
                      );
                    },
                  ),
                ),
    );
  }
}
