import 'package:flutter/material.dart';

import '../providers/place_search_provider.dart';
import '../theme/app_theme.dart';
import 'labeled_field.dart';

// week 4: a google places search box on create hike and manage hike, used for the trail and the meeting spot
// it searches as you type and shows the matches in a list under the box
class PlaceSearchField extends StatelessWidget {
  const PlaceSearchField({
    super.key,
    required this.search,
    required this.controller,
    required this.label,
    required this.emptyMessage,
    this.hint,
    this.icon = Icons.place_outlined,
    this.onPicked,
  });

  final PlaceSearchProvider search;
  final TextEditingController controller;
  final String label;
  final String emptyMessage; // shown when the box is left empty
  final String? hint;
  final IconData icon;
  final VoidCallback? onPicked; // runs after a place is picked

  // puts the picked place's name in the box
  Future<void> _pick(BuildContext context, int index) async {
    FocusScope.of(context).unfocus();
    final name = await search.pick(search.suggestions[index]);
    if (name == null) return;
    controller.text = name;
    onPicked?.call();
  }

  @override
  Widget build(BuildContext context) {
    // redraws whenever the search has new matches or a pick
    return ListenableBuilder(
      listenable: search,
      builder: (context, _) => _box(context),
    );
  }

  Widget _box(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 8),
        // the box itself, every keystroke goes to the search
        TextFormField(
          controller: controller,
          onChanged: search.onTyped,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? emptyMessage : null,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            // small spinner on the right while places is answering
            suffixIcon: search.searching
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
        ),

        // the matches, tap one to pick it
        if (search.suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < search.suggestions.length; i++)
                  ListTile(
                    leading: const Icon(
                      Icons.place,
                      color: AppColors.darkGreen,
                    ),
                    title: Text(search.suggestions[i].mainText),
                    subtitle: search.suggestions[i].secondaryText.isEmpty
                        ? null
                        : Text(search.suggestions[i].secondaryText),
                    onTap: () => _pick(context, i),
                  ),
              ],
            ),
          ),

        // the picked place's address, so you know it found the right one
        if (search.picked != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                size: 18,
                color: AppColors.darkGreen,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(search.picked!.address, style: text.bodySmall),
              ),
            ],
          ),
        ],

        // places isn't working, you can still type a spot
        if (search.unavailable) ...[
          const SizedBox(height: 6),
          Text(
            'Place search isn\'t available right now. You can still type it in, '
            'but weather and maps won\'t work for it.',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}
