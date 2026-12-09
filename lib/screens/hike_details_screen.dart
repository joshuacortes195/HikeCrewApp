import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/hike.dart';
import '../models/share_text.dart';
import '../providers/gear_provider.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/details_tab.dart';
import '../widgets/gear_tab.dart';
import '../widgets/join_hike_button.dart';
import '../widgets/pill_label.dart';
import '../widgets/hike_photo.dart';

// opens hike details
void openHikeDetails(BuildContext context, Hike hike) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => HikeDetailsScreen(hike: hike)));
}

// hike details screen
class HikeDetailsScreen extends StatefulWidget {
  const HikeDetailsScreen({super.key, required this.hike});

  final Hike hike;

  @override
  State<HikeDetailsScreen> createState() => _HikeDetailsScreenState();
}

class _HikeDetailsScreenState extends State<HikeDetailsScreen>
    with SingleTickerProviderStateMixin {
  // week 2: details and gear tabs
  late final TabController _tabs = TabController(length: 2, vsync: this);

  // week 2: redraws on tab switch
  @override
  void initState() {
    super.initState();
    _tabs.addListener(() => setState(() {}));
    // week 4: starts the checklist listener
    context.read<GearProvider>().listenTo(widget.hike.id);
  }

  // week 2: cleans up the tabs
  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // week 2: latest version of this hike
    final hikes = context.watch<HikesProvider>();
    final hike = hikes.hikeById(widget.hike.id) ?? widget.hike;
    final hostName = hike.hostName; // week 4: saved on the hike document
    final text = Theme.of(context).textTheme;

    return Scaffold(
      // top bar with the back arrow and title
      // week 4: share button, sends a text summary
      appBar: AppBar(
        title: const Text('Hike details'),
        actions: [
          IconButton(
            onPressed: () => SharePlus.instance.share(
              ShareParams(text: shareText(hike), subject: hike.title),
            ),
            tooltip: 'Share hike',
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        children: [
          // photo with the difficulty pill
          // week 4: plus a cancelled pill if cancelled
          Stack(
            children: [
              // week 4: trail photo from places
              HikePhoto(hike: hike, height: 250),
              Positioned(
                left: 20,
                bottom: 16,
                child: Row(
                  children: [
                    PillLabel(text: hike.difficulty.label),
                    if (hike.isCancelled) ...[
                      const SizedBox(width: 8),
                      const PillLabel(
                        text: 'Cancelled',
                        color: AppColors.orange,
                        textColor: AppColors.white,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // title and the hosted by line
                Text(hike.title, style: text.headlineLarge),
                const SizedBox(height: 10),
                Text(
                  'Hosted by $hostName · ${hike.goingCount} going',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 20),

                // details and gear tabs
                TabBar(
                  controller: _tabs,
                  tabs: const [
                    Tab(text: 'Details'),
                    Tab(text: 'Gear'),
                  ],
                ),
                const SizedBox(height: 24),

                // tab content
                if (_tabs.index == 0)
                  DetailsTab(hike: hike)
                else
                  GearTab(
                    hike: hike,
                    onBackToDetails: () => _tabs.animateTo(0),
                  ),
              ],
            ),
          ),
        ],
      ),

      // week 2: join, leave or hosting button at the bottom
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: JoinHikeButton(hike: hike),
        ),
      ),
    );
  }
}
