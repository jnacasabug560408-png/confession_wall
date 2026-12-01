import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/validators.dart';
import '../models/community.dart';

class CommunityInput {
  const CommunityInput({
    required this.name,
    required this.description,
    required this.category,
    required this.requireApproval,
  });

  final String name;
  final String description;
  final String category;
  final bool requireApproval;
}

/// Shared form for creating and editing a community.
class CommunityForm extends StatefulWidget {
  const CommunityForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Community? initial;
  final String submitLabel;
  final Future<void> Function(CommunityInput input) onSubmit;

  @override
  State<CommunityForm> createState() => _CommunityFormState();
}

class _CommunityFormState extends State<CommunityForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late String _category;
  late bool _requireApproval;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _name = TextEditingController(text: c?.name ?? '');
    _description = TextEditingController(text: c?.description ?? '');
    _category = c?.category ?? AppConstants.communityCategories.first;
    if (!AppConstants.communityCategories.contains(_category)) {
      _category = AppConstants.communityCategories.last;
    }
    _requireApproval = c?.requireApproval ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.onSubmit(CommunityInput(
        name: _name.text,
        description: _description.text,
        category: _category,
        requireApproval: _requireApproval,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              maxLength: 50,
              decoration: const InputDecoration(
                  labelText: 'Community name',
                  prefixIcon: Icon(Icons.group_outlined)),
              validator: Validators.communityName,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLines: 4,
              maxLength: 300,
              decoration: const InputDecoration(
                  labelText: 'Description', alignLabelWithHint: true),
              validator: Validators.communityDescription,
            ),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Category'),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _category,
                  items: [
                    for (final c in AppConstants.communityCategories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Require approval to join'),
              subtitle: const Text(
                  'New members must send a request that you approve.'),
              value: _requireApproval,
              onChanged: (v) => setState(() => _requireApproval = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(widget.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}