import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../models/community.dart';
import '../../models/confession.dart';
import '../../models/membership.dart';
import '../../providers/community_provider.dart';
import '../../services/community_service.dart';
import '../../services/confession_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/community_form.dart';
import '../../widgets/confession_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/pending_review_list.dart';
import '../../widgets/published_admin_footer.dart';

/// Community Admin tools: pending posts, published posts, members, settings.
class CommunityManageScreen extends StatelessWidget {
  const CommunityManageScreen({super.key, required this.communityId});

  final String communityId;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommunityProvider>().byId(communityId);
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Manage')),
        body: const EmptyState(icon: Icons.group_off, title: 'Not found'),
      );
    }
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Manage: ${c.name}'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Posts'),
              Tab(text: 'Members'),
              Tab(text: 'Settings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            PendingReviewList(communityId: c.id),
            _PostsTab(community: c),
            _MembersTab(community: c),
            _SettingsTab(community: c),
          ],
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  const _PostsTab({required this.community});
  final Community community;

  Future<void> _remove(BuildContext context, Confession c) async {
    final service = context.read<ConfessionService>();
    final ok = await showConfirmDialog(context,
        title: 'Remove post',
        message: 'This will delete the post from the community feed.',
        confirmLabel: 'Remove');
    if (!ok) return;
    try {
      await service.remove(c);
      if (context.mounted) showAppSnackBar(context, 'Post removed.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not remove.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Confession>>(
      stream:
          context.read<ConfessionService>().streamConfessions(community.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load posts.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const EmptyState(
              icon: Icons.public_off, title: 'No published posts');
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) => ConfessionCard(
            confession: items[i],
            footer: PublishedAdminFooter(
              confessionId: items[i].id,
              onRemove: () => _remove(context, items[i]),
            ),
          ),
        );
      },
    );
  }
}

class _MembersTab extends StatelessWidget {
  const _MembersTab({required this.community});
  final Community community;

  Future<void> _approve(BuildContext context, Membership m) async {
    final service = context.read<CommunityService>();
    try {
      await service.approveMember(m.id);
      if (context.mounted) {
        showAppSnackBar(context, '${m.displayName} was approved.');
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not approve.', isError: true);
      }
    }
  }

  Future<void> _remove(BuildContext context, Membership m,
      {required bool decline}) async {
    final service = context.read<CommunityService>();
    final ok = await showConfirmDialog(
      context,
      title: decline ? 'Decline request' : 'Remove member',
      message: decline
          ? 'Decline the request of ${m.displayName}?'
          : 'Remove ${m.displayName} from this community?',
      confirmLabel: decline ? 'Decline' : 'Remove',
    );
    if (!ok) return;
    try {
      await service.removeMembership(m.id);
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Something went wrong.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Membership>>(
      stream: context
          .read<CommunityService>()
          .streamCommunityMemberships(community.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load members.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final all = snapshot.data!;
        final requests =
            all.where((m) => m.status == MembershipStatus.pending).toList();
        final members =
            all.where((m) => m.status == MembershipStatus.active).toList();
        if (all.isEmpty) {
          return const EmptyState(
            icon: Icons.group_outlined,
            title: 'No members yet',
            subtitle: 'Members who join will appear here.',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (requests.isNotEmpty) ...[
              Text('Join requests (${requests.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final m in requests)
                Card(
                  child: ListTile(
                    title: Text(m.displayName),
                    subtitle: Text(formatDateTime(m.joinedAt)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Approve',
                          icon: const Icon(Icons.check_circle_outline),
                          onPressed: () => _approve(context, m),
                        ),
                        IconButton(
                          tooltip: 'Decline',
                          icon: const Icon(Icons.cancel_outlined),
                          onPressed: () =>
                              _remove(context, m, decline: true),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
            ],
            Text('Members (${members.length})',
                style: Theme.of(context).textTheme.titleMedium),
            for (final m in members)
              Card(
                child: ListTile(
                  title: Text(m.displayName),
                  subtitle: Text('Joined ${formatDateTime(m.joinedAt)}'),
                  trailing: IconButton(
                    tooltip: 'Remove member',
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: () => _remove(context, m, decline: false),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab({required this.community});
  final Community community;

  @override
  Widget build(BuildContext context) {
    return CommunityForm(
      initial: community,
      submitLabel: 'Save changes',
      onSubmit: (input) async {
        final service = context.read<CommunityService>();
        try {
          await service.update(
            community.id,
            name: input.name,
            description: input.description,
            category: input.category,
            requireApproval: input.requireApproval,
          );
          if (context.mounted) showAppSnackBar(context, 'Community updated.');
        } catch (_) {
          if (context.mounted) {
            showAppSnackBar(context, 'Could not save changes.', isError: true);
          }
        }
      },
    );
  }
}