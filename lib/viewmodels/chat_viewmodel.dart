import 'package:flutter/material.dart';
import '../models/chat_message_model.dart';
import '../services/chat_service.dart';

/// ViewModel for chat operations — listing conversations and sending messages.
class ChatViewModel extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ChatModel> _chats = [];
  List<ChatMessageModel> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<ChatModel> get chats => _chats;
  List<ChatMessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Listen to user's chat conversations
  void listenToChats(String userId) {
    _isLoading = true;
    notifyListeners();

    _chatService.getUserChats(userId).listen(
      (chats) {
        _chats = chats;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load chats.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Listen to messages in a particular chat
  void listenToMessages(String chatId) {
    _chatService.getMessages(chatId).listen(
      (messages) {
        _messages = messages;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load messages.';
        notifyListeners();
      },
    );
  }

  /// Generate chat ID from two user IDs
  String getChatId(String uid1, String uid2) {
    return _chatService.getChatId(uid1, uid2);
  }

  /// Start or get a chat with another user
  Future<String> startChat({
    required String currentUserId,
    required String currentUserName,
    required String otherUserId,
    required String otherUserName,
  }) async {
    await _chatService.createChat(
      currentUserId: currentUserId,
      currentUserName: currentUserName,
      otherUserId: otherUserId,
      otherUserName: otherUserName,
    );
    return _chatService.getChatId(currentUserId, otherUserId);
  }

  /// Send a text message
  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String text,
    String? imageUrl,
  }) async {
    try {
      await _chatService.sendMessage(
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        receiverId: receiverId,
        text: text,
        imageUrl: imageUrl,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to send message.';
      notifyListeners();
      return false;
    }
  }

  /// Mark all messages as read
  Future<void> markAsRead(String chatId, String userId) async {
    await _chatService.markMessagesAsRead(chatId, userId);
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
