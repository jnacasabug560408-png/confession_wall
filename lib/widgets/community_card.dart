import 'package:flutter/material.dart';

import '../models/community.dart';
import '../providers/community_provider.dart';

class CommunityCard extends StatelessWidget {
  const CommunityCard({
    super.key,
    required this.community,
    required this.access,
    required this.onTap,
  });

  final Community community;
  final CommunityAccess access;
  final VoidCallback onTap;

  Widget _badge(BuildContext context) {
    switch (access) {
      case CommunityAccess.owner:
        return const Chip(label: Text('Admin'));
      case CommunityAccess.member:
        return const Chip(label: Text('Joined'));
      case CommunityAccess.pending:
        return const Chip(label: Text('Requested'));
      case CommunityAccess.none:
        return const Icon(Icons.chevron_right);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial =
        community.name.isEmpty ? '?' : community.name[0].toUpperCase();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Text(initial),
        ),
        title: Text(community.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(community.category,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary)),
            const SizedBox(height: 2),
            Text(community.description,
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: _badge(context),
      ),
    );
  }
}