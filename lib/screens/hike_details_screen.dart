import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/hike.dart';
import '../models/share_text.dart';
import '../providers/chat_provider.dart';
import '../providers/gear_provider.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_tab.dart';
import '../widgets/details_tab.dart';
import '../widgets/gear_tab.dart';
import '../widgets/join_hike_button.dart';
import '../widgets/pill_label.dart';

// runs when you tap a hike card, view hike or manage hike, opens the hike details screen
void openHikeDetails(BuildContext context, Hike hike) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => HikeDetailsScreen(hike: hike)));
}

// hike details screen, opens when you tap a hike card
class HikeDetailsScreen extends StatefulWidget {
  const HikeDetailsScreen({super.key, required this.hike});

  final Hike hike;

  @override
  State<HikeDetailsScreen> createState() => _HikeDetailsScreenState();
}

class _HikeDetailsScreenState extends State<HikeDetailsScreen>
    with SingleTickerProviderStateMixin {
  // week 2: runs the details and gear tabs under the title
  // week 4: plus the chat tab
  late final TabController _tabs = TabController(length: 3, vsync: this);
  // week 4: scrolls down to the newest chat message
  final _scroll = ScrollController();
  int _seenMessages = 0;

  // week 2: redraws the screen when you switch tabs so the right content shows
  @override
  void initState() {
    super.initState();
    _tabs.addListener(() => setState(() {}));
    // week 4: starts listening to this hike's checklist so the gear tab is ready
    context.read<GearProvider>().listenTo(widget.hike.id);
    // week 4: and to its chat
    context.read<ChatProvider>().open(widget.hike.id);
  }

  // week 2: cleans up the tabs when you leave the screen
  @override
  void dispose() {
    _tabs.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // week 4: on the chat tab, jumps to the bottom when a new message shows up
  void _followChat() {
    final count = context.watch<ChatProvider>().messages?.length ?? 0;
    if (_tabs.index != 2 || count == _seenMessages) return;
    _seenMessages = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // week 2: grabs the latest version of this hike so joins and gear changes show right away
    final hikes = context.watch<HikesProvider>();
    final hike = hikes.hikeById(widget.hike.id) ?? widget.hike;
    final hostName = hike.hostName; // week 4: saved on the hike document
    final inCrew =
        hike.isJoinedBy(hikes.userId) || hike.isHostedBy(hikes.userId);
    final text = Theme.of(context).textTheme;
    _followChat();

    return Scaffold(
      // top bar with the back arrow and "Hike details"
      // week 4: and the share button, sends a plain text summary to any app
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
        controller: _scroll,
        children: [
          // big photo at the top with the difficulty pill in the bottom left
          // week 4: and a cancelled pill next to it if the host cancelled
          Stack(
            children: [
              Image.asset(
                hike.photoPath,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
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
                // big hike title and "Hosted by Joshua Cortes · 8 going" under the photo
                Text(hike.title, style: text.headlineLarge),
                const SizedBox(height: 10),
                Text(
                  'Hosted by $hostName · ${hike.goingCount} going',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 20),

                // details, gear and chat tabs under the host line
                TabBar(
                  controller: _tabs,
                  tabs: const [
                    Tab(text: 'Details'),
                    Tab(text: 'Gear'),
                    Tab(text: 'Chat'),
                  ],
                ),
                const SizedBox(height: 24),

                // everything under the tabs, swaps when you tap a tab
                if (_tabs.index == 0)
                  DetailsTab(hike: hike)
                else if (_tabs.index == 1)
                  GearTab(hike: hike, onBackToDetails: () => _tabs.animateTo(0))
                else
                  ChatTab(hike: hike, inCrew: inCrew),
              ],
            ),
          ),
        ],
      ),

      // week 2: join, leave or you are hosting button stuck to the bottom of the screen
      // week 4: on the chat tab the crew gets the message box there instead
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: _tabs.index == 2 && inCrew && !hike.isCancelled
              ? const ChatComposer()
              : JoinHikeButton(hike: hike),
        ),
      ),
    );
  }
}
