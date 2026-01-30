import 'package:get/get.dart';
import 'package:myapp/models/conversation_model.dart';
import 'package:myapp/models/message_model.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/services/user/user_service.dart';

class ChatViewModel extends GetxController {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  // Observables
  final _isLoading = false.obs;
  final _errorMessage = ''.obs;
  final _conversations = <ConversationModel>[].obs;
  final _messages = <MessageModel>[].obs;
  final _currentConversation = Rxn<ConversationModel>();
  final _messageText = ''.obs;

  // Getters
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get messages => _messages;
  ConversationModel? get currentConversation => _currentConversation.value;
  String get messageText => _messageText.value;

  // Setter
  void setMessageText(String text) => _messageText.value = text;

  @override
  void onClose() {
    // Cleanup subscriptions
    _chatService.dispose();
    super.onClose();
  }

  /// Create or get conversation with salon
  Future<bool> createOrGetConversation({
    required String customerId,
    required String salonId,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final conversation = await _chatService.createOrGetConversation(
        customerId: customerId,
        salonId: salonId,
      );

      if (conversation != null) {
        _currentConversation.value = conversation;
        await loadConversationMessages(conversation.id);
        _subscribeToMessages(conversation.id);
        _isLoading.value = false;
        return true;
      } else {
        _errorMessage.value = 'Failed to create conversation';
        _isLoading.value = false;
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Load customer conversations
  Future<void> loadCustomerConversations(String customerId) async {
    try {
      _isLoading.value = true;
      final convs = await _chatService.getCustomerConversations(customerId);
      _conversations.assignAll(convs);
      
      // Subscribe to conversation updates
      _chatService.subscribeToConversations(
        customerId: customerId,
        onConversationUpdated: _handleConversationUpdate,
      );
      
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading conversations: $e';
      _isLoading.value = false;
    }
  }

  /// Load salon conversations
  Future<void> loadSalonConversations(String salonId) async {
    try {
      _isLoading.value = true;
      final convs = await _chatService.getSalonConversations(salonId);
      _conversations.assignAll(convs);
      
      // Subscribe to conversation updates
      _chatService.subscribeToConversations(
        salonId: salonId,
        onConversationUpdated: _handleConversationUpdate,
      );
      
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading salon conversations: $e';
      _isLoading.value = false;
    }
  }

  /// Load messages for a conversation
  Future<void> loadConversationMessages(String conversationId) async {
    try {
      _isLoading.value = true;
      final msgs = await _chatService.getConversationMessages(conversationId);
      _messages.assignAll(msgs);
      
      // Mark messages as read
      final userId = _userService.currentUserId;
      if (userId != null) {
        await _chatService.markMessagesAsRead(
          conversationId: conversationId,
          userId: userId,
        );
      }
      
      _isLoading.value = false;
    } catch (e) {
      _errorMessage.value = 'Error loading messages: $e';
      _isLoading.value = false;
    }
  }

  /// Send a message
  Future<bool> sendMessage() async {
    if (_messageText.value.trim().isEmpty) {
      _errorMessage.value = 'Message cannot be empty';
      return false;
    }

    if (_currentConversation.value == null) {
      _errorMessage.value = 'No conversation selected';
      return false;
    }

    try {
      final message = await _chatService.sendMessage(
        conversationId: _currentConversation.value!.id,
        messageText: _messageText.value.trim(),
      );

      if (message != null) {
        // Message will be added via real-time subscription
        _messageText.value = '';
        return true;
      } else {
        _errorMessage.value = 'Failed to send message';
        return false;
      }
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      return false;
    }
  }

  /// Subscribe to real-time messages
  void _subscribeToMessages(String conversationId) {
    _chatService.subscribeToMessages(
      conversationId: conversationId,
      onMessageReceived: (message) {
        // Add new message to the list
        _messages.add(message);
        
        // Mark as read if not the sender
        final userId = _userService.currentUserId;
        if (userId != null && message.senderId != userId) {
          _chatService.markMessagesAsRead(
            conversationId: conversationId,
            userId: userId,
          );
        }
      },
    );
  }

  /// Handle conversation updates
  void _handleConversationUpdate(ConversationModel conversation) {
    final index = _conversations.indexWhere((c) => c.id == conversation.id);
    
    if (index != -1) {
      // Update existing conversation
      _conversations[index] = conversation;
    } else {
      // Add new conversation
      _conversations.insert(0, conversation);
    }
  }

  /// Set current conversation
  void setCurrentConversation(ConversationModel conversation) {
    _currentConversation.value = conversation;
    loadConversationMessages(conversation.id);
    _subscribeToMessages(conversation.id);
  }

  /// Clear current conversation
  void clearCurrentConversation() {
    _chatService.unsubscribeFromMessages();
    _currentConversation.value = null;
    _messages.clear();
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }
}
