import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/confession.dart';
import '../providers/auth_provider.dart';
import '../services/confession_service.dart';
import '../services/report_service.dart';
import 'app_snackbar.dart';
import 'confession_card.dart';
import 'empty_state.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'reaction_bar.dart';
import 'report_dialog.dart';

/// Feed of approved confessions for one destination:
/// the public wall (communityId = 'public') or a community.
class ConfessionFeed extends StatelessWidget {
  const ConfessionFeed({
    super.key,
    required this.communityId,
    required this.communityName,
  });

  final String communityId;
  final String communityName;

  Future<void> _report(BuildContext context, Confession c) async {
    final user = context.read<AuthProvider>().appUser!;
    final service = context.read<ReportService>();
    final reason = await showReportDialog(context);
    if (reason == null) return;
    try {
      await service.report(
        reporter: user,
        confession: c,
        communityName: communityName,
        reason: reason,
      );
      if (context.mounted) {
        showAppSnackBar(context, 'Thank you. The post was reported.');
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not send the report.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthProvider>().appUser!.uid;
    return StreamBuilder<List<Confession>>(
      stream: context.read<ConfessionService>().streamConfessions(communityId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load confessions.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.forum_outlined,
            title: 'Nothing here yet',
            subtitle: 'Be the first to share something. Tap "Write".',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final c = items[i];
            return ConfessionCard(
              confession: c,
              footer: Row(
                children: [
                  Expanded(child: ReactionBar(confessionId: c.id, uid: uid)),
                  IconButton(
                    tooltip: 'Report',
                    icon: const Icon(Icons.flag_outlined),
                    onPressed: () => _report(context, c),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}