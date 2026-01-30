import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/messages_screen/widgets/messages_app_bar.dart';
import 'package:myapp/messages_screen/widgets/chat_tile.dart';
import 'package:myapp/messages_screen/widgets/empty_messages_view.dart';
import 'package:myapp/models/chat_conversation.dart';
import 'package:myapp/models/conversation_model.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/services/user/user_service.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with WidgetsBindingObserver {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();
  
  List<ChatConversation> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadConversations();
    _subscribeToConversationUpdates();
    // FCM handles background notifications - no need for global WebSocket subscription
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refresh when app comes to foreground
    if (state == AppLifecycleState.resumed) {
      print('🔄 App resumed - refreshing conversations');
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
    print('🔄 Refreshing conversations after returning from chat');
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = _userService.currentUserId;
      if (userId == null) {
        print('No user logged in');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Get all conversations for the current user (customer)
      final conversationModels = await _chatService.getCustomerConversations(userId);
      
      // Convert ConversationModel to ChatConversation (UI model)
      final conversations = await Future.wait(
        conversationModels.map((conv) async {
          // Get salon details
          final salonDetails = await _getSalonDetails(conv.salonId);
          
          // Get unread count
          final unreadCount = await _chatService.getUnreadMessageCount(
            conversationId: conv.id,
            userId: userId,
          );

          return ChatConversation(
            id: conv.id,
            salonId: conv.salonId,
            name: salonDetails['name'] ?? 'Unknown Salon',
            imageUrl: salonDetails['image_url'] ?? 'assets/images/barber1.jpeg',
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
      print('Error loading conversations: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _getSalonDetails(String salonId) async {
    try {
      // Import Supabase at the top of the file
      final supabase = Supabase.instance.client;
      
      final response = await supabase
          .from('salons')
          .select('name, tagline, salon_image_url')
          .eq('id', salonId)
          .maybeSingle();

      if (response != null) {
        return {
          'name': response['tagline'] ?? response['name'] ?? 'Unknown Salon',
          'image_url': response['salon_image_url'],
        };
      }
    } catch (e) {
      print('Error getting salon details: $e');
    }
    
    return {
      'name': 'Unknown Salon',
      'image_url': null,
    };
  }

  void _subscribeToConversationUpdates() {
    final userId = _userService.currentUserId;
    if (userId == null) return;

    print('🔔 Setting up conversation list real-time updates');

    _chatService.subscribeToConversations(
      customerId: userId,
      onConversationUpdated: (conversation) {
        print('📨 Conversation updated in real-time');
        // Update the specific conversation without full reload
        _updateConversationInList(conversation);
      },
    );
  }

  Future<void> _updateConversationInList(ConversationModel conversation) async {
    try {
      final userId = _userService.currentUserId;
      if (userId == null) return;

      // Get salon details
      final salonDetails = await _getSalonDetails(conversation.salonId);
      
      // Get unread count
      final unreadCount = await _chatService.getUnreadMessageCount(
        conversationId: conversation.id,
        userId: userId,
      );

      final updatedConversation = ChatConversation(
        id: conversation.id,
        salonId: conversation.salonId,
        name: salonDetails['name'] ?? 'Unknown Salon',
        imageUrl: salonDetails['image_url'] ?? 'assets/images/barber1.jpeg',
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
      print('Error updating conversation: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                    itemCount: _conversations.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 76,
                      color: Colors.grey[200],
                    ),
                    itemBuilder: (context, index) {
                      return ChatTile(
                        conversation: _conversations[index],
                        onReturn: _refreshConversations,
                      );
                    },
                  ),
                ),
    );
  }
}
