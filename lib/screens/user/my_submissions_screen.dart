import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_utils.dart';
import '../../models/submission.dart';
import '../../providers/auth_provider.dart';
import '../../services/submission_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/mood_tag.dart';
import '../../widgets/status_chip.dart';
import 'edit_submission_screen.dart';

/// The user's own submissions: status, edit (pending only), and delete.
class MySubmissionsScreen extends StatelessWidget {
  const MySubmissionsScreen({super.key});

  Future<void> _delete(BuildContext context, Submission s) async {
    final service = context.read<SubmissionService>();
    final published = s.status == SubmissionStatus.approved;
    final ok = await showConfirmDialog(
      context,
      title: 'Delete confession',
      message: published
          ? 'This will also remove it from the wall.'
          : 'Do you want to delete this submission?',
      confirmLabel: 'Delete',
    );
    if (!ok) return;
    try {
      await service.deleteOwn(s);
      if (context.mounted) showAppSnackBar(context, 'Deleted.');
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not delete.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthProvider>().appUser!.uid;
    return StreamBuilder<List<Submission>>(
      stream: context.read<SubmissionService>().streamMySubmissions(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Could not load your submissions.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.edit_note,
            title: 'No submissions yet',
            subtitle: 'Your confessions and their status will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final s = items[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (s.mood != null) MoodTag(mood: s.mood!),
                        const Spacer(),
                        StatusChip(status: s.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Posted to: ${s.communityName}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(s.text),
                    const SizedBox(height: 8),
                    Text(formatDateTime(s.createdAt),
                        style: Theme.of(context).textTheme.bodySmall),
                    if (s.status == SubmissionStatus.rejected) ...[
                      const SizedBox(height: 6),
                      Text(
                        'This confession was not published because it did '
                        'not follow the content policy.',
                        style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (s.status == SubmissionStatus.pending)
                          TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EditSubmissionScreen(submission: s)),
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                        TextButton.icon(
                          onPressed: () => _delete(context, s),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete'),
                          style: TextButton.styleFrom(
                              foregroundColor:
                                  Theme.of(context).colorScheme.error),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}