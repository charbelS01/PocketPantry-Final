import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';

/// The status label of a row: Expired in red, Soon in amber, OK in green.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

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

/// Expired red, Soon amber, OK green.
Color statusColor(ExpiryStatus status) {
  return switch (status) {
    ExpiryStatus.expired => const Color(0xFFC81E1E),
    ExpiryStatus.soon => const Color(0xFFB45309),
    ExpiryStatus.ok => const Color(0xFF15803D),
  };
}
