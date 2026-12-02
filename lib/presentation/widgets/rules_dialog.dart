import 'package:flutter/material.dart';

import '../../core/config/student_rules.dart';

/// "My rules": the three rules this app follows, worked out from the
/// student ID. Opened with the info button on the list screen.
class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('My rules'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Student ID ${StudentRules.studentId}'),
          SizedBox(height: 16),
          _Rule(
            title: 'A. Soon threshold: ${StudentRules.soonThresholdDays} days',
            reason: 'The last digit is 3.',
          ),
          _Rule(
            title: 'B. Sort order: ${StudentRules.sortOrderLabel}',
            reason:
                'The second-to-last digit is 6 (even). Same days left: A–Z.',
          ),
          _Rule(
            title: 'C. Extra field: ${StudentRules.extraFieldLabel}',
            reason: 'The digits add up to 22, and 22 mod 3 = 1.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.title, required this.reason});

  final String title;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(reason),
        ],
      ),
    );
  }
}
