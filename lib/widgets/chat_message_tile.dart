import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/date_text.dart';
import '../theme/app_theme.dart';

// week 4: one chat bubble, yours on the right in lime, everyone else's on the left in white
class ChatMessageTile extends StatelessWidget {
  const ChatMessageTile({
    super.key,
    required this.message,
    required this.mine,
    this.onDelete,
  });

  final ChatMessage message;
  final bool mine;
  final VoidCallback? onDelete; // null hides the delete button

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final when = message.createdAt;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          decoration: BoxDecoration(
            color: mine ? AppColors.lime : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // the name and time on top, the message under it
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${mine ? 'You' : message.authorName} · '
                        '${when == null ? 'Sending...' : timeText(when)}',
                        style: text.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      Text(message.text, style: text.bodyLarge),
                    ],
                  ),
                ),
              ),
              // the little trash button on messages you're allowed to delete
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete message',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
