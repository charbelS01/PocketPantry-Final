import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import 'status_label.dart';

/// Four tiles above the list: All, Expired, Soon and OK, each with its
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
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: _FilterTile(
              label: 'All',
              count: total,
              color: theme.colorScheme.primary,
              selected: selected == null,
              onTap: () => onChanged(null),
            ),
          ),
          for (final status in ExpiryStatus.values) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _FilterTile(
                label: status.label,
                count: counts[status] ?? 0,
                color: statusColor(status, theme.brightness),
                selected: selected == status,
                onTap: () => onChanged(status),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A rounded tile with a big count and a label. Selected: filled with its
/// color. Not selected: a light tint of the same color.
class _FilterTile extends StatelessWidget {
  const _FilterTile({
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
    // White or black text on the filled tile, whichever is easier to read.
    final textOnColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final foreground = selected ? textOnColor : color;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: textTheme.headlineSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
