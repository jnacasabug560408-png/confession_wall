import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/confession_feed.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/support_notice.dart';
import '../communities/communities_screen.dart';
import 'my_submissions_screen.dart';
import 'submit_screen.dart';

/// Main shell for regular users (who may also be Community Admins).
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _index = 0;

  static const _titles = [
    'Public Wall',
    'Communities',
    'Write a Confession',
    'My Submissions',
  ];

  Future<void> _logout() async {
    final ok = await showConfirmDialog(context,
        title: 'Log out',
        message: 'Do you want to log out?',
        confirmLabel: 'Log out');
    if (ok && mounted) await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Need support?',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => showSupportNotice(context),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          ConfessionFeed(
            communityId: AppConstants.publicWallId,
            communityName: AppConstants.publicWallName,
          ),
          CommunitiesScreen(),
          SubmitScreen(),
          MySubmissionsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dynamic_feed), label: 'Wall'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Circles'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Write'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Mine'),
        ],
      ),
    );
  }
}