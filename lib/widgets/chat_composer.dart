import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';

// week 4: the type a message box and send button at the bottom of the chat tab
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key});

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  bool _sending = false;

  // cleans up the box when you leave the chat
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // sends the message, keeps the text if it didn't go
  Future<void> _send() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _sending) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    _controller.clear();
    final sent = await context.read<ChatProvider>().send(message);
    if (!mounted) return;
    setState(() => _sending = false);
    if (!sent) {
      _controller.text = message;
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t send. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // the message box
        Expanded(
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(
              hintText: 'Message the crew',
              counterText: '',
            ),
          ),
        ),
        const SizedBox(width: 8),
        // round send button
        IconButton.filled(
          onPressed: _sending ? null : _send,
          tooltip: 'Send message',
          style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
          icon: const Icon(Icons.send),
        ),
      ],
    );
  }
}
