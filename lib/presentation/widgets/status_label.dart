import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';

/// The status label of a row: Expired in red, Soon in amber, OK in green.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status, Theme.of(context).brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Darker shades on a light background and lighter shades on a dark one,
/// so the word stays easy to read in both themes.
Color statusColor(ExpiryStatus status, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return switch (status) {
    ExpiryStatus.expired => isDark ? Colors.red.shade300 : Colors.red.shade700,
    ExpiryStatus.soon =>
      isDark ? Colors.amber.shade300 : Colors.orange.shade800,
    ExpiryStatus.ok => isDark ? Colors.green.shade300 : Colors.green.shade700,
  };
}
