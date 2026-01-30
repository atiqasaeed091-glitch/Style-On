import 'package:flutter/material.dart';
import 'package:myapp/chat_screen/widgets/chat_app_bar.dart';
import 'package:myapp/chat_screen/widgets/message_bubble.dart';
import 'package:myapp/chat_screen/widgets/date_separator.dart';
import 'package:myapp/chat_screen/widgets/message_input.dart';
import 'package:myapp/models/message_model.dart';
import 'package:myapp/models/conversation_model.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/fcm_service.dart';
import 'package:intl/intl.dart';

class OwnerChatScreen extends StatefulWidget {
  final String customerId;
  final String customerName;
  final String? customerImageUrl;
  final String salonId;

  const OwnerChatScreen({
    super.key,
    required this.customerId,
    required this.customerName,
    this.customerImageUrl,
    required this.salonId,
  });

  @override
  State<OwnerChatScreen> createState() => _OwnerChatScreenState();
}

class _OwnerChatScreenState extends State<OwnerChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();
  
  List<MessageModel> _messages = [];
  ConversationModel? _conversation;
  bool _isLoading = true;
  bool _isSending = false;
  String? _customerPhoneNumber;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = _userService.currentUserId;
      if (userId == null) {
        print('No user logged in');
        return;
      }

      // Fetch customer details to get phone number
      try {
        final customer = await _userService.getUserProfile(widget.customerId);
        if (customer != null && mounted) {
          setState(() {
            _customerPhoneNumber = customer.phoneNumber;
          });
        }
      } catch (e) {
        print('Error fetching customer details: $e');
      }

      // Create or get existing conversation
      final conversation = await _chatService.createOrGetConversation(
        customerId: widget.customerId,
        salonId: widget.salonId,
      );

      if (conversation == null) {
        print('Failed to create/get conversation');
        return;
      }

      setState(() {
        _conversation = conversation;
      });

      // Set active conversation for FCM notification suppression
      FCMService().setActiveConversation(conversation.id);

      // Load existing messages
      await _loadMessages();

      // Subscribe to real-time messages
      _chatService.subscribeToMessages(
        conversationId: conversation.id,
        onMessageReceived: (message) async {
          // Only add if message doesn't already exist (prevent duplicates)
          final exists = _messages.any((m) => m.id == message.id);
          if (!exists) {
            setState(() {
              _messages.add(message);
            });
            _scrollToBottom();
            
            // Mark message as read if it's from the customer
            final userId = await _userService.getCurrentUserId();
            if (userId != null && message.senderId != userId) {
              // Mark this specific message as read
              _chatService.markMessagesAsRead(
                conversationId: conversation.id,
                userId: userId,
              );
            }
          }
        },
      );

      // Subscribe to message updates (for read receipts)
      _subscribeToMessageUpdates(conversation.id);

      // Mark messages as read
      await _chatService.markMessagesAsRead(
        conversationId: conversation.id,
        userId: userId,
      );
    } catch (e) {
      print('Error initializing chat: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _subscribeToMessageUpdates(String conversationId) {
    _chatService.subscribeToMessageUpdates(
      conversationId: conversationId,
      onMessageUpdated: (updatedMessage) {
        setState(() {
          final index = _messages.indexWhere((m) => m.id == updatedMessage.id);
          if (index != -1) {
            _messages[index] = updatedMessage;
          }
        });
      },
    );
  }

  Future<void> _loadMessages() async {
    if (_conversation == null) return;

    try {
      final messages = await _chatService.getConversationMessages(_conversation!.id);
      setState(() {
        _messages = messages;
      });
      _scrollToBottom();
    } catch (e) {
      print('Error loading messages: $e');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _conversation == null || _isSending) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final messageText = _messageController.text.trim();
      _messageController.clear();

      final message = await _chatService.sendMessage(
        conversationId: _conversation!.id,
        messageText: messageText,
      );

      if (message != null) {
        // Add message immediately to the list (optimistic update)
        setState(() {
          final exists = _messages.any((m) => m.id == message.id);
          if (!exists) {
            _messages.add(message);
          }
        });
        _scrollToBottom();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to send message'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error sending message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getDateSeparatorText(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'TODAY';
    } else if (messageDate == yesterday) {
      return 'YESTERDAY';
    } else {
      return DateFormat('MMMM d, yyyy').format(date);
    }
  }

  bool _shouldShowDateSeparator(int index) {
    if (index == 0) return true;
    
    final currentMessage = _messages[index];
    final previousMessage = _messages[index - 1];
    
    final currentDate = DateTime(
      currentMessage.createdAt.year,
      currentMessage.createdAt.month,
      currentMessage.createdAt.day,
    );
    final previousDate = DateTime(
      previousMessage.createdAt.year,
      previousMessage.createdAt.month,
      previousMessage.createdAt.day,
    );
    
    return currentDate != previousDate;
  }

  @override
  void dispose() {
    // Clear active conversation when leaving chat
    FCMService().setActiveConversation(null);
    _messageController.dispose();
    _scrollController.dispose();
    _chatService.unsubscribeFromMessages();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: ChatAppBar(
        name: widget.customerName,
        imageUrl: widget.customerImageUrl ?? 'assets/images/default_avatar.png',
        phoneNumber: _customerPhoneNumber,
        showCallButton: false,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B3A62),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No messages yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start a conversation with ${widget.customerName}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            final userId = _userService.currentUserId;
                            final isSent = message.senderId == userId;

                            return Column(
                              children: [
                                if (_shouldShowDateSeparator(index))
                                  DateSeparator(
                                    date: _getDateSeparatorText(message.createdAt),
                                  ),
                                MessageBubble(
                                  message: message.messageText,
                                  time: message.createdAt,
                                  isSent: isSent,
                                  isRead: message.isRead,
                                  senderImageUrl: isSent ? null : widget.customerImageUrl,
                                ),
                              ],
                            );
                          },
                        ),
                ),
                MessageInput(
                  controller: _messageController,
                  onSend: _sendMessage,
                  isEnabled: !_isSending,
                ),
              ],
            ),
    );
  }
}
