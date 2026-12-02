import '../core/utils/date_utils.dart';
import 'storage_location.dart';

/// Validation rules of the add / edit form (required feature 3).
///
/// Each function returns null when the value is valid, or the message that
/// is shown next to the field.
abstract final class ItemValidators {
  static const int maxNameLength = 40;

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    // Count everything typed, spaces too, like the counter under the field.
    final length = value!.length;
    if (length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters ($length now)';
    }
    return null;
  }

  /// The date is required and cannot be in the past.
  ///
  /// [savedDate] is the date the item already has when it is edited. An item
  /// that has already expired may keep its own date (so its name can still
  /// be fixed), but no other past date is accepted.
  static String? expiryDate(
    DateTime? value, {
    required DateTime today,
    DateTime? savedDate,
  }) {
    if (value == null) return 'Choose an expiry date';
    final isPast = CalendarDays.between(today, value) < 0;
    if (isPast && value != savedDate) {
      return 'Expiry date cannot be in the past';
    }
    return null;
  }

  /// Rule C: one of Fridge, Freezer or Pantry must be chosen.
  static String? location(StorageLocation? value) {
    if (value == null) return 'Choose where it is stored';
    return null;
  }
}
