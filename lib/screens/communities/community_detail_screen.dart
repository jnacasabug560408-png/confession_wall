import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/community.dart';
import '../../models/membership.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../services/community_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confession_feed.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import 'community_manage_screen.dart';

/// A community: header with join/leave, and its feed for members.
class CommunityDetailScreen extends StatelessWidget {
  const CommunityDetailScreen({super.key, required this.communityId});

  final String communityId;

  Future<void> _join(BuildContext context, Community c) async {
    final user = context.read<AuthProvider>().appUser!;
    final service = context.read<CommunityService>();
    try {
      await service.join(c, user);
      if (context.mounted) {
        showAppSnackBar(
            context,
            c.requireApproval
                ? 'Request sent. Wait for the admin to approve it.'
                : 'You joined ${c.name}.');
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not join. Please try again.',
            isError: true);
      }
    }
  }

  Future<void> _leave(BuildContext context, Community c,
      {required bool cancelRequest}) async {
    final user = context.read<AuthProvider>().appUser!;
    final service = context.read<CommunityService>();
    final ok = await showConfirmDialog(
      context,
      title: cancelRequest ? 'Cancel request' : 'Leave community',
      message: cancelRequest
          ? 'Cancel your request to join ${c.name}?'
          : 'Do you want to leave ${c.name}?',
      confirmLabel: cancelRequest ? 'Cancel request' : 'Leave',
    );
    if (!ok) return;
    try {
      await service.removeMembership(Membership.idFor(c.id, user.uid));
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Something went wrong.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    if (!cp.loaded) {
      return Scaffold(appBar: AppBar(), body: const LoadingView());
    }
    final c = cp.byId(communityId);
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Community')),
        body: const EmptyState(
            icon: Icons.group_off, title: 'This community no longer exists'),
      );
    }
    final access = cp.accessFor(c);
    final hasAccess =
        access == CommunityAccess.owner || access == CommunityAccess.member;

    Widget action;
    switch (access) {
      case CommunityAccess.owner:
        action = const Text('You are the Community Admin',
            style: TextStyle(fontWeight: FontWeight.w600));
        break;
      case CommunityAccess.member:
        action = OutlinedButton(
            onPressed: () => _leave(context, c, cancelRequest: false),
            child: const Text('Leave community'));
        break;
      case CommunityAccess.pending:
        action = OutlinedButton(
            onPressed: () => _leave(context, c, cancelRequest: true),
            child: const Text('Request pending (tap to cancel)'));
        break;
      case CommunityAccess.none:
        action = FilledButton(
          onPressed: () => _join(context, c),
          child: Text(c.requireApproval ? 'Request to join' : 'Join community'),
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(c.name),
        actions: [
          if (access == CommunityAccess.owner)
            IconButton(
              tooltip: 'Manage community',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => CommunityManageScreen(communityId: c.id)),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(label: Text(c.category)),
                const SizedBox(height: 6),
                Text(c.description),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: action),
              ],
            ),
          ),
          Expanded(
            child: hasAccess
                ? ConfessionFeed(communityId: c.id, communityName: c.name)
                : const EmptyState(
                    icon: Icons.lock_outline,
                    title: 'Join to see confessions',
                    subtitle:
                        'Posts in this community are only visible to its members.',
                  ),
          ),
        ],
      ),
    );
  }
}