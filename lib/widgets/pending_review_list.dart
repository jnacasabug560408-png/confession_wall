import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/submission.dart';
import '../services/submission_service.dart';
import 'app_snackbar.dart';
import 'confirm_dialog.dart';
import 'empty_state.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'submission_review_card.dart';

/// Pending submissions for one destination, with Approve / Reject.
/// Used by Community Admins (their community) and the System Admin (public wall).
class PendingReviewList extends StatelessWidget {
  const PendingReviewList({super.key, required this.communityId});

  final String communityId;

  Future<void> _approve(BuildContext context, Submission s) async {
    final service = context.read<SubmissionService>();
    final ok = await showConfirmDialog(context,
        title: 'Approve confession',
        message: 'Publish this confession anonymously?',
        confirmLabel: 'Approve');
    if (!ok) return;
    try {
      await service.approve(s);
      if (context.mounted) showAppSnackBar(context, 'Confession published.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not approve.', isError: true);
      }
    }
  }

  Future<void> _reject(BuildContext context, Submission s) async {
    final service = context.read<SubmissionService>();
    final note = await showRejectDialog(context);
    if (note == null) return;
    try {
      await service.reject(s, note: note);
      if (context.mounted) showAppSnackBar(context, 'Confession rejected.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not reject.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Submission>>(
      stream: context.read<SubmissionService>().streamPending(communityId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load pending items.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'Nothing to review',
            subtitle: 'New submissions will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) => SubmissionReviewCard(
            submission: items[i],
            onApprove: () => _approve(context, items[i]),
            onReject: () => _reject(context, items[i]),
          ),
        );
      },
    );
  }
}