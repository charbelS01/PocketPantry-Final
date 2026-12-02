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
          ? const Center(child: Text('Your pantry is empty'))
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
              ? Center(child: Text('No ${_filter!.label} items'))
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
