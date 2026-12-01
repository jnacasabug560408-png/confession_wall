import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/mood.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../services/image_upload_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/mood_selector.dart';

class _Destination {
  const _Destination(this.id, this.name);
  final String id;
  final String name;
}

/// Write a confession and choose where it will be posted.
class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _images = ImageUploadService();
  Mood? _mood;
  PickedImage? _image;
  String _destId = AppConstants.publicWallId;
  bool _loading = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _images.pick();
    if (picked != null && mounted) setState(() => _image = picked);
  }

  Future<void> _submit(_Destination dest) async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().appUser!;
    final service = context.read<SubmissionService>();
    setState(() => _loading = true);
    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await _images.upload(_image!);
      }
      await service.submit(
        user: user,
        text: _text.text,
        mood: _mood,
        communityId: dest.id,
        communityName: dest.name,
        imageUrl: imageUrl,
      );
      if (!mounted) return;
      _text.clear();
      setState(() {
        _mood = null;
        _image = null;
      });
      showAppSnackBar(context,
          'Submitted! It will appear after the admin reviews it.');
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'Could not submit. Please try again.',
            isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CommunityProvider>();
    final destinations = <_Destination>[
      const _Destination(AppConstants.publicWallId, AppConstants.publicWallName),
      ...cp.accessible.map((c) => _Destination(c.id, c.name)),
    ];
    final dest = destinations.firstWhere((d) => d.id == _destId,
        orElse: () => destinations.first);
    final isPublic = dest.id == AppConstants.publicWallId;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                  labelText: 'Post to', prefixIcon: Icon(Icons.groups_outlined)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: dest.id,
                  items: [
                    for (final d in destinations)
                      DropdownMenuItem(value: d.id, child: Text(d.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _destId = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('How are you feeling? (optional)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            MoodSelector(
                selected: _mood, onChanged: (m) => setState(() => _mood = m)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _text,
              maxLines: 8,
              maxLength: AppConstants.maxConfessionLength,
              decoration: const InputDecoration(
                hintText: 'Write your confession here...',
                alignLabelWithHint: true,
              ),
              validator: Validators.confession,
            ),
            const SizedBox(height: 8),
            if (_image != null) ...[
              Stack(
                alignment: Alignment.topRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      Uint8List.fromList(_image!.bytes),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  IconButton.filled(
                    onPressed:
                        _loading ? null : () => setState(() => _image = null),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: _loading ? null : _pickImage,
              icon: const Icon(Icons.upload_file),
              label: Text(_image == null
                  ? 'Upload image (optional)'
                  : 'Change image'),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.visibility_off_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isPublic
                          ? 'Other users will never see your name or email. '
                              'The System Administrator reviews Public Wall posts.'
                          : 'Other members will never see your name or email. '
                              'Only the admin of this community can see who submitted it.',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _loading ? null : () => _submit(dest),
              icon: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Submit anonymously'),
            ),
          ],
        ),
      ),
    );
  }
}