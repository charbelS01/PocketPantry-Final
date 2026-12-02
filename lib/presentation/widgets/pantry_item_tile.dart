import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import 'location_icon.dart';
import 'status_label.dart';

/// One row of the list: location icon, name, days text, storage location
/// and the status label.
class PantryItemTile extends StatelessWidget {
  const PantryItemTile({
    super.key,
    required this.item,
    required this.status,
    required this.daysLeft,
    required this.onTap,
  });

  final PantryItem item;
  final ExpiryStatus status;
  final int daysLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
        leading: LocationAvatar(location: item.location),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        // Wrap (not Row): on a narrow screen the text moves to a new line
        // instead of overflowing.
        subtitle: Wrap(
          children: [
            Text(daysLeftText(daysLeft)),
            Text('  ·  ', style: TextStyle(color: muted)),
            Text(item.location.label),
          ],
        ),
        trailing: StatusLabel(status: status),
        onTap: onTap,
      ),
    );
  }
}
