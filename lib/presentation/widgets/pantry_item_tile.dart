import 'package:flutter/material.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import 'status_label.dart';

/// One row of the list: name, status label, days text and storage location.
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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(item.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusLabel(status: status),
              Text(daysLeftText(daysLeft)),
              Text(item.location.label),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
