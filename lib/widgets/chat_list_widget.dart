import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/chat_message_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../views/chat/chat_screen.dart';
import 'loading_widget.dart';

/// Displays a list of chat conversations for the current user.
class ChatListWidget extends StatelessWidget {
  const ChatListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatViewModel>(
      builder: (context, chatVM, child) {
        if (chatVM.isLoading) {
          return const LoadingWidget(message: 'Loading chats...');
        }

        if (chatVM.chats.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.chat_bubble_outline,
            title: 'No conversations yet',
            subtitle: 'Start a chat with a service provider or customer.',
          );
        }

        final currentUserId =
            context.read<AuthViewModel>().currentUser?.uid ?? '';

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: chatVM.chats.length,
          itemBuilder: (context, index) {
            final chat = chatVM.chats[index];
            return _ChatTile(
              chat: chat,
              currentUserId: currentUserId,
            );
          },
        );
      },
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatModel chat;
  final String currentUserId;

  const _ChatTile({
    required this.chat,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    // Get the other participant's name
    final otherUserId =
        chat.participants.firstWhere((id) => id != currentUserId, orElse: () => '');
    final otherUserName =
        chat.participantNames[otherUserId] ?? 'Unknown';

    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('MMM d');
    final now = DateTime.now();
    final isToday = chat.lastMessageTime.day == now.day &&
        chat.lastMessageTime.month == now.month &&
        chat.lastMessageTime.year == now.year;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            otherUserName.isNotEmpty ? otherUserName[0].toUpperCase() : '?',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          otherUserName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          chat.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Text(
          isToday
              ? timeFormat.format(chat.lastMessageTime)
              : dateFormat.format(chat.lastMessageTime),
          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                chatId: chat.chatId,
                otherUserName: otherUserName,
                otherUserId: otherUserId,
              ),
            ),
          );
        },
      ),
    );
  }
}
