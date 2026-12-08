import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/edit_profile_dialog.dart';
import '../widgets/info_dialog.dart';
import '../widgets/lime_card.dart';
import '../widgets/pill_label.dart';
import '../widgets/profile_stats_card.dart';

// profile tab, the last tab in the bottom nav, your name, bio and hike stats
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // runs when you tap log out, sends you back to the login screen and clears every screen behind it
  // week 3: clears the saved session, the auth gate then shows login
  void _logOut(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.read<AuthProvider>().logOut();
  }

  @override
  Widget build(BuildContext context) {
    // week 3: the signed in account from the database
    final user = context.watch<AuthProvider>().user;
    // only empty for a split second while logging out
    if (user == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        children: [
          // week 2: banner photo with the "your place in the crew" pill in the corner
          Stack(
            children: [
              Image.asset(
                'assets/images/forest.jpg',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              const Positioned(
                left: 20,
                bottom: 16,
                child: PillLabel(text: 'YOUR PLACE IN THE CREW'),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // week 2: your name and bio, both change when you save edit profile
                Text(user.name, style: text.headlineLarge),
                const SizedBox(height: 6),
                Text(
                  user.bio.isEmpty ? 'Add a line about you.' : user.bio,
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 16),

                // week 2: edit profile button, opens the popup
                OutlinedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const EditProfileDialog(),
                  ),
                  child: const Text('Edit profile'),
                ),
                const SizedBox(height: 24),
                const ProfileStatsCard(),
                const SizedBox(height: 24),

                // week 2: lime leave no one behind card
                LimeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Leave no one behind', style: text.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        'Wait at every junction and count heads at the top. '
                        'The whole crew heads home together.',
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _settings(context),
                const SizedBox(height: 16),

                // orange log out link at the bottom
                TextButton(
                  onPressed: () => _logOut(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Log out'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // week 2: white card with the three settings rows, they don't do anything yet
  // week 4: privacy and help open a short popup, notifications came out since there's nothing to set yet
  Widget _settings(BuildContext context) {
    // week 2: material instead of a plain box so the rows still show the tap ripple
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _settingRow(
            Icons.lock_outline,
            'Privacy',
            () => _info(context, 'Privacy', const [
              'Your name, bio and the hikes you host or join are shared with everyone signed in to HikeCrew, so the crew knows who\'s coming.',
              'Chat messages and gear claims can be seen by anyone who opens the hike. Your bookmarks are only visible to you.',
              'Your location is only used on your phone to sort hikes for the Near me chip. It is never saved or shared.',
            ]),
          ),
          const Divider(),
          _settingRow(
            Icons.help_outline,
            'Help and support',
            () => _info(context, 'Help and support', const [
              'Find a hike on All hikes and tap Join hike. Then claim gear on the Gear tab and say hi on the Chat tab.',
              'Hosting? Tap + to plan a hike. Use Manage hike to change the plan or cancel it.',
              'Forgot your password? Log out, then tap Forgot password on the login screen.',
            ]),
          ),
        ],
      ),
    );
  }

  // week 2: one settings row with its icon, label and arrow
  // week 4: each one opens something now
  Widget _settingRow(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.darkGreen),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
      onTap: onTap,
    );
  }

  // week 4: opens the privacy or help popup
  void _info(BuildContext context, String title, List<String> paragraphs) {
    showDialog<void>(
      context: context,
      builder: (_) => InfoDialog(title: title, paragraphs: paragraphs),
    );
  }
}
