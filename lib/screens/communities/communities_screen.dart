import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/community.dart';
import '../../providers/community_provider.dart';
import '../../widgets/community_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import 'community_detail_screen.dart';
import 'create_community_screen.dart';

void _open(BuildContext context, Community c) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => CommunityDetailScreen(communityId: c.id)),
  );
}

/// Anonymous Safe Circles: my communities + discover.
class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: const [
            TabBar(tabs: [
              Tab(text: 'My Communities'),
              Tab(text: 'Discover'),
            ]),
            Expanded(
              child: TabBarView(children: [
                _MyCommunitiesTab(),
                _DiscoverTab(),
              ]),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateCommunityScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Create'),
        ),
      ),
    );
  }
}

class _MyCommunitiesTab extends StatelessWidget {
  const _MyCommunitiesTab();

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    if (!cp.loaded) return const LoadingView();
    final list = cp.accessible;
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.groups_outlined,
        title: 'No communities yet',
        subtitle: 'Create one, or open Discover to find a community to join.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 90),
      itemCount: list.length,
      itemBuilder: (context, i) => CommunityCard(
        community: list[i],
        access: cp.accessFor(list[i]),
        onTap: () => _open(context, list[i]),
      ),
    );
  }
}

class _DiscoverTab extends StatefulWidget {
  const _DiscoverTab();

  @override
  State<_DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<_DiscoverTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    if (!cp.loaded) return const LoadingView();
    final q = _query.trim().toLowerCase();
    final list = cp.all.where((c) {
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by name or category',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  title: 'No communities found',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 90),
                  itemCount: list.length,
                  itemBuilder: (context, i) => CommunityCard(
                    community: list[i],
                    access: cp.accessFor(list[i]),
                    onTap: () => _open(context, list[i]),
                  ),
                ),
        ),
      ],
    );
  }
}