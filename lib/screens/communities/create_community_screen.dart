import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/community_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/community_form.dart';

/// Whoever creates a community automatically becomes its Community Admin.
class CreateCommunityScreen extends StatelessWidget {
  const CreateCommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create a community')),
      body: CommunityForm(
        submitLabel: 'Create community',
        onSubmit: (input) async {
          final user = context.read<AuthProvider>().appUser!;
          final service = context.read<CommunityService>();
          try {
            await service.create(
              owner: user,
              name: input.name,
              description: input.description,
              category: input.category,
              requireApproval: input.requireApproval,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
            showAppSnackBar(context,
                'Community created. You are now its Community Admin.');
          } catch (_) {
            if (context.mounted) {
              showAppSnackBar(context, 'Could not create the community.',
                  isError: true);
            }
          }
        },
      ),
    );
  }
}