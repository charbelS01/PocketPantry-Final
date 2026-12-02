import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_utils.dart';
import '../../data/barcode_lookup_service.dart';
import '../../domain/item_validators.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_location.dart';
import '../pantry_controller.dart';
import '../widgets/location_icon.dart';

/// Required features 3 and 4: the add / edit form with the barcode lookup.
///
/// [initial] is null when adding a new item, or the item being edited.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.initial});

  final PantryItem? initial;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _barcodeController = TextEditingController(
    text: widget.initial?.barcode,
  );
  late final _nameController = TextEditingController(
    text: widget.initial?.name,
  );
  late DateTime? _expiryDate = widget.initial?.expiryDate;
  late StorageLocation? _location = widget.initial?.location;

  bool _lookingUp = false;

  /// True while the item is being saved, so a second tap on Save does
  /// not add it twice.
  bool _saving = false;
  String? _lookupMessage;

  bool get _isAdding => widget.initial == null;

  DateTime get _today =>
      CalendarDays.dateOnly(context.read<PantryController>().today);

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// Asks Open Food Facts for the product name of the typed barcode.
  Future<void> _lookUp() async {
    setState(() {
      _lookingUp = true; // shows the spinner and disables the button
      _lookupMessage = null;
    });

    final result = await context.read<BarcodeLookupService>().lookUp(
      _barcodeController.text,
    );
    if (!mounted) return;

    setState(() {
      _lookingUp = false;
      switch (result) {
        case LookupFound(:final productName):
          _nameController.text = productName;
          _lookupMessage = 'Product found';
        case LookupNotFound():
          _lookupMessage = 'Product not found';
        case LookupFailed():
          _lookupMessage = 'No connection, try again';
      }
    });
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = _today;
    final current = field.value;
    final picked = await showDatePicker(
      context: context,
      // An expired item opens the calendar on today, the first day allowed.
      initialDate: current == null || current.isBefore(today) ? today : current,
      firstDate: today, // past days are greyed out
      lastDate: DateTime(today.year + 10),
    );
    if (picked != null) {
      field.didChange(picked);
      _expiryDate = picked;
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    // Nothing is saved until every field is valid.
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true); // also disables the Save button

    final controller = context.read<PantryController>();
    final barcode = _barcodeController.text.trim();
    final item = PantryItem(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      location: _location!,
      barcode: barcode.isEmpty ? null : barcode,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );

    if (_isAdding) {
      await controller.add(item);
    } else {
      await controller.update(item);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canLookUp = !_lookingUp && _barcodeController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(_isAdding ? 'New item' : 'Edit item')),
      // Each field checks itself once the user has changed it, so typing a
      // barcode does not mark the other fields red. Save checks them all.
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barcode (optional) + Look up.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    decoration: InputDecoration(
                      labelText: 'Barcode (optional)',
                      prefixIcon: const Icon(Icons.qr_code),
                      // "Product found", "Product not found" or
                      // "No connection, try again", under the field.
                      helperText: _lookupMessage,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _lookupMessage = null),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: canLookUp ? _lookUp : null,
                  // Same height and corners as the text field next to it.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _lookingUp
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Look up'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Name: required, at most 40 characters.
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.label_outline),
              ),
              maxLength: ItemValidators.maxNameLength,
              // Typing past 40 is allowed, so the error can explain the limit.
              maxLengthEnforcement: MaxLengthEnforcement.none,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ItemValidators.name,
            ),
            const SizedBox(height: 8),

            // Expiry date: chosen with the date picker.
            FormField<DateTime>(
              initialValue: _expiryDate,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => ItemValidators.expiryDate(
                value,
                today: _today,
                savedDate: widget.initial?.expiryDate,
              ),
              builder: (field) => InkWell(
                onTap: () => _pickDate(field),
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry date',
                    errorText: field.errorText,
                    prefixIcon: const Icon(Icons.event_outlined),
                  ),
                  isEmpty: field.value == null,
                  child: Text(
                    field.value == null
                        ? ''
                        : DateFormat.yMMMd().format(field.value!),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Rule C: storage location, chosen from a list.
            // In the open list Flutter shades the chosen place, and the
            // first one while nothing is chosen. Shade only a real choice,
            // in light blue.
            Theme(
              data: Theme.of(context).copyWith(
                focusColor: _location == null
                    ? Colors.transparent
                    : Theme.of(context).colorScheme.primary
                          .withValues(alpha: 0.08),
              ),
              child: DropdownButtonFormField<StorageLocation>(
                initialValue: _location,
                decoration: InputDecoration(
                  labelText: 'Storage location',
                  // Like the other fields: an icon on the left, here the icon
                  // of the chosen place.
                  prefixIcon: Icon(
                    _location == null
                        ? Icons.place_outlined
                        : locationIcon(_location!),
                  ),
                ),
                // Same text style as the other fields.
                style: Theme.of(context).textTheme.bodyLarge,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                // The list that opens: white with rounded corners, each place
                // with its round icon badge.
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(14),
                items: [
                  for (final location in StorageLocation.values)
                    DropdownMenuItem(
                      value: location,
                      child: Row(
                        children: [
                          LocationAvatar(location: location, radius: 18),
                          const SizedBox(width: 12),
                          Text(location.label),
                        ],
                      ),
                    ),
                ],
                // Inside the field only the word is shown: its icon is
                // already the prefix icon.
                selectedItemBuilder: (context) => [
                  for (final location in StorageLocation.values)
                    Text(location.label),
                ],
                onChanged: (value) => setState(() => _location = value),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: ItemValidators.location,
              ),
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.check),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
