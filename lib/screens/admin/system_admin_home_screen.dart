import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../models/community.dart';
import '../../models/report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../services/community_service.dart';
import '../../services/report_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/pending_review_list.dart';
import '../../widgets/report_card.dart';

/// System Administrator: public wall review, reports, and all communities.
class SystemAdminHomeScreen extends StatelessWidget {
  const SystemAdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('System Administrator'),
          actions: [
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final ok = await showConfirmDialog(context,
                    title: 'Log out',
                    message: 'Do you want to log out?',
                    confirmLabel: 'Log out');
                if (ok && context.mounted) {
                  await context.read<AuthProvider>().logout();
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.pending_actions), text: 'Public Wall'),
              Tab(icon: Icon(Icons.flag_outlined), text: 'Reports'),
              Tab(icon: Icon(Icons.groups_outlined), text: 'Communities'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PendingReviewList(communityId: AppConstants.publicWallId),
            _ReportsTab(),
            _CommunitiesTab(),
          ],
        ),
      ),
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  Future<void> _remove(BuildContext context, Report r) async {
    final service = context.read<ReportService>();
    final ok = await showConfirmDialog(context,
        title: 'Remove post',
        message: 'Delete the reported post and close this report?',
        confirmLabel: 'Remove');
    if (!ok) return;
    try {
      await service.removeReported(r);
      if (context.mounted) showAppSnackBar(context, 'Post removed.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not remove the post.', isError: true);
      }
    }
  }

  Future<void> _dismiss(BuildContext context, Report r) async {
    final service = context.read<ReportService>();
    try {
      await service.dismiss(r);
      if (context.mounted) showAppSnackBar(context, 'Report dismissed.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not dismiss.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Report>>(
      stream: context.read<ReportService>().streamOpen(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load reports.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.verified_outlined,
            title: 'No open reports',
            subtitle: 'Reported posts will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) => ReportCard(
            report: items[i],
            onRemove: () => _remove(context, items[i]),
            onDismiss: () => _dismiss(context, items[i]),
          ),
        );
      },
    );
  }
}

class _CommunitiesTab extends StatelessWidget {
  const _CommunitiesTab();

  Future<void> _delete(BuildContext context, Community c) async {
    final service = context.read<CommunityService>();
    final ok = await showConfirmDialog(context,
        title: 'Delete community',
        message:
            'Delete "${c.name}"? Members will no longer be able to open it. '
            'Use this only for serious violations.',
        confirmLabel: 'Delete');
    if (!ok) return;
    try {
      await service.delete(c.id);
      if (context.mounted) showAppSnackBar(context, 'Community deleted.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not delete.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    if (!cp.loaded) return const LoadingView();
    final list = cp.all;
    if (list.isEmpty) {
      return const EmptyState(
          icon: Icons.groups_outlined, title: 'No communities yet');
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final c = list[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(c.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${c.category}\n${c.description}',
                maxLines: 3, overflow: TextOverflow.ellipsis),
            isThreeLine: true,
            trailing: IconButton(
              tooltip: 'Delete community',
              icon: Icon(Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error),
              onPressed: () => _delete(context, c),
            ),
          ),
        );
      },
    );
  }
}