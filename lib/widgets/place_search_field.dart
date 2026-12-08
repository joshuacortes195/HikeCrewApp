import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/place_search_provider.dart';
import '../theme/app_theme.dart';
import 'labeled_field.dart';

// week 4: the meeting spot box on create hike and manage hike
// it searches google places as you type and shows the matches in a list under the box
class PlaceSearchField extends StatelessWidget {
  const PlaceSearchField({super.key, required this.controller});

  final TextEditingController controller;

  // puts the picked place's name in the box
  Future<void> _pick(BuildContext context, int index) async {
    final search = context.read<PlaceSearchProvider>();
    FocusScope.of(context).unfocus();
    final name = await search.pick(search.suggestions[index]);
    if (name != null) controller.text = name;
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<PlaceSearchProvider>();
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Meeting spot'),
        const SizedBox(height: 8),
        // the box itself, every keystroke goes to the search
        TextFormField(
          controller: controller,
          onChanged: search.onTyped,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Add where the crew should meet'
              : null,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.place_outlined),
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
            'Place search isn\'t available right now. You can still type a spot, '
            'but weather and maps won\'t be available for it.',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}
