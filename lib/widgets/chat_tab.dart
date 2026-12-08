import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../models/hike.dart';
import '../providers/chat_provider.dart';
import 'chat_message_tile.dart';
import 'retry_message.dart';

// week 4: the chat tab on hike details, the crew's messages with the newest at the bottom
// the box to type in sits at the bottom of the screen, see chat_composer
class ChatTab extends StatelessWidget {
  const ChatTab({super.key, required this.hike, required this.inCrew});

  final Hike hike;
  final bool inCrew; // only the crew can read and send

  // asks first, then deletes the message
  Future<void> _delete(BuildContext context, ChatMessage message) async {
    final chat = context.read<ChatProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure == true && !await chat.delete(message)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t delete it. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // people who haven't joined just get a note
    if (!inCrew) {
      return _note(text, 'Join the hike to chat with the crew.');
    }
    final chat = context.watch<ChatProvider>();
    final messages = chat.messages;
    if (chat.failed) {
      return RetryMessage(
        message: 'We couldn\'t load the chat.',
        onRetry: chat.retry,
      );
    }
    // spinner while it loads
    if (messages == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (messages.isEmpty) {
      return _note(text, 'No messages yet. Say hi and sort out rides.');
    }
    // every message, the host can delete any of them, everyone else just their own
    final isHost = hike.isHostedBy(chat.userId);
    return Column(
      children: [
        for (final message in messages)
          ChatMessageTile(
            message: message,
            mine: message.isMine(chat.userId),
            onDelete: message.isMine(chat.userId) || isHost
                ? () => _delete(context, message)
                : null,
          ),
      ],
    );
  }

  // a grey centered line for the empty and not joined states
  Widget _note(TextTheme text, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
      ),
    );
  }
}
