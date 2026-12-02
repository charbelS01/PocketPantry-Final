import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import 'status_label.dart';

/// The filter bar above the list: All, Expired, Soon and OK, each with its
/// count. Tapping one shows only those items; the order always stays Rule B.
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
    // A white capsule with a soft shadow. Bar and pills are both
    // StadiumBorder (fully round ends), so with the 5 px padding their
    // curves follow each other and the white gap is even all around.
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(5),
      decoration: const ShapeDecoration(
        color: Colors.white,
        shape: StadiumBorder(),
        shadows: [
          BoxShadow(
            color: Color(0x141B2A4A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _FilterButton(
              label: 'All',
              count: total,
              color: Theme.of(context).colorScheme.primary,
              selected: selected == null,
              onTap: () => onChanged(null),
            ),
          ),
          for (final status in ExpiryStatus.values)
            Expanded(
              child: _FilterButton(
                label: status.label,
                count: counts[status] ?? 0,
                color: statusColor(status),
                selected: selected == status,
                onTap: () => onChanged(status),
              ),
            ),
        ],
      ),
    );
  }
}

/// One choice of the bar: the count above the label. The chosen one is a
/// colored pill with white text; the color slides in smoothly.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque, // the whole pill is tappable
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: ShapeDecoration(
            color: selected ? color : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
