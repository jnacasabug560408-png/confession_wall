import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/mood.dart';
import '../../models/submission.dart';
import '../../services/submission_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/mood_selector.dart';

/// Edit a submission while it is still pending.
class EditSubmissionScreen extends StatefulWidget {
  const EditSubmissionScreen({super.key, required this.submission});

  final Submission submission;

  @override
  State<EditSubmissionScreen> createState() => _EditSubmissionScreenState();
}

class _EditSubmissionScreenState extends State<EditSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _text;
  late Mood? _mood;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.submission.text);
    _mood = widget.submission.mood;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final service = context.read<SubmissionService>();
    setState(() => _loading = true);
    try {
      await service.updatePending(widget.submission.id,
          text: _text.text, mood: _mood);
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(context, 'Changes saved.');
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'Could not save changes.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit confession')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Posted to: ${widget.submission.communityName}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              MoodSelector(
                  selected: _mood,
                  onChanged: (m) => setState(() => _mood = m)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _text,
                maxLines: 8,
                maxLength: AppConstants.maxConfessionLength,
                validator: Validators.confession,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}