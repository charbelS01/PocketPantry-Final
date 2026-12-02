import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pantry_controller.dart';
import '../widgets/pantry_item_tile.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Required feature 2: the list screen (home).
class PantryListScreen extends StatelessWidget {
  const PantryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    final items = controller.items; // already in Rule B order

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${controller.count})')),
      body: items.isEmpty
          ? const _EmptyPantry()
          : ListView.builder(
              // Room at the bottom so the last row is not hidden by the
              // Add item button.
              padding: const EdgeInsets.only(top: 8, bottom: 88),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return PantryItemTile(
                  item: item,
                  status: controller.statusOf(item),
                  daysLeft: controller.daysLeftOf(item),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ItemDetailScreen(item: item),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const ItemFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}

/// Shown when there are no items at all.
class _EmptyPantry extends StatelessWidget {
  const _EmptyPantry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: const Icon(Icons.kitchen_outlined, size: 48),
            ),
            const SizedBox(height: 24),
            Text('Your pantry is empty', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "Add item" to add the food you have at home.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
