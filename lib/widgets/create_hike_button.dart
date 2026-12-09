import 'package:flutter/material.dart';

import '../screens/create_hike_screen.dart';

// week 2: round plus button, opens create hike
// week 4: with a label it's a wide button
class CreateHikeButton extends StatelessWidget {
  const CreateHikeButton({super.key, required this.onPublished, this.label});

  final VoidCallback onPublished; // switches over to the my hikes tab
  final String? label;

  // opens the form, jumps to my hikes after publishing
  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final published = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const CreateHikeScreen()));
    if (published != true) return;
    onPublished();
    messenger.showSnackBar(
      const SnackBar(content: Text('Your hike is live. Time to find a crew.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // week 4: the wide labeled version
    if (label != null) {
      return FilledButton.icon(
        onPressed: () => _open(context),
        icon: const Icon(Icons.add),
        label: Text(label!),
      );
    }
    return IconButton.filled(
      onPressed: () => _open(context),
      iconSize: 30,
      style: IconButton.styleFrom(minimumSize: const Size(60, 60)),
      tooltip: 'Create hike',
      icon: const Icon(Icons.add),
    );
  }
}
