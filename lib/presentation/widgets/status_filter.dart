import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';

/// Chips above the list: All, Expired, Soon and OK, each with its count.
/// The filter only hides rows; the order always stays Rule B.
class StatusFilter extends StatelessWidget {
  const StatusFilter({
    super.key,
    required this.selected,
    required this.counts,
    required this.total,
    required this.onChanged,
  });

  /// The chosen status, or null for "All".
  final ExpiryStatus? selected;
  final Map<ExpiryStatus, int> counts;
  final int total;
  final ValueChanged<ExpiryStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text('All ($total)'),
            showCheckmark: false,
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
          for (final status in ExpiryStatus.values)
            ChoiceChip(
              label: Text('${status.label} (${counts[status]})'),
              showCheckmark: false,
              selected: selected == status,
              onSelected: (_) => onChanged(status),
            ),
        ],
      ),
    );
  }
}
