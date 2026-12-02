import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/pantry_item_tile.dart';
import '../widgets/rules_dialog.dart';
import '../widgets/status_filter.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Required feature 2: the list screen (home).
class PantryListScreen extends StatefulWidget {
  const PantryListScreen({super.key});

  @override
  State<PantryListScreen> createState() => _PantryListScreenState();
}

class _PantryListScreenState extends State<PantryListScreen> {
  /// The status filter. Null means "All".
  ExpiryStatus? _filter;

  void _openAdd() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ItemFormScreen()));
  }

  void _openDetail(PantryItem item) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)));
  }

  void _showRules() {
    showDialog<void>(context: context, builder: (_) => const RulesDialog());
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    final items = controller.items; // already in Rule B order
    // With no items the filter bar is hidden, so forget the filter too.
    // Otherwise a new item could be hidden by a filter nobody can see.
    if (items.isEmpty) _filter = null;

    return Scaffold(
      appBar: AppBar(
        title: Text('PocketPantry (${controller.count})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'My rules',
            onPressed: _showRules,
          ),
        ],
      ),
      body: items.isEmpty
          ? const _EmptyPantry()
          : _buildList(controller, items),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _buildList(PantryController controller, List<PantryItem> items) {
    final visible = _filter == null
        ? items
        : items.where((item) => controller.statusOf(item) == _filter).toList();

    return Column(
      children: [
        StatusFilter(
          selected: _filter,
          counts: controller.statusCounts,
          total: controller.count,
          onChanged: (status) => setState(() => _filter = status),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    'No ${_filter!.label} items',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.builder(
                  // Room at the bottom so the last row is not hidden by the
                  // Add item button.
                  padding: const EdgeInsets.only(top: 4, bottom: 88),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return PantryItemTile(
                      item: item,
                      status: controller.statusOf(item),
                      daysLeft: controller.daysLeftOf(item),
                      onTap: () => _openDetail(item),
                    );
                  },
                ),
        ),
      ],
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
