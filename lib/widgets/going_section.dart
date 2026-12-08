import 'package:flutter/material.dart';

import '../models/hike.dart';
import '../theme/app_theme.dart';
import 'pill_label.dart';

// week 4: "Who's going" on the details tab, everyone who joined by name with the host marked
class GoingSection extends StatelessWidget {
  const GoingSection({super.key, required this.hike});

  final Hike hike;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // the host first, then everyone else in the order they joined
    final ids = [
      hike.hostId,
      ...hike.participantIds.where((id) => id != hike.hostId),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who\'s going', style: text.titleLarge),
        const SizedBox(height: 8),
        // one row per person, their initial, their name and a host pill for the host
        for (final id in ids)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.darkGreen,
              child: Text(_initial(_name(id))),
            ),
            title: Text(_name(id), style: text.titleMedium),
            trailing: id == hike.hostId
                ? const PillLabel(
                    text: 'Host',
                    color: AppColors.darkGreen,
                    textColor: AppColors.white,
                  )
                : null,
          ),
      ],
    );
  }

  // the person's name from the hike, the host's name if it's them
  String _name(String id) {
    final name = hike.participantNames[id] ?? '';
    if (name.isNotEmpty) return name;
    return id == hike.hostId ? hike.hostName : 'Crew member';
  }

  // first letter for the little circle
  String _initial(String name) =>
      name.isEmpty ? '?' : name.characters.first.toUpperCase();
}
