import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/location_icon.dart';
import '../widgets/status_label.dart';
import 'item_form_screen.dart';

/// Required feature 5: the detail screen with all fields, Edit and Delete.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.item});

  /// The item that was tapped in the list.
  final PantryItem item;

  Future<void> _confirmDelete(BuildContext context, PantryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    // Cancel (or a tap outside the dialog) removes nothing.
    if (confirmed != true || !context.mounted) return;

    await context.read<PantryController>().delete(item.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    // After an edit, show the saved version of the item.
    final current = controller.findById(item.id) ?? item;
    final status = controller.statusOf(current);
    final days = controller.daysLeftOf(current);
    final dateFormat = DateFormat.yMMMd();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header: name, status and days left.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  LocationAvatar(location: current.location, radius: 30),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(current.name, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusLabel(status: status),
                            Text(daysLeftText(days)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // The other fields, one per line.
          Card(
            child: Column(
              children: [
                _Field(
                  icon: Icons.event_outlined,
                  label: 'Expiry date',
                  value: dateFormat.format(current.expiryDate),
                ),
                _Field(
                  icon: locationIcon(current.location),
                  label: 'Storage location',
                  value: current.location.label,
                ),
                _Field(
                  icon: Icons.qr_code,
                  label: 'Barcode',
                  value: current.barcode ?? 'None',
                ),
                _Field(
                  icon: Icons.schedule_outlined,
                  label: 'Added on',
                  value: dateFormat.format(current.createdAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ItemFormScreen(initial: current),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, current),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One field of the detail screen: an icon, the value and its label.
class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
      subtitle: Text(label),
    );
  }
}
