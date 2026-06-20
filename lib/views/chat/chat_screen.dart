import 'package:flutter/material.dart';
import '../../widgets/chat_screen_widget.dart';

/// Full-screen chat with a specific user.
class ChatScreen extends StatelessWidget {
  final String chatId;
  final String otherUserName;
  final String otherUserId;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUserName,
    required this.otherUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                otherUserName.isNotEmpty
                    ? otherUserName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Text(otherUserName),
          ],
        ),
      ),
      body: ChatScreenWidget(
        chatId: chatId,
        otherUserName: otherUserName,
        otherUserId: otherUserId,
      ),
    );
  }
}
