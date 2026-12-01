import 'package:flutter/material.dart';

import '../models/submission.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final SubmissionStatus status;

  Color get _color {
    switch (status) {
      case SubmissionStatus.pending:
        return Colors.orange;
      case SubmissionStatus.approved:
        return Colors.green;
      case SubmissionStatus.rejected:
        return Colors.red;
      case SubmissionStatus.removed:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: _color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status.label,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: _color)),
    );
  }
}