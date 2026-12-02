import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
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

    return Scaffold(
      appBar: AppBar(title: Text(current.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Field(label: 'Name', value: Text(current.name)),
          _Field(
            label: 'Status',
            value: StatusLabel(status: status),
          ),
          _Field(
            label: 'Expiry date',
            value: Text(dateFormat.format(current.expiryDate)),
          ),
          _Field(label: 'Days left', value: Text(daysLeftText(days))),
          _Field(
            label: 'Storage location',
            value: Text(current.location.label),
          ),
          _Field(label: 'Barcode', value: Text(current.barcode ?? 'None')),
          _Field(
            label: 'Added on',
            value: Text(dateFormat.format(current.createdAt)),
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
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, current),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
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

/// One "label … value" line of the detail screen.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(child: value),
        ],
      ),
    );
  }
}
